# Google Play — Submission Package

Everything needed for **Sonic Levitation** on Google Play, mirroring the
Partner Center package.

## 1. Before you start

- Google Play developer account (one-time $25 registration).
- Reserved application ID `com.sharpstudio.sonic_levitation`. **Do not change
  it** — it is already in the GitHub Releases APK.
- Signing secrets configured in this repository (details below).
- Current AAB from CI (or build it with the `Google Play AAB` workflow).

## 2. Generate the upload keystore once

On a machine you trust:

```sh
keytool -genkeypair -v \
  -keystore sonic-levitation-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias sonic-levitation
```

Answer the prompts, then **back up the keystore and its passwords offline**.
Google Play uses App Signing, but this upload key is how CI signs every AAB;
losing it means resetting your upload key through Play Console identity checks.

Add four repository secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `ANDROID_UPLOAD_KEYSTORE_B64` | `base64 -w0 sonic-levitation-upload.jks` output |
| `ANDROID_UPLOAD_STORE_PASSWORD` | keystore password |
| `ANDROID_UPLOAD_KEY_ALIAS` | `sonic-levitation` (or your chosen alias) |
| `ANDROID_UPLOAD_KEY_PASSWORD` | key password |

Then run the `Google Play AAB` workflow. It now verifies all four secrets
before building and uploads `app-release-aab` as an artifact.

```sh
gh workflow run play-aab.yml
gh run list --workflow play-aab.yml --limit 1
gh run download <RUN_ID> -n app-release-aab
```

Once the secrets are stable, uncomment the `push.tags` trigger in
`.github/workflows/play-aab.yml` so every release tag builds a signed AAB.

## 3. Store listing

Paste values from [`FIELDS.md`](FIELDS.md). Assets:

| Asset | File | Requirement met |
|---|---|---|
| App icon | [`../app-icon-512.png`](../app-icon-512.png) | 512×512 PNG |
| Feature graphic | [`../feature-graphic.png`](../feature-graphic.png) | 1024×500 PNG |
| Screenshot 1 | [`../screenshot-1.jpg`](../screenshot-1.jpg) | 1280×720 JPEG |
| Screenshot 2 | [`../screenshot-2.jpg`](../screenshot-2.jpg) | 1280×720 JPEG |
| Privacy policy | https://ayoade1012.github.io/sonic-levitation/privacy.html | public URL |
| Website | https://ayoade1012.github.io/sonic-levitation/ | live demo |

To regenerate the icon/feature graphic after a brand change:

```sh
python3 store_assets/generate_brand_assets.py
```

## 4. Questionnaire answers

See [`DATA_SAFETY.md`](DATA_SAFETY.md) for the exact Data safety, content
rating, target audience and ads answers. Short version: **no data collected,
no ads, no account, no third-party SDKs, everyone**.

## 5. Release order

1. Create the app in Play Console with the fixed application ID.
2. Complete the store listing, assets and privacy URL.
3. Answer Data safety and content rating questionnaires.
4. Upload the signed AAB to the **Internal testing** track first.
5. Opt in to Play App Signing when prompted.
6. Test install/update on a real device, then promote to Production.

## 6. After launch

- Every `v*` tag can publish a new signed AAB once the tag trigger is enabled.
- Keep the upload keystore and application ID unchanged forever.
- Update `pubspec.yaml version`, `STORE_LISTING.md` and `FIELDS.md` together.
- The GitHub Releases APK remains available for users who do not want Play.
