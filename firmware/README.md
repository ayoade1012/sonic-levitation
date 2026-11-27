# Sonic Levitation — Hardware Bridge

This folder turns the simulator's JSON export into a real 19-channel drive
signal. It is a **reference implementation**, not a certified levitator.

## Files

| File | Purpose |
|---|---|
| `src/main.ino` | Teensy 4.1 sketch: USB-serial JSON input, safety interlocks, output backend switch |
| `src/dds_backend.h` | AD9833 driver: 28-bit frequency + 12-bit phase per channel |
| `PROTOCOL.md` | The `sonic-levitation/v2` JSON schema plus text commands |
| `CALIBRATION.md` | Encoder setup, per-channel phase calibration, commissioning checks |
| `BOM.md` | Bill of materials for a TinyLev-style bench rig |

## Install

1. Install [Arduino IDE](https://www.arduino.cc/en/software) with
   [Teensyduino](https://www.pjrc.com/teensy/td_download.html), **or** use
   PlatformIO with `platform = teensy`.
2. Install the **ArduinoJson** library (7.x) via Library Manager.
3. Select board **Teensy 4.1**, USB type **Serial**.
4. Open `src/main.ino` and upload.

## Wire it

- Default build uses **19 AD9833 modules** on SPI. Chip-select pins are listed
  in `DDS_CS[]`; SPI pins are 11/12/13 on Teensy 4.1. Each AD9833 output goes
  through a MOSFET gate driver to its transducer.
- Amplitude is gate-only (`> 0.01` = on). Add an SPI digital potentiometer on
  each VOUT if you need true amplitude control.
- `ENCLOSURE_PIN` (27) uses `INPUT_PULLUP` with a normally-closed switch to
  ground: enclosure **closed = LOW = safe**. Output is disabled when open.
- `INTERLOCK_LED` (28) lights when the array is enabled.

Set `#define USE_DDS 0` in `main.ino` to use the prototype GPIO square-wave
backend instead (no SPI wiring, ~14° phase resolution).

## Safety (non-negotiable)

- The firmware **rejects** any frame where `fits_node` or `within_air_limit` is
  false, or where carrier frequency is outside 1–100 kHz.
- A **100 ms watchdog** drops all outputs if serial frames stop.
- The enclosure switch must be closed before output can enable.
- Never operate above the calculated SPL without an enclosure and hearing
  protection. See `concept/FEASIBILITY_AND_SAFETY.md`.

## Two output backends

- **DDS (default, `USE_DDS 1`)** — 19 AD9833 modules on SPI, each with a 28-bit
  frequency word and 12-bit phase register. Phase resolution at 40 kHz is
  360/4096 ≈ 0.088°, driven from the same 25 MHz reference clock, so channels
  stay phase-locked. This is the backend for a real trap.
- **Prototype PWM (`USE_DDS 0`)** — a 1 MHz `IntervalTimer` runs 19
  phase-accumulator square waves from GPIO. ~14° phase resolution and
  gate-only amplitude; fine for visualising, not for a tight trap.

## First test

1. Open serial monitor at 115200 baud.
2. In the web/desktop app, set an EPS-bead preset, tap **Auto-focus phases**,
   then **Copy JSON**.
3. Paste the whole JSON as one line into the serial monitor and press Enter.
4. Expect a telemetry line back: `{"enabled":1,"carrier":...,"channels":19}`.
5. Verify node positions with a microphone before attempting levitation.
