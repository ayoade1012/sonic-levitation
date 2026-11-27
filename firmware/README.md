# Sonic Levitation — Hardware Bridge

This folder turns the simulator's JSON export into a real 19-channel drive
signal. It is a **reference implementation**, not a certified levitator.

## Files

| File | Purpose |
|---|---|
| `src/main.ino` | Teensy 4.1 sketch: USB-serial JSON input, safety interlocks, DDS/PWM output |
| `PROTOCOL.md` | The `sonic-levitation/v2` JSON schema the app exports |
| `BOM.md` | Bill of materials for a TinyLev-style bench rig |

## Install

1. Install [Arduino IDE](https://www.arduino.cc/en/software) with
   [Teensyduino](https://www.pjrc.com/teensy/td_download.html), **or** use
   PlatformIO with `platform = teensy`.
2. Install the **ArduinoJson** library (7.x) via Library Manager.
3. Select board **Teensy 4.1**, USB type **Serial**.
4. Open `src/main.ino` and upload.

## Wire it

- Each channel gets one GPIO from `PIN[]` in `main.ino` through a MOSFET gate
  driver to its ultrasonic transducer.
- `ENCLOSURE_PIN` (default 22) uses `INPUT_PULLUP` with a normally-closed switch
  to ground: enclosure **closed = LOW = safe**. Output is disabled when open.
- `INTERLOCK_LED` (default 23) lights when the array is enabled.

## Safety (non-negotiable)

- The firmware **rejects** any frame where `fits_node` or `within_air_limit` is
  false, or where carrier frequency is outside 1–100 kHz.
- A **100 ms watchdog** drops all outputs if serial frames stop.
- The enclosure switch must be closed before output can enable.
- Never operate above the calculated SPL without an enclosure and hearing
  protection. See `concept/FEASIBILITY_AND_SAFETY.md`.

## Two output backends

`main.ino` ships with a **prototype PWM backend**: a 1 MHz `IntervalTimer`
drives 19 phase-accumulator square waves directly from GPIO. At 40 kHz this
gives ~14° phase resolution — enough to see focusing, not enough for a sharp
trap.

For a real trap, replace `writeChannel()` with the AD9833 DDS register sequence
documented in the sketch comments. That gives <1° phase resolution and proper
amplitude control, at the cost of 19 SPI devices (or a DDS IC with many
channels, e.g. AD9106).

## First test

1. Open serial monitor at 115200 baud.
2. In the web/desktop app, set an EPS-bead preset, tap **Auto-focus phases**,
   then **Copy JSON**.
3. Paste the whole JSON as one line into the serial monitor and press Enter.
4. Expect a telemetry line back: `{"enabled":1,"carrier":...,"channels":19}`.
5. Verify node positions with a microphone before attempting levitation.
