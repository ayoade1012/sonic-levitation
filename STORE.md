# Sharp Studio — Zero-Budget Distribution Plan

App: **Sonic Levitation** · Developer identity: **Sharp Studio (individual / sole trader)**  
Contact: **ayoade1012@gmail.com** · License: **Proprietary (no license file)**  
Package ID: `com.sharpstudio.sonic_levitation` (final — do not change after first submission)

## Reality check

| Route | Cost | Status |
|---|---|---|
| **Web PWA** | $0 | **LIVE** — primary share link |
| **GitHub Releases APK** | $0 | **LIVE** — Android sideload + auto-update via Obtainium |
| **Microsoft Store** | $0 (new individual flow) | Ready — needs your account + MSIX |
| Google Play | $25 one-time | Ready — needs account + upload-key secrets |
| Apple App Store | $99/year | Parked until funds allow |

Nothing here requires money. The paid stores can be revisited later without
changing the app ID.

---

## Route 1 — Web PWA (live now)

**https://ayoade1012.github.io/sonic-levitation/**

- Works on Android, iOS, Windows, macOS and Linux — no install needed.
- `web/manifest.json` + icons make it installable via "Add to Home Screen".
- Hosted by GitHub Pages; free for public repos.
- Deployed automatically on every push to `main` by `.github/workflows/pages.yml`.

## Route 2 — GitHub Releases APK (live now)

Push a tag `v1.0.0` and `.github/workflows/release.yml` publishes
`app-release.apk` automatically.

- Users may need to allow "Install unknown apps" once.
- Install **Obtainium** (free, F-Droid) and add this repo — it watches releases
  and updates the app automatically.

## Route 3 — Microsoft Store (ready)

Run the `Microsoft Store MSIX` workflow manually. It builds with
`msix_config` from `pubspec.yaml` and uploads an MSIX artifact for Partner
Center. The publisher string `CN=Sharp Studio` must match your developer
account exactly.

## Route 4 — Google Play (ready)

Submission package: [`store_assets/google_play/`](store_assets/google_play/).

`play-aab.yml` is manual until these repository secrets exist:

- `ANDROID_UPLOAD_KEYSTORE_B64`
- `ANDROID_UPLOAD_STORE_PASSWORD`
- `ANDROID_UPLOAD_KEY_ALIAS`
- `ANDROID_UPLOAD_KEY_PASSWORD`

Generate a signed upload keystore once and keep a backup — Google Play requires
the same key for all future updates. Full steps, listing text, assets and
questionnaire answers are in [`store_assets/google_play/`](store_assets/google_play/).

## Why no open-source store

This app is proprietary, so it is not submitted to F-Droid / IzzyOnDroid, which
require free/open-source licenses. The GitHub Releases APK still gives Android
users a free, auto-updating install path.
