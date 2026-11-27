# Calculations — Sonic Levitation

All numbers assume air at 20 °C, 1 atm: `c = 343 m/s`, `ρ₀ = 1.204 kg/m³`, `g = 9.81 m/s²`, `p_ref = 20 µPa`. Reproduce with [calc.py](calc.py).

## 1. Core formulas

| Quantity | Formula |
|---|---|
| Wavelength | `λ = c / f` |
| Resonance gap | `L = n · λ/2`, `n = 1, 2, 3, …` |
| Pressure-node positions | `x = (2m+1) · λ/4`, `m = 0 … n−1` |
| Wavenumber | `k = 2π f / c` |
| Acoustic energy density | `E_ac = p_peak² / (2 ρ₀ c²)` |
| Acoustic contrast factor | `Φ ≈ 2/3` for a rigid or water-like object in air |
| Max radiation force (small sphere, `ka < 1`) | `F_max = (π/4) a³ k Φ E_ac` |
| Weight | `mg = (4/3) π a³ ρ_p g` |
| Required peak pressure | `p_peak = √[32 ρ₀ c² ρ_p g / (3 k Φ)] ≈ 1.10×10⁶ · √(ρ_p/1000) / √f  Pa` |
| Sound pressure level | `L_p = 20 log₁₀(p_peak / (√2 · p_ref))` dB |

`p_peak` is the pressure amplitude; SPL uses `p_rms = p_peak/√2`. The object radius `a` cancels out — for small objects, levitation pressure depends on **density**, not size. Size instead determines whether the object fits between nodes (`diameter < λ/2`) and whether the Rayleigh formula applies (`a < λ/2π`).

## 2. Musical pitches → reflector gaps

| Source | Frequency | λ | λ/2 (one gap increment) | Example gaps `n=1,2,3` |
|---|---:|---:|---:|---|
| Bass drum | 60 Hz | 5.72 m | 2.86 m | 2.86 / 5.72 / 8.58 m |
| Bass drum | 100 Hz | 3.43 m | 1.72 m | 1.72 / 3.43 / 5.15 m |
| Tom | 150 Hz | 2.29 m | 1.14 m | 1.14 / 2.29 / 3.43 m |
| Snare (fundamental) | 180 Hz | 1.91 m | 0.95 m | 0.95 / 1.91 / 2.86 m |
| Trumpet B♭3 | 233 Hz | 1.47 m | 0.736 m | 0.736 / 1.47 / 2.21 m |
| Trumpet A4 | 440 Hz | 0.780 m | 0.389 m | 0.389 / 0.780 / 1.17 m |
| Trumpet C6 | 1046 Hz | 0.328 m | 0.164 m | 0.164 / 0.328 / 0.491 m |

A single rigid reflector cannot simultaneously satisfy all of these gaps. This is the first hard constraint: **one carrier frequency, one gap**.

## 3. Ultrasonic carriers → practical gaps

| Carrier | λ | λ/2 = node spacing | Max object diameter (fits one node) | Rayleigh limit `a < λ/2π` |
|---:|---:|---:|---:|---:|
| 17 kHz | 20.2 mm | 10.1 mm | ~10 mm | a < 3.2 mm |
| 20 kHz | 17.2 mm | 8.58 mm | ~8.6 mm | a < 2.7 mm |
| 25 kHz | 13.7 mm | 6.86 mm | ~6.9 mm | a < 2.2 mm |
| 40 kHz | 8.58 mm | 4.29 mm | ~4.3 mm | a < 1.4 mm |

Example: 40 kHz, `n = 10` → `L = 42.9 mm`; nodes at 2.14, 6.43, 10.72, 15.01, 19.29, 23.58, 27.86, 32.16, 36.44, 40.72 mm from the emitter.

## 4. Required SPL

Two reference objects:

- **Light foam** — expanded polystyrene, `ρ_p ≈ 50 kg/m³`.
- **Water-like** — droplet or dense small solid, `ρ_p ≈ 1000 kg/m³`.

| Frequency | Object | `p_peak` required | SPL required | Verdict |
|---:|---|---:|---:|---|
| 60 Hz | water-like | 142 kPa | **194 dB** | At the physical maximum in air; impossible in practice |
| 60 Hz | light foam | 31.8 kPa | 181 dB | Extreme, nonlinear, unsafe |
| 233 Hz | water-like | 72.2 kPa | 188 dB | Impractical |
| 233 Hz | light foam | 16.1 kPa | 175 dB | Impractical for an audience |
| 440 Hz | water-like | 52.5 kPa | 185 dB | Impractical |
| 440 Hz | light foam | 11.8 kPa | 172 dB | Very high but within lab capability |
| 1046 Hz | water-like | 34.1 kPa | 182 dB | Impractical |
| 1046 Hz | light foam | 7.62 kPa | 169 dB | Borderline |
| 17 kHz | water-like | 8.45 kPa | 170 dB | Achievable with horns |
| 17 kHz | light foam | 1.89 kPa | 157 dB | Comfortable within lab systems |
| 20 kHz | water-like | 7.79 kPa | 169 dB | Achievable |
| 20 kHz | light foam | 1.74 kPa | 156 dB | Standard levitator range |
| 40 kHz | water-like | 5.51 kPa | 166 dB | Achievable |
| 40 kHz | light foam | 1.23 kPa | 153 dB | Standard levitator range |

**194 dB** is the theoretical undistorted limit in air (`p_rms ≈ 101 kPa`). The 60 Hz water-like case lands exactly there — musical frequencies cannot levitate dense objects.

## 5. Implications for the design

1. Use a **20–40 kHz carrier** for the standing wave. That puts gaps in the 4–9 mm range and SPL in the 153–169 dB range.
2. Keep the levitated object **smaller than λ/2** — a few millimetres at 40 kHz. A 10 cm object needs a sub-2 kHz carrier; for dense rock that means ~185 dB, extreme but still below 194 dB. The ceiling `d_max ≈ 126/ρ_p` m rules out mountains.
3. The instruments' pitches are **not** the levitation frequencies. Map them onto carrier amplitude/phase instead (see `ARRAY_AND_PHASE_LOCK.md`).
4. Tune the reflector gap in **λ/4 steps**: moving it by λ/4 shifts the trap from one pressure node to the adjacent one. A micrometer stage is essential.
5. If the object must be larger than a few millimetres, abandon acoustic standing-wave trapping and use a different mechanism (aerodynamic, magnetic, or optical).
