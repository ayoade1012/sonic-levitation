# Bill of Materials — Bench Levitator

Based on the TinyLev/TeensyLev lineage referenced in `concept/RESEARCH_AND_TOOLING.md`.

| Qty | Part | Example | Purpose | Est. cost (USD) |
|---:|---|---|---|---:|
| 1 | Teensy 4.1 | PJRC | Controller, USB serial, timer | 32 |
| 19 | 40 kHz ultrasonic transducer | T40-16 / NU40C16T | Emitters | 20–40 |
| 19 | MOSFET gate driver | TC4427A / MIC4427 | Drive transducers from 3.3 V logic | 20 |
| 19 | DDS module | AD9833 breakout (25 MHz) | Phase-locked channels, 0.088° resolution — required by default firmware | 190 |
| 1 | Reflector + micrometer stage | aluminium plate + 0.01 mm stage | `L = n·λ/2` alignment | 40–80 |
| 1 | SPL microphone | ICS-43434 breakout or calibrated SLM | Node verification | 15–100 |
| 1 | Enclosure + interlock switch | acrylic box + NC microswitch | Safety | 30 |
| 1 | 5 V / 3 A supply | buck converter | Logic + drivers | 15 |
| 1 | Wiring, headers, connectors | — | Assembly | 20 |

**Prototype total:** ~US$170–300 with PWM back end.
**Full-precision total:** ~US$360–470 with 19 DDS modules.

## What this rig can realistically lift

| Object | Result |
|---|---|
| EPS bead (4 mm) | Yes, at ~40 kHz / 153 dB |
| Water droplet (2 mm) | Yes, high power |
| Feather (10 cm) | Only at ~1.4 kHz with a large array and enclosure |
| Rock sphere (10 cm) | ~185 dB — extreme, not recommended on a bench rig |
| Mountain | Impossible (would need ~225 dB) |

See `concept/CALCULATIONS.md` for the derivation and `concept/HARDWARE_BRIDGE.md`
for the control loop and interlocks.
