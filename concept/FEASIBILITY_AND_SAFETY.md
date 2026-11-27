# Feasibility & Safety Assessment

## 1. Verdict by architecture

| Architecture | Viable? | Reason |
|---|---|---|
| 13 drums + 6 trumpets as the direct wave sources | **No** | 60–1046 Hz → metre-scale gaps, 169–194 dB, not phase-coherent |
| One 20–40 kHz transducer + passive reflector; instruments as controllers | **Yes** | Standard acoustic levitation; mm-scale light objects at 153–169 dB |
| 19 phase-locked ultrasonic emitters on the 90° arc + reflector | **Yes, advanced** | Gives steering and choreography; needs calibration and feedback |
| Levitating objects much larger than ~1 m acoustically | **No** | At the 194 dB air ceiling, `d_max ≈ 126/ρ_p` m: rock ~1 m, feather-like material ~95 m |
| Full 360° phased array instead of a 90° arc | Best stability | Confines the object from all sides; departs from the original sketch |

## 2. Main risks

1. **Sound pressure level.** A working trap at 40 kHz needs ~153 dB for light foam and ~166 dB for water-like objects. At 60 Hz a dense object needs ~194 dB — the theoretical maximum undistorted SPL in air. This is not audience-safe.
2. **Nonlinearity and heating.** Above roughly 160 dB, air nonlinearity distorts the wave, generates harmonics, and heats the trap region. The clean `λ/2` model stops being exact.
3. **Object size.** The object must be smaller than the node spacing `λ/2`. At 40 kHz that is 4.3 mm. A 10 cm rock needs a ~1.37 kHz carrier and ~185 dB — extreme but still below the 194 dB air ceiling; a 1 km mountain would need ~225 dB and is impossible.
4. **Lateral stability.** A single standing-wave axis gives good vertical trapping but weak sideways confinement. Use a concave/dished reflector, a second opposing array, or a full phased array.
5. **Phase drift.** Temperature changes shift `c` and hence λ; cable length differences and transducer tolerances add phase error. Without PLL + feedback the trap wanders.
6. **Reflector alignment.** A tilted reflector creates a lateral force that pushes the object out of the trap. Require perpendicularity within ~1°.
7. **Latency.** Instrument triggers should move the object within ~10 ms to feel responsive; audio analysis and DDS updates must be real-time.

## 3. Safety measures

- Put the entire levitation zone in an **interlocked enclosure**; the field should not be accessible while active.
- Treat any exposure above 140 dB as hazardous: hearing protection mandatory, limited dwell time, remote operation.
- Never aim for the 194 dB limit; design with margin and measure SPL at the focus.
- Prefer light, non-fragile objects (EPS/polystyrene beads ≤ 4 mm at 40 kHz). Avoid liquids or dense objects at high power.
- Monitor SPL, emitter temperature, and object position continuously; shut down on feedback loss.
- Start with a **commercial 40 kHz levitator kit** to validate the `n·λ/2` rule before building a 19-channel custom array.

## 4. Alternatives if the object must be bigger

| Method | Object scale | Trade-off |
|---|---|---|
| Aerodynamic levitation (air jet) | mm–cm | Low SPL, but noisy airflow and different aesthetic |
| Magnetic levitation | mm–cm | Only magnetic/conductive objects |
| Optical tweezers | µm | Transparent particles only, optical safety |
| Holographic ultrasonic phased array | mm, multiple traps | No physical reflector needed; higher cost/complexity |
| Leidenfrost / acoustic near-field | droplets | Very small scale, hot surface |

## 5. Recommended development path

- **Phase 0 — Model.** Run [calc.py](calc.py), confirm gap and SPL numbers for the chosen object.
- **Phase 1 — Prove the physics.** Commercial 40 kHz transducer + adjustable reflector + 2–4 mm EPS bead; verify `L = n·λ/2` and node hopping in λ/4 steps.
- **Phase 2 — Add the array.** 19 phase-locked ultrasonic emitters on the 90° arc; mount visible drum/trumpet controllers; implement the mappings from `ARRAY_AND_PHASE_LOCK.md`.
- **Phase 3 — Perform safely.** Enclosure, interlock, feedback, SPL logging, then choreography.

**Bottom line:** your half-wavelength rule is right and is the backbone of the design. The necessary correction is to separate *musical pitch* from *levitation carrier*: let 20–40 kHz ultrasound do the lifting, and let the 19 instruments conduct it.
