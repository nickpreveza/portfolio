"""Local browser editor for the Flutter portfolio catalog."""

import argparse
import base64
import binascii
import copy
import hashlib
import json
import mimetypes
import re
import secrets
import shutil
import subprocess
import tempfile
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit

EDITOR = Path(__file__).resolve().parent
ROOT = EDITOR.parents[1]
CATALOG = ROOT / "assets/projects.json"
CATEGORIES = ("game", "jam", "art", "side", "workshop")
STATUSES = ("released", "cancelled", "prototype", "inDevelopment", "comingSoon", "completed")
SLUG = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
ASSET = re.compile(r"assets/(?:avatars|media|skills)/[a-z0-9-]+\.(?:webp|png|jpg|jpeg)")
SKILL_ICON = re.compile(r"[a-z0-9-]+\.(?:png|webp)")
STILL = re.compile(r"[a-z0-9-]+")
MAX_REQUEST = 48 * 1024 * 1024
MAX_IMAGE = 12 * 1024 * 1024
SAVE_LOCK = threading.Lock()


def read_catalog():
    content = CATALOG.read_bytes()
    return json.loads(content), hashlib.sha256(content).hexdigest()


def atomic_write(path, content):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        temporary = Path(stream.name)
    try:
        temporary.write_bytes(content)
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def validate_link(value):
    if not isinstance(value, str) or not value or any(ord(char) <= 32 for char in value):
        raise ValueError("Enter a valid URL or a relative path such as cv.pdf.")
    parsed = urlsplit(value)
    if parsed.scheme in ("https", "http") and parsed.hostname:
        return
    if (
        not parsed.scheme
        and not parsed.netloc
        and not value.startswith(("/", "\\"))
        and "\\" not in value
        and ".." not in unquote(parsed.path).split("/")
        and parsed.path
    ):
        return
    raise ValueError("Use an HTTP(S) URL or a path relative to the portfolio.")


def text_map(rows, label):
    if not isinstance(rows, dict) or any(
        not isinstance(key, str) or not key.strip()
        or not isinstance(value, str) or not value.strip()
        for key, value in rows.items()
    ):
        raise ValueError(f"Each {label} needs a name and a value.")
    return rows


