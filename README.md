# Setup

From your `portfolio` repo folder:

```bash
flutter create --platforms web .
flutter pub add go_router google_fonts url_launcher
```

Copy these from this folder into your repo (overwrite when asked):
- `lib/main.dart`
- `assets/logo.png`
- `web/favicon.png`, `web/icon-192.png`, `web/icon-512.png`, `web/cv.pdf`
- `.github/workflows/deploy.yml`

In `pubspec.yaml`, add the asset under the existing `flutter:` section:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/logo.png
```

Run locally: `flutter run -d chrome`

## Edit portfolio projects locally

- On Windows, double-click `tools/portfolio_editor/start.cmd` or run it from the repo. With Python 3.10+ on PATH, you can also run `python tools/portfolio_editor/editor.py`. The editor opens in your default browser. Keep the terminal open while you edit.
- Use **New project** or select an existing project. **Card** and **Page** preview the draft in the editor. The URL slug stays fixed after the first save so existing links keep working.
- Pick a preset **Status** or leave it at **No status**. Use **Award or note** for separate details such as an award or launch window.
- Install FFmpeg on PATH for image imports. The browser resizes and compresses profile pictures, covers, and gallery stills to WebP before sending them. Existing WebM gallery clips can be kept or replaced with a still.
- **Save project** updates `assets/projects.json` and adds any new images under `assets/`. Review those changes in Git. Restart a running Flutter preview after saving and use the normal GitHub Pages deployment when ready. The tool itself runs on your computer.
- Open **Skills** to add, edit, move or reorder skills and groups. Each skill can have a description, icon, linked portfolio projects, and related tools with their own icons. **Save skills** updates `assets/skills.json` and stores imported icons under `assets/skills/`.

Deploy: push to `main`, then Settings > Pages > Source > "GitHub Actions".
Site: https://nickpreveza.github.io/portfolio/

Also edit `web/index.html`: set the <title> and meta description.

The Godot Engine icon is by Andrea Calabró and is used under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [Godot Engine press kit](https://godotengine.org/press/).
