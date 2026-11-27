# Array Layout & Phase-Lock Design

## 1. 19 channels on a 90° arc

Place all 19 emitters on a circle of radius `R` around the object at the origin. The arc spans −45° to +45° measured from the emitter→reflector axis; every emitter points at the focus.

| Group | Angles (5° steps) | Count |
|---|---|---:|
| Drums | −45, −40, −35, −30, −25, −20, −15, −10, −5, 0, +5, +10, +15 | 13 |
| Trumpets | +20, +25, +30, +35, +40, +45 | 6 |

Because every source is the same distance `R` from the focus, **equal drive phase already sums constructively at the object**. Calibration offsets are the only per-channel correction needed at the focus; steering requires deliberate phase shifts.

## 2. Satisfying the gap rule while keeping the object at a node

Set coordinates: focus `O = 0`, emitter plane at `x = +R`, rigid reflector plane at `x = −D`. The gap is

```
L = R + D = n · λ/2
```

For the focus itself to be a pressure node (not an antinode), the reflector must be an odd number of quarter-wavelengths from it:

```
D = (2m+1) · λ/4
```

Substituting gives `R = (2n − 2m − 1) · λ/4`. Since `n` and `m` are integers, **both `R` and `D` must be odd multiples of λ/4**. Their sum is then an even multiple of λ/4, i.e. an integer multiple of λ/2, as required.

**Worked example at 40 kHz** (`λ = 8.575 mm`, `λ/4 = 2.144 mm`):

- Choose `R = 95 · λ/4 = 203.7 mm`
- Choose `D = 7 · λ/4 = 15.0 mm`
- Then `L = 218.7 mm = 51 · λ/2` (n = 51)
- The object at `x = 0` is `7λ/4` from the reflector → a pressure node.

Swapping the odd integers (e.g. `R = 7λ/4`, `D = 95λ/4`) puts the reflector far behind the object and the emitters close in; either satisfies the physics. In practice, put the reflector on a **micrometer stage with λ/4 detents** so you can hop between trap nodes.

## 3. Phase-coherent drive architecture

```
  drums / trumpets
        │  (audio interface, trigger + pitch detection)
        ▼
  mapping layer ──────────────┐
        │                    │
        ▼                    ▼
  DDS / FPGA 19 ch     master 40 kHz oscillator + PLL
        │                    │
        ▼                    ▼
  19 phase-locked amps ── calibration offsets δ_i
        │
        ▼
  19 ultrasonic emitters on the arc
        ▲
        └── camera / SPL sensor feedback
```

- **Master oscillator** at `f_c` (e.g. 40 kHz) drives every channel through a PLL/DDS; no channel free-runs.
- **Drive phase for emitter i:** `φ_i = k·|r_i − r_focus| + φ₀ + δ_i (mod 2π)`. With equal radii, `|r_i − r_focus| = R`, so `φ_i` is common; `δ_i` compensates transducer/cable response.
- **Reflector contribution:** treat it as an image source at `x = −(2D + R)`. The extra path `2D + R = L` is an integer multiple of `λ/2`, so the reflected wave reinforces the standing wave.
- **Temperature drift:** `c` changes ≈ 0.6 m/s per °C; at 40 kHz that shifts λ by ≈ 0.02%/°C (≈ 1 µm/°C in gap position). Use feedback from a position sensor, not a fixed gap alone.
- **Target:** < 1° phase error between channels at 40 kHz, and reflector perpendicularity within ~1°.

## 4. How the instruments drive the field

The instruments should **modulate** the carrier, not replace it. Suggested mappings:

| Instrument gesture | Carrier parameter | Perceptible effect |
|---|---|---|
| Drum hit | Amplitude envelope `A_i(t)` on one or more channels | Trap stiffens / object kicks upward |
| Drum roll | Rapid amplitude tremolo | Object buzzes at the node |
| Trumpet sustained note | Phase offset `Δφ_i` proportional to pitch | Trap shifts laterally along the arc |
| Trumpet glide | Ramp on `Δφ_i` | Smooth object motion |
| Combined 19-channel hit | Uniform phase ramp | Object lifted to adjacent pressure node |

Keep **all 19 carrier frequencies identical**. Adding different note frequencies as carriers would destroy the single standing wave. If a pitch needs to be "heard," reproduce it on ordinary speakers outside the levitation enclosure, driven by the same trigger events.

## 5. Why literal drums/trumpets cannot be the wave sources

- Their fundamentals (60–1046 Hz) need reflector gaps of 0.16–2.9 m, not a tabletop setup.
- Required SPL for levitation is 169–194 dB — beyond safe or practical performance.
- They are broadband and not phase-locked; the trap would jitter or collapse.
- Fix: mount a small ultrasonic emitter at each instrument location. The instrument stays visible and playable as a **controller**; the hidden emitter does the physics.

## 6. Commissioning checklist

1. Verify each channel's phase with a reference microphone at the focus.
2. Set `R` and `D` to odd multiples of λ/4; confirm `L = n·λ/2` with a ruler/micrometer.
3. Sweep reflector position and find the strongest trap (max SPL at node, min at antinode).
4. Insert a ≤4 mm EPS sphere at 40 kHz; confirm capture for ≥10 s.
5. Trigger instruments one at a time; confirm object motion matches the intended mapping.
6. Log SPL and object position; close the feedback loop.
