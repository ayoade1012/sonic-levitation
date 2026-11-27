# Sonic Levitation

**An official Sharp Studio app.** Brand direction: [`BRAND.md`](BRAND.md) ·
Store deployment plan: [`STORE.md`](STORE.md) · Store copy:
[`STORE_LISTING.md`](STORE_LISTING.md) · Social: [`SOCIAL.md`](SOCIAL.md) ·
Privacy policy: [`PRIVACY.md`](PRIVACY.md) · Concept & physics:
[`concept/`](concept/) · Hardware bridge: [`firmware/`](firmware/)

**Try the web demo:** https://ayoade1012.github.io/sonic-levitation/

An interactive Flutter simulator for the acoustic-levitation concept:

> *19 instruments, 13 drums, 6 trumpets at a 90° arc from the object. A
> transducer makes the waves, a reflector focuses them, and the gap is a
> multiple of half a wavelength.*

The app models the standing wave, the pressure nodes, and the sound pressure
required to hold an object — from a **feather** all the way to a **mountain**
(which it correctly flags as impossible). Drums and trumpets are treated as
controllers of a 19-channel ultrasonic array, not as the levitation sources.

## Features

- **Object presets** — feather, EPS bead, water droplet, rock sphere, mountain.
- **Log sliders** for diameter (1 mm → 1 km), effective density, carrier
  frequency (0.1 Hz → 100 kHz), resonance `n`, and trapped node index.
- **"Use suggested frequency"** picks `0.8·c/(2d)` so the object fits one node.
- **Animated standing-wave view** with pressure nodes and the object at the
  selected node.
- **Top-down 90° arc** with 13 drums + 6 trumpets; per-channel amplitude and
  phase controls.
- **Solved pressure-field heatmap** from 19 emitters plus rigid-reflector image
  sources, with **Auto-focus phases** (time-reversal focusing) and focus metrics.
- **Safety banner** when the required SPL passes 140 dB or the 194 dB air
  ceiling.
- **Hardware export** — copy JSON with carrier, wavelength, gap, node position,
  object, SPL, and all 19 channel phases for a Teensy/FPGA controller.
- **Firmware telemetry panel** — paste a serial line to see interlock state,
  gap error, active channel and any rejection reason.
- **Store packages** — Partner Center and Google Play listing fields, assets,
  privacy URL and submission checklists in `store_assets/`.

## Screenshots

![Standing wave, arc and solved pressure field](store_assets/screenshot-1.jpg)

![Computed design, channel controls and JSON export](store_assets/screenshot-2.jpg)

## Platforms

One Flutter codebase builds for **Android, iOS, web, Windows, macOS and Linux**.
The web build is deployed to GitHub Pages on every push to `main`; tagged
`v*` releases publish an Android APK.

## Run locally

```sh
flutter pub get
flutter run          # desktop / connected device
flutter run -d chrome
flutter build web --release --base-href /sonic-levitation/
```

## Layout

| Path | Purpose |
|---|---|
| `lib/main.dart` | UI, state, 19-channel controls, JSON export |
| `lib/physics.dart` | Wavelength, gap, nodes, required SPL, feasibility |
| `lib/array_field.dart` | Multi-emitter field solver and phase-focus solver |
| `lib/field_painter.dart` | Standing-wave, arc and pressure-field painters |
| `test/widget_test.dart` | Smoke test |
| `.github/workflows/` | Pages, APK, MSIX and AAB workflows |
| `firmware/` | Teensy 4.1 controller, protocol v2 and bench BOM |
| `concept/` | Original concept brief, calculations, research, hardware bridge |

## License

**Proprietary.** All rights reserved by Sharp Studio. No license is granted to
copy, modify, or redistribute the source. The web demo and release binaries are
provided for personal, educational use.
