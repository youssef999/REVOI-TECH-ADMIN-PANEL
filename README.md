# RevoiTech Admin Panel

Flutter Web admin dashboard for RevoiTech (Firestore + Firebase Auth + FCM).

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

Admin login: `admin@revoi.com` / `123456@`

## GitHub Pages

Production web build is published on the `gh-pages` branch with base href
`/REVOI-TECH-ADMIN-PANEL/`.

Site URL (after enabling Pages on `gh-pages`):

https://youssef999.github.io/REVOI-TECH-ADMIN-PANEL/

Rebuild & publish:

```bash
flutter build web --release --base-href "/REVOI-TECH-ADMIN-PANEL/" --no-tree-shake-icons --no-wasm-dry-run
```

Then deploy the contents of `build/web` to the `gh-pages` branch (includes `.nojekyll` and `404.html` for SPA routing).
