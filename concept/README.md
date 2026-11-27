# Sonic Levitation — Concept Package

A design package built from the initial sketch:

> *19 instruments, 13 drums, 6 trumpets at a 90° arc from the object. Acoustic levitator: a transducer like a speaker produces the waves; a reflector helps focus sound waves on the object. Distance between reflector and transducer must be a multiple of half the wavelength.*

## Headline finding

The **gap rule is correct**, but it applies to the *carrier wave that does the levitating*, not to the musical pitches of the instruments. Drums and trumpets run at 60–1000 Hz, which would need multi-metre gaps and ~180–195 dB to lift even light objects. The workable architecture is:

- an **ultrasonic/low-frequency carrier** creates the standing wave and traps the object;
- the **19 instruments become the control/performance layer**, driving amplitude, phase, and trap position rather than radiating the levitation field themselves.

Scale update: the object range "feather to mountains" is not a single regime. Feather-like and cm-scale objects are feasible; a 10 cm rock reaches ~185 dB (extreme but physically possible); a 1 km mountain would need ~225 dB and is impossible. See `RESEARCH_AND_TOOLING.md`.

## Contents

- [PROJECT_BRIEF.md](PROJECT_BRIEF.md) — concept, system overview, labeled diagrams, subsystem breakdown.
- [setup-diagram.svg](setup-diagram.svg) — top-view vector diagram of the 90° arc, object, and reflector.
- [CALCULATIONS.md](CALCULATIONS.md) — wavelengths, reflector gaps, node positions, required sound pressure.
- [calc.py](calc.py) — runnable calculator backing those tables.
- [ARRAY_AND_PHASE_LOCK.md](ARRAY_AND_PHASE_LOCK.md) — 19-channel layout and phase-coherence strategy.
- [FEASIBILITY_AND_SAFETY.md](FEASIBILITY_AND_SAFETY.md) — honest verdict, risks, and alternatives.
- [RESEARCH_AND_TOOLING.md](RESEARCH_AND_TOOLING.md) — internet-found projects, cross-platform decision, feather→mountain scale analysis.
- [HARDWARE_BRIDGE.md](HARDWARE_BRIDGE.md) — JSON schema, Teensy/FPGA path, control loop, interlocks.
- [cross_platform_app/](cross_platform_app/) — Flutter simulator app (source + already-built `build/web`).

## Quick numbers

| Quantity | Musical setup | Ultrasonic setup (40 kHz) |
|---|---|---|
| Wavelength | 0.33–5.7 m | 8.6 mm |
| λ/2 gap increment | 0.16–2.9 m | 4.3 mm |
| Node spacing | 0.16–2.9 m | 4.3 mm |
| Typical object that fits | >10 cm foam | <4.3 mm light particle |
| Required SPL (light foam) | ~172–184 dB | ~153 dB |
| Required SPL (water-like) | ~182–194 dB | ~166 dB |

**Recommendation:** prototype with a commercial/TinyLev-style 40 kHz levitator, map the 19 instruments onto a phase-locked array, and treat the `n·λ/2` rule as a tunable constraint on the emitter–reflector separation.
