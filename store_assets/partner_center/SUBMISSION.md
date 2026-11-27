# Microsoft Partner Center — Submission Package

Everything needed to submit **Sonic Levitation** to the Microsoft Store.
Exact values to paste are in [`FIELDS.md`](FIELDS.md).

## 1. Before you start

- A Microsoft Partner Center developer account (individual registration; the
  $0 flow is fine).
- Reserve the app name **Sonic Levitation** in Partner Center. If it is taken,
  use **Sonic Levitation Lab** everywhere instead — but keep the package
  identity unchanged.
- The MSIX from CI. Download the latest artifact:

```sh
gh run list --workflow windows-msix.yml --limit 1
gh run download <RUN_ID> -n sonic-levitation-msix -D /tmp/sonic-msix
ls /tmp/sonic-msix
```

The artifact contains `Sonic Levitation.msix` (or similarly named). Build a new
one after any source change by running the `Microsoft Store MSIX` workflow.

## 2. Package identity must match

From `pubspec.yaml` → `msix_config`:

| Field | Value |
|---|---|
| Display name | `Sonic Levitation` |
| Publisher display name | `Sharp Studio` |
| Package identity name | `SharpStudio.SonicLevitation` |
| Publisher | `CN=Sharp Studio` |
| Version | `1.2.0.0` |

The `publisher` string must match your Partner Center account's publisher ID
**exactly**, including spaces and case. If your account shows a different CN,
change both `msix_config.publisher` and `msix_config.publisher_display_name`,
rebuild the MSIX, and use the new artifact.

## 3. Listing

Copy the short description, full description and "what's new" text from
[`../STORE_LISTING.md`](../STORE_LISTING.md). Use:

| Asset | File |
|---|---|
| Screenshot 1 | [`../screenshot-1.jpg`](../screenshot-1.jpg) |
| Screenshot 2 | [`../screenshot-2.jpg`](../screenshot-2.jpg) |
| Privacy policy URL | https://ayoade1012.github.io/sonic-levitation/privacy.html |
| Support URL | https://github.com/ayoade1012/sonic-levitation/issues |
| Homepage URL | https://ayoade1012.github.io/sonic-levitation/ |

Minimum screenshot size is 1280×720; the current captures are 1000×700. If
Partner Center rejects them, open the web demo at 1280×720 (or larger) and
recapture, or upscale without cropping important content.

## 4. Age rating and category

Run the age-rating questionnaire with these answers:

- No violence, no nudity, no gambling, no chat/user-generated content.
- Educational science simulation.
- Expected result: **Everyone / 3+**.

Category: **Education** → **Science**. Pricing: **Free**. No in-app purchases,
no ads, no account system.

## 5. Certifications and declarations

- **Hardware certification:** not required for a simulation app. Do not claim
  device certification.
- **Accessibility:** the app is keyboard/scroll friendly on desktop; state
  that no third-party accessibility tooling is used.
- **Privacy declarations:** no personal data collected — matches
  `privacy.html`.

## 6. Submit order

1. Create the app and reserve the name.
2. Fill listing fields from `FIELDS.md`.
3. Upload screenshots.
4. Set pricing to Free and age rating to Everyone.
5. Upload the MSIX package.
6. Answer the privacy questions (all "no" for data collection).
7. Submit for certification.

## 7. After certification

- Create a GitHub release `v1.2.1` for any post-certification fix.
- Keep the package identity and publisher unchanged for all updates.
- Increment `msix_config.msix_version` and `pubspec.yaml version` together.
