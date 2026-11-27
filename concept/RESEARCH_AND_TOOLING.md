# Research & Tooling — Making This Easier to Realize

## 0. How the search was done

The web-search integration returned no results for every query, so I used the GitHub REST API and direct page fetches instead. Flutter docs were fetched from `opencode.ai/docs/llms.txt` and `flutter.dev`. One fetch (`k-wave.org`) timed out; treat that entry as a lead, not a verified source.

## 1. Existing projects that remove most of the hard work

| Resource | What it gives you | How it helps this project |
|---|---|---|
| [`AppliedAcousticsChalmers/levitate`](https://github.com/AppliedAcousticsChalmers/levitate) | Python implementation of acoustic levitation and related topics (MIT) | Ready-made field/force math; port the core into the simulator's `physics.dart` |
| [`slkiser/acousticLevitation`](https://github.com/slkiser/acousticLevitation) | Python simulation via the matrix method (MIT) | Reference for multi-emitter field sums instead of hand-writing them |
| [`ChristophBarth/TinyLev-Sim`](https://github.com/ChristophBarth/TinyLev-Sim) | Pressure-field simulation for TinyLev-style levitators | Validate the standing-wave visualization and node positions |
| [`alexandermm/AcousticLev`](https://github.com/alexandermm/AcousticLev) | Header-only C++ library computing phased-array settings with automatic differentiation | Directly relevant to the 19-channel phase solver; can be called from Flutter via FFI later |
| [`SPARC-Auburn/PAUL`](https://github.com/SPARC-Auburn/PAUL) | Phased Array Ultrasonic Levitator (MATLAB) | Hardware/control reference for a real phased array |
| [`vindar/Teensylev-V2`](https://github.com/vindar/Teensylev-V2) | Teensy-powered TinyLev (C, GPL-3.0) | Low-cost microcontroller path for the 19 channels |
| [`bigboivan/Acoustic-Levitator-Project`](https://github.com/bigboivan/Acoustic-Levitator-Project) | Full build modeled on TinyLev (Jupyter, GPL-2.0) | BOM, assembly notes, and lessons learned |
| [`eerikeskola/elepaja`](https://github.com/eerikeskola/elepaja) | Ultrasonic phased array for levitation (Pascal) | Alternate phased-array implementation |
| [`iTomDev/Ultrasonic_Levitation`](https://github.com/iTomDev/Ultrasonic_Levitation) | Phased-array beam moving a polystyrene ball (untested, CC0) | Cautionary example: good idea, unverified hardware |
| [`kimanicollier44-cmyk/LevitationX`](https://github.com/kimanicollier44-cmyk/LevitationX) | New multi-modal levitation engine (2026, Python, 3 stars) | Interesting but too new/unvalidated to rely on |
| [`k-wave.org`](https://www.k-wave.org/) | Widely used open acoustic simulation toolbox (MATLAB) | Candidate for high-fidelity field checks once hardware is frozen |

**Best shortcut:** start from TinyLev / TeensyLev hardware + the Python `levitate` package for physics, then use the Flutter app below as the operator/control surface. You do not need to derive the field solver from scratch.

## 2. Cross-platform application decision

Flutter **3.50.1** (Dart 3.14.0) is installed in this environment. Official docs confirm one codebase compiles to mobile, web, desktop, and embedded targets. That is the right fit here:

- one simulator UI for phone, tablet, laptop, and kiosk;
- `CustomPainter` gives us the standing-wave and 90° arc views without a 3D engine;
- a `build/web` artifact was already produced, so the app can be opened in any browser;
- hardware export is plain JSON, so a Teensy/FPGA bridge can consume it later.

Per your instruction, **no further build/test/analyze runs** will be made; development continues with source edits only.

## 3. Scale continuum: feather → mountain

The earlier "only millimetres" statement was too pessimistic. For a small sphere the required peak pressure is

```
p_peak = √[32 ρ₀ c² ρ_p g / (3 k Φ)]        (k = 2πf/c, Φ ≈ 2/3)
```

and the object must fit inside one node: `diameter < λ/2 = c/(2f)`. Combining this with the 194 dB air ceiling gives a **maximum liftable diameter**

```
d_max = 3 π Φ p_max² / (32 ρ₀ c² ρ_p g)   ≈ 126 / ρ_p  metres
```

(with `p_max ≈ 142 kPa`). So density, not just size, sets the ceiling.

| Object | Diameter | Effective ρ | Suggested f | Required SPL | d_max at 194 dB | Verdict |
|---|---:|---:|---:|---:|---:|---|
| Feather | 10 cm | 30 kg/m³ | 1.37 kHz | 165 dB | ~95 m | Feasible, enclosed |
| EPS bead | 4 mm | 50 kg/m³ | 34.3 kHz | 153 dB | ~57 m | Standard levitator |
| Water droplet | 2 mm | 1000 kg/m³ | 40 kHz | 166 dB | ~2.8 m | Feasible, high power |
| Rock sphere | 10 cm | 2700 kg/m³ | 1.37 kHz | 185 dB | ~1.05 m | Extreme but physically possible |
| Mountain | 1 km | 2700 kg/m³ | 0.137 Hz | 225 dB | ~1.05 m | Impossible by ~1000× |

Caveats: a feather is porous, so its acoustic contrast factor is well below the rigid-sphere `Φ = 2/3` used here; real levitation would need more power. Air nonlinearity near 190+ dB invalidates the linear formula. Above ~1 m even the best case is at the physical pressure ceiling, so mountains are firmly out of reach.

## 4. Practical realization path using these tools

1. **Physics:** reuse `AppliedAcousticsChalmers/levitate` and `TinyLev-Sim` to verify `physics.dart`.
2. **Array control:** borrow phase-solver ideas from `AcousticLev` and `PAUL` for the 19 channels.
3. **Hardware:** build `Teensylev-V2` (or the documented `Acoustic-Levitator-Project`) as the reference rig; use a micrometer stage for the reflector at λ/4 detents.
4. **Operator app:** use `sonic-levitation/cross_platform_app/` — select object, see field/nodes, tune carrier and 19 channel phases, copy JSON to the controller.
5. **Safety:** enclosure, interlock, SPL logging; never design above 194 dB.

## 5. Honest summary

The internet makes this much easier: open physics packages, open hardware, and a mature cross-platform framework already exist. The remaining hard parts are phase calibration, reflector alignment, and staying below the air-pressure ceiling — not inventing the physics.
