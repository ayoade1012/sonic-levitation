# Wire Protocol — `sonic-levitation/v2`

The Flutter app copies one pretty-printed JSON object to the clipboard. The
firmware accepts either pretty-printed or single-line JSON (it reads until a
newline and ignores whitespace).

## Example frame

```json
{
  "schema": "sonic-levitation/v2",
  "carrier_hz": 40000.0,
  "wavelength_m": 0.008575,
  "gap_m": 0.04288,
  "resonance_n": 10,
  "node_m": 0.01929,
  "arc_radius_m": 0.04288,
  "reflector_x_m": -0.02358,
  "focus_db_vs_mean": 12.4,
  "focus_db_vs_peak": -3.1,
  "object": {
    "diameter_m": 0.004,
    "density_kg_m3": 50.0
  },
  "required_spl_db": 153.4,
  "fits_node": true,
  "within_air_limit": true,
  "channels": [
    {
      "id": "D1",
      "type": "drum",
      "angle_deg": -45,
      "x_m": 0.03032,
      "y_m": -0.03032,
      "amplitude": 1.0,
      "phase_deg": 123.4
    }
  ]
}
```

`channels` always contains exactly 19 entries: `D1…D13`, then `T1…T6`.

## Field contract

| Field | Type | Firmware action |
|---|---|---|
| `schema` | string | Must be `sonic-levitation/v2`; older `channels`-only frames are accepted with a warning |
| `carrier_hz` | number | Clamped to 1000–100000 Hz |
| `gap_m` | number | Expected reflector distance; verify against stage encoder |
| `node_m` | number | Trap position from the reflector face |
| `arc_radius_m` | number | Radius of the 19 emitters around the object |
| `reflector_x_m` | number | Reflector plane in array coordinates |
| `focus_db_vs_mean` | number | Quality metric from the field solver; not used for control |
| `fits_node` | bool | **Safety gate** — if false, all outputs off |
| `within_air_limit` | bool | **Safety gate** — if false, all outputs off |
| `channels[].amplitude` | number | Clamped to 0..1 |
| `channels[].phase_deg` | number | Wrapped to 0..360 |

## Text commands (firmware ← operator)

These are sent as plain lines in the serial monitor instead of JSON.

| Command | Effect |
|---|---|
| `CAL?` | Prints the stored 19 phase offsets |
| `CAL:[0,1,...]` | Stores phase offsets in EEPROM (see `CALIBRATION.md`) |
| `TEST:n` | Drives only channel `n` (0–18); `TEST:-1` restores all channels |
| `ENC:scale:offset:tolerance` | Configures the reflector encoder in metres per ADC unit; negative tolerance disables the check |

## Telemetry (firmware → app)

One line per accepted frame:

```json
{"enabled":1,"carrier":40000.0,"channels":19,"interlock":1,
 "gap_err_mm":0.042,"test":-1}
```

Rejections:

```json
{"enabled":0,"reason":"safety_gate","interlock":1}
{"enabled":0,"reason":"gap_mismatch","interlock":1}
{"enabled":0,"reason":"watchdog","interlock":1}
```

`gap_err_mm` is measured minus expected, in millimetres; it is 0 when the
encoder check is disabled.