def convert_image(encoded, slug, field, ffmpeg):
    if not ffmpeg:
        raise ValueError("Install FFmpeg and restart the editor to import images.")
    if not isinstance(encoded, str) or not encoded or len(encoded) > 4 * (MAX_IMAGE // 3 + 1):
        raise ValueError("Each image must be at most 12 MB.")
    try:
        source = base64.b64decode(encoded, validate=True)
    except (ValueError, binascii.Error) as error:
        raise ValueError("An image upload was unreadable.") from error
    # Only pass recognized raster formats to the converter. FFmpeg reads from a
    # pipe and its allowed input demuxers have no external references.
    headers = (
        source.startswith((b"\x89PNG\r\n\x1a\n", b"\xff\xd8\xff", b"GIF87a", b"GIF89a"))
        or (source.startswith(b"RIFF") and source[8:12] == b"WEBP")
    )
    if not headers or len(source) > MAX_IMAGE:
        raise ValueError("Upload a PNG, JPEG, WebP or GIF under 12 MB.")
    limit = {"avatar": 480, "skill": 128}.get(field, 1600)
    try:
        result = subprocess.run(
            [
                ffmpeg, "-v", "error", "-protocol_whitelist", "pipe",
                "-format_whitelist", "png_pipe,jpeg_pipe,webp_pipe,gif",
                "-max_pixels", "40000000", "-i", "pipe:0", "-frames:v", "1", "-an",
                "-vf", f"scale='min(iw,{limit})':'min(ih,{limit})':force_original_aspect_ratio=decrease",
                "-c:v", "libwebp", "-quality", "85", "-f", "webp", "pipe:1",
            ],
            input=source, capture_output=True, timeout=30, check=False,
        )
    except subprocess.TimeoutExpired as error:
        raise ValueError("An image took too long to convert. Try a smaller file.") from error
    if result.returncode or not result.stdout.startswith(b"RIFF"):
        raise ValueError("An image could not be converted. Try a smaller PNG or JPEG.")
    suffix = hashlib.sha256(result.stdout).hexdigest()[:16]
    if field == "skill":
        path = f"assets/skills/icon-{suffix}.webp"
    else:
        folder = "avatars" if field == "avatar" else "media"
        path = f"assets/{folder}/{slug}-{field}-{suffix}.webp"
    return path, result.stdout


def save_entry(payload, ffmpeg):
    if not isinstance(payload, dict) or not isinstance(payload.get("entry"), dict):
        raise ValueError("Missing project data.")
    entry = copy.deepcopy(payload["entry"])
    original_slug = payload.get("originalSlug")
    slug = entry.get("slug")
    if not isinstance(slug, str) or len(slug) > 72 or not SLUG.fullmatch(slug):
        raise ValueError("Use a URL slug with lowercase letters, numbers and single hyphens.")
    with SAVE_LOCK:
        catalog, revision = read_catalog()
        if payload.get("revision") != revision:
            raise FileExistsError("The catalog changed on disk. Reload the editor before saving.")
        index = next((i for i, project in enumerate(catalog) if project["slug"] == slug), None)
        if original_slug is None:
            if index is not None or slug == "life-origins-peekablock":
                raise ValueError("That URL is already in use.")
            original = {}
        elif original_slug != slug or index is None:
            raise ValueError("An existing project's URL cannot be changed.")
        else:
            original = catalog[index]

        for field in ("title", "role", "summary", "year"):
            value = entry.get(field, "")
            if not isinstance(value, str) or (field == "title" and not value.strip()):
                raise ValueError(f"Check the {field} field. The title is required.")
            entry[field] = value.strip()
        if entry.get("category") not in CATEGORIES:
            raise ValueError("Choose a project category.")
        if "sortDate" in entry:
            date = entry["sortDate"]
            if type(date) is not int or not 100000 <= date <= 999912 or date % 100 > 12:
                raise ValueError("Sort date must be YYYY or YYYY-MM in the editor.")
        if "status" in entry and entry["status"] not in STATUSES:
            raise ValueError("Choose an available project status.")
        for field in ("note", "linkLabel", "avatarIcon", "avatarBackground"):
            if field in entry and not isinstance(entry[field], str):
                raise ValueError(f"Invalid {field}.")
        tags = entry.get("tags")
        if not isinstance(tags, list) or any(not isinstance(tag, str) or not tag.strip() for tag in tags):
            raise ValueError("Enter a label for each tag.")
        for field in ("link", "presentationUrl"):
            if field in entry:
                validate_link(entry[field])
        if "presentationUrl" in entry:
            presentation = urlsplit(entry["presentationUrl"])
            if presentation.scheme != "https" or presentation.hostname not in ("canva.com", "www.canva.com"):
                raise ValueError("Presentation embeds must use a Canva HTTPS link.")
        text_map(entry.get("sections"), "content section")
        for url in text_map(entry.get("supportingLinks"), "supporting link").values():
            validate_link(url)

        pending = {}
        uploads = payload.get("uploads", {})
        if not isinstance(uploads, dict) or set(uploads) - {"avatar", "cover"}:
            raise ValueError("Invalid image upload.")
        for field in ("avatar", "cover"):
            if field in uploads:
                path, image = convert_image(uploads[field], slug, field, ffmpeg)
                entry[field] = path
                pending[path] = image
            elif field in entry:
                path = entry[field]
                if not isinstance(path, str) or not ASSET.fullmatch(path) or path != original.get(field):
                    raise ValueError("Choose a local image for the avatar or cover.")

        original_gallery = {row["file"]: row for row in original.get("gallery", [])}
        gallery = entry.get("gallery")
        if not isinstance(gallery, list):
            raise ValueError("Invalid gallery.")
        for row in gallery:
            if not isinstance(row, dict) or not isinstance(row.get("caption"), str) or not row["caption"].strip():
                raise ValueError("Add a caption to each gallery image.")
            row["caption"] = row["caption"].strip()
            if "upload" in row:
                path, image = convert_image(row.pop("upload"), slug, "gallery", ffmpeg)
                row["file"] = Path(path).stem
                row.pop("hasVideo", None)
                pending[path] = image
            else:
                file = row.get("file")
                if not isinstance(file, str) or file not in original_gallery:
                    raise ValueError("Choose an image for each new gallery entry.")
                if original_gallery[file].get("hasVideo"):
                    row["hasVideo"] = True
                else:
                    row.pop("hasVideo", None)

        if index is None:
            catalog.append(entry)
        else:
            catalog[index] = entry
        if hashlib.sha256(CATALOG.read_bytes()).hexdigest() != revision:
            raise FileExistsError("The catalog changed on disk. Reload the editor before saving.")
        for path, image in pending.items():
            location = ROOT / path
            if not location.exists():
                atomic_write(location, image)
        data = (json.dumps(catalog, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
        atomic_write(CATALOG, data)
        return {"entry": entry, "revision": hashlib.sha256(data).hexdigest()}


def skills_snapshot():
    content = (ROOT / "assets/skills.json").read_bytes()
    return json.loads(content), hashlib.sha256(content).hexdigest()


def skill_icons():
    return sorted(
        file.name for file in (ROOT / "assets/skills").iterdir()
        if file.is_file() and SKILL_ICON.fullmatch(file.name)
    )


def skill_text(value, field, required=False):
    if not isinstance(value, str) or (required and not value.strip()):
        raise ValueError(f"Enter a {field}.")
    return value.strip()


def save_skills(payload, ffmpeg):
    if not isinstance(payload, dict) or not isinstance(payload.get("groups"), list):
        raise ValueError("Missing skill groups.")
    with SAVE_LOCK:
        _, revision = skills_snapshot()
        if payload.get("revision") != revision:
            raise FileExistsError("Skills changed on disk. Reload the editor before saving.")
        catalog, _ = read_catalog()
        slugs = {project["slug"] for project in catalog}
        existing_icons = set(skill_icons())
        pending = {}

        def record_icon(record):
            if "imageUpload" in record:
                path, data = convert_image(record["imageUpload"], "", "skill", ffmpeg)
                pending[path] = data
                return Path(path).name
            name = skill_text(record.get("image", ""), "valid skill icon")
            if name and name not in existing_icons:
                raise ValueError("Choose an existing icon or upload a new one.")
            return name

        groups = []
        group_names = set()
        for group in payload["groups"]:
            if not isinstance(group, dict) or not isinstance(group.get("skills"), list):
                raise ValueError("Invalid skill group.")
            title = skill_text(group.get("title"), "group name", required=True)
            if title.casefold() in group_names:
                raise ValueError("Use a unique name for each skill group.")
            group_names.add(title.casefold())
            skills = []
            for skill in group["skills"]:
                if not isinstance(skill, dict):
                    raise ValueError("Invalid skill.")
                label = skill_text(skill.get("label"), "skill name", required=True)
                detail = skill_text(skill.get("detail", ""), "skill description")
                projects = skill.get("projects", [])
                if not isinstance(projects, list) or any(
                    not isinstance(slug, str) or slug not in slugs for slug in projects
                ):
                    raise ValueError("Choose linked projects from the portfolio.")
                tools = skill.get("alsoExperiencedWith", [])
                if not isinstance(tools, list) or any(not isinstance(tool, dict) for tool in tools):
                    raise ValueError("Invalid related tool.")
                skills.append({
                    "label": label, "image": record_icon(skill), "detail": detail,
                    "projects": list(dict.fromkeys(projects)),
                    "alsoExperiencedWith": [
                        {"label": skill_text(tool.get("label"), "related tool name", required=True),
                         "image": record_icon(tool)}
                        for tool in tools
                    ],
                })
            groups.append({"title": title, "skills": skills})

        _, current_revision = skills_snapshot()
        if current_revision != revision:
            raise FileExistsError("Skills changed on disk. Reload the editor before saving.")
        for path, data in pending.items():
            location = ROOT / path
            if not location.exists():
                atomic_write(location, data)
        data = (json.dumps(groups, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
        atomic_write(ROOT / "assets/skills.json", data)
        return {"groups": groups, "revision": hashlib.sha256(data).hexdigest(), "icons": skill_icons()}


class EditorHandler(BaseHTTPRequestHandler):
    def send_bytes(self, content, content_type, status=200):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(content)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Security-Policy", "default-src 'self'; img-src 'self' blob:; frame-ancestors 'none'; base-uri 'none'")
        self.end_headers()
        self.wfile.write(content)

    def send_json(self, value, status=200):
        self.send_bytes(json.dumps(value).encode("utf-8"), "application/json", status)

    def valid_host(self):
        return self.headers.get("Host") == f"127.0.0.1:{self.server.server_port}"

    def do_GET(self):
        if not self.valid_host():
            self.send_error(403)
            return
        path = urlsplit(self.path).path
        if path == "/api/catalog":
            catalog, revision = read_catalog()
            self.send_json({
                "entries": catalog, "revision": revision,
                "token": self.server.token, "canImportImages": bool(self.server.ffmpeg),
                "maxSaveBytes": MAX_REQUEST, "maxImageBytes": MAX_IMAGE,
            })
            return
        if path == "/api/skills":
            groups, revision = skills_snapshot()
            catalog, _ = read_catalog()
            self.send_json({
                "groups": groups, "revision": revision, "icons": skill_icons(),
                "projects": [{"slug": item["slug"], "title": item["title"]} for item in catalog],
                "token": self.server.token, "canImportImages": bool(self.server.ffmpeg),
                "maxSaveBytes": MAX_REQUEST, "maxImageBytes": MAX_IMAGE,
            })
            return
        static = {
            "/": "index.html", "/skills": "skills.html", "/editor.css": "editor.css",
            "/editor.js": "editor.js", "/editor_common.js": "editor_common.js",
            "/skills.js": "skills.js",
        }
        if path in static:
            file = EDITOR / static[path]
        elif path == "/favicon.ico":
            self.send_response(204)
            self.end_headers()
            return
        elif ASSET.fullmatch(path.removeprefix("/")):
            file = ROOT / path.removeprefix("/")
        else:
            self.send_error(404)
            return
        if not file.is_file():
            self.send_error(404)
            return
        self.send_bytes(file.read_bytes(), mimetypes.guess_type(file)[0] or "application/octet-stream")

    def do_POST(self):
        save = {"/api/save": save_entry, "/api/skills": save_skills}.get(self.path)
        if save is None:
            self.send_error(404)
            return
        if (
            not self.valid_host()
            or self.headers.get("Origin") != f"http://127.0.0.1:{self.server.server_port}"
            or not secrets.compare_digest(self.headers.get("X-Editor-Token", ""), self.server.token)
            or self.headers.get_content_type() != "application/json"
        ):
            self.send_json({"error": "Open the editor from its local browser tab."}, 403)
            return
        length = self.headers.get("Content-Length", "")
        if not length.isdecimal() or int(length) <= 0:
            self.send_json({"error": "Missing save request body."}, 400)
            return
        length = int(length)
        if length > MAX_REQUEST:
            self.send_json({"error": "This draft exceeds the upload limit. Save fewer images at once."}, 413)
            # Closing a socket with unread upload bytes can reset the connection
            # before the browser receives the error response.
            remaining = min(length, MAX_REQUEST * 2)
            self.connection.settimeout(2)
            try:
                while remaining:
                    chunk = self.rfile.read1(min(remaining, 64 * 1024))
                    if not chunk:
                        break
                    remaining -= len(chunk)
            except OSError:
                pass
            return
        try:
            payload = json.loads(self.rfile.read(length))
            saved = save(payload, self.server.ffmpeg)
            self.send_json(saved)
        except FileExistsError as error:
            self.send_json({"error": str(error)}, 409)
        except (ValueError, UnicodeError) as error:
            self.send_json({"error": str(error)}, 400)
        except OSError:
            self.send_json({"error": "The workspace could not be written. Check its permissions and try again."}, 500)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", default=0, type=int, help="Port to use. The default picks a free port.")
    parser.add_argument("--no-browser", action="store_true", help="Print the address without opening a browser.")
    args = parser.parse_args()
    with ThreadingHTTPServer(("127.0.0.1", args.port), EditorHandler) as server:
        server.token = secrets.token_hex(24)
        server.ffmpeg = shutil.which("ffmpeg")
        address = f"http://127.0.0.1:{server.server_port}/"
        print(f"Portfolio editor: {address}", flush=True)
        if not args.no_browser:
            webbrowser.open(address)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
