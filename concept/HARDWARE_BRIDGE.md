# Hardware Bridge — From Simulator to Real Rig

The Flutter app exports a JSON "hardware config". This document defines how a real controller consumes it.

## 1. Export schema (from `lib/main.dart`)

```json
{
  "carrier_hz": 40000.0,
  "wavelength_m": 0.008575,
  "gap_m": 0.04288,
  "resonance_n": 10,
  "node_m": 0.01929,
  "object": { "diameter_m": 0.004, "density_kg_m3": 50.0 },
  "required_spl_db": 153.4,
  "fits_node": true,
  "within_air_limit": true,
  "channels": [
    { "id": "D1", "type": "drum",    "angle_deg": -45, "amplitude": 0.8, "phase_deg": 0.0 },
    { "id": "T1", "type": "trumpet", "angle_deg": 20,  "amplitude": 0.8, "phase_deg": 160.0 }
  ]
}
```

There are 19 channels: `D1…D13` then `T1…T6`; angles run −45° to +45° in 5° steps.

## 2. Recommended controller chain

```
Flutter app (USB serial / WebSocket) → Teensy 4.1 or FPGA → DDS/PWM amps → 19 ultrasonic emitters
                                      ↑
                     SPL sensor + camera + reflector-stage encoder
```

- **Teensy path:** start from [`vindar/Teensylev-V2`](https://github.com/vindar/Teensylev-V2). For 19 independently phased channels, use an external DDS or LED-array driver rather than bare PWM; phase resolution must be < 1° at 40 kHz.
- **FPGA path:** refer to [`leastrobino/acoustic-levitation`](https://github.com/leastrobino/acoustic-levitation) (VHDL/DE0-Nano) for deterministic phase generation.
- **Phase solver:** [`alexandermm/AcousticLev`](https://github.com/alexandermm/AcousticLev) can precompute per-emitter phases for a target trap point.

## 3. Control loop (10 ms budget)

1. Read latest JSON frame; reject if `fits_node` or `within_air_limit` is false.
2. Clamp each `amplitude` to `[0, 1]`; enforce a global power ceiling.
3. Convert `phase_deg` to DDS phase words: `word = round(phase_deg / 360 · 2^N)`.
4. Apply per-channel calibration offsets `δ_i` measured with a reference microphone.
5. Set `n` and verify `gap_m ≈ n · λ/2` from the reflector encoder before enabling output.
6. Stream SPL and object-position telemetry back to the app.
7. Watchdog: if serial frames stop for > 100 ms, ramp amplitude to zero.

## 4. Safety interlocks

- Enclosure switch must be closed before emitters enable.
- Hard limit: calculated SPL ≤ 194 dB; software warning above 140 dB.
- Reflector must be within ±1° of perpendicular and at an allowed λ/4 detent.
- Object must satisfy `diameter_m < wavelength_m / 2`.
- Over-temperature cutoff on each amplifier.

## 5. Real-life commissioning order

1. Bench-test one emitter + reflector with a commercial 40 kHz kit.
2. Verify node positions against `gap_m` and `node_m` from the app.
3. Bring up 19 channels with the JSON bridge, phases all zero.
4. Add calibration offsets, then instrument-triggered modulation.
5. Enable feedback and enclosure interlocks before any audience demonstration.

**Note:** no builds or heavy commands were run while creating this document; it is source-only design work.
