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

Deploy: push to `main`, then Settings > Pages > Source > "GitHub Actions".
Site: https://nickpreveza.github.io/portfolio/

Also edit `web/index.html`: set the <title> and meta description.

The Godot Engine icon is by Andrea Calabró and is used under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [Godot Engine press kit](https://godotengine.org/press/).
