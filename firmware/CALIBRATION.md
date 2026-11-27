# Calibration & Commissioning — Sonic Levitation

Do this before attempting levitation. All commands are plain text sent over the
USB serial monitor at 115200 baud.

## 0. Prerequisites

- Enclosure closed (interlock LED on), DDS modules wired, reflector on a
  micrometer stage with an analogue linear encoder on `A0`.
- A reference microphone at the intended trap position. A USB sound card with
  a phone app that shows phase/spectrum is enough for bench work.

## 1. Set the reflector gap

The app exports `gap_m = n·λ/2`. At 40 kHz, `λ/2 = 4.2875 mm`; one step of `n`
moves the reflector by that amount.

Move the stage to `gap_m`, then tell the firmware how to read the encoder:

```
ENC:<metres_per_ADU>:<offset_m>:<tolerance_m>
```

Example for a 0–3.3 V encoder on a 10-bit ADC with zero offset and 0.2 mm
tolerance:

```
ENC:0.003225806:0:0.0002
```

A negative tolerance disables the gap check (default) — useful before the
encoder is wired. When enabled, a frame whose `gap_m` disagrees with the
encoder is rejected with `{"enabled":0,"reason":"gap_mismatch"}`.

## 2. Measure each channel's arrival phase

Drive one channel at a time:

```
TEST:0     ... drive D1 only
TEST:12    ... drive D13 only
TEST:13    ... drive T1 only
TEST:-1    ... all off
```

Record the phase reported by the microphone at the trap for each of the 19
channels into a CSV:

```csv
channel,phase_deg,amplitude
0,123.4,0.91
1,115.8,0.88
...
18,201.3,0.85
```

`amplitude` is the received level; it weights the circular mean so noisy
channels count less.

## 3. Compute and store offsets

```sh
python3 validation/calibration.py measurements.csv
```

Output looks like:

```
CAL:[12.34,19.01,7.88,...]
```

Paste that whole line into the serial monitor. The firmware stores the offsets
in EEPROM and replies `{"calibration":"saved"}`. They survive power cycles and
are added to every future `phase_deg`.

Verify with:

```
CAL?
```

## 4. Re-check the array

Send a normal JSON frame from the app. Telemetry now includes the gap error:

```json
{"enabled":1,"carrier":40000.0,"channels":19,"interlock":1,
 "gap_err_mm":0.042,"test":-1}
```

In the app, tap **Auto-focus phases** before copying JSON — the solver already
compensates geometry, and the calibration offsets correct the remaining
hardware skew. The reported `focus_db_vs_mean` should improve.

## 5. Safety re-check before output

- Confirm the enclosure interlock opens output: `{"reason":"interlock"}`.
- Confirm a stale frame triggers `{"reason":"watchdog"}` within 100 ms.
- Confirm a frame with `"fits_node": false` is rejected with `"safety_gate"`.
- Confirm the required SPL is below 194 dB in the app before enabling.

Only then attempt to trap a bead. Start with the EPS-bead preset (4 mm, 50
kg/m³, ~153 dB) — it is the most forgiving target.
