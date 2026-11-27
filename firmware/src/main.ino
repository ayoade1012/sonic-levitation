/*
 * Sonic Levitation — Teensy 4.1 reference controller
 *
 * Reads one `sonic-levitation/v2` JSON frame per line from USB serial and
 * drives 19 ultrasonic channels. Safety gates are enforced before output.
 * Requires ArduinoJson 7.x and Teensyduino.
 *
 * MIT-style note: this source is part of a proprietary Sharp Studio project.
 */

#include <Arduino.h>
#include <ArduinoJson.h>
#include <string.h>

constexpr int CHANNELS = 19;

// Avoid USB pins (0 and 1 are serial on some boards; Teensy USB is separate).
// Adjust to your breakout wiring.
constexpr uint8_t PIN[CHANNELS] = {
  2, 3, 4, 5, 6, 7, 8, 9, 10, 11,
  12, 14, 15, 16, 17, 18, 19, 20, 21
};
constexpr uint8_t ENCLOSURE_PIN = 22;  // INPUT_PULLUP, NC switch to GND
constexpr uint8_t INTERLOCK_LED = 23;

constexpr unsigned long WATCHDOG_MS = 100;
constexpr uint32_t TICK_HZ = 1000000UL;  // 1 MHz prototype timer
constexpr uint32_t TWO32 = 4294967296UL;

float amplitude[CHANNELS] = {0};
float phaseDeg[CHANNELS] = {0};
uint32_t accum[CHANNELS] = {0};
uint32_t increment[CHANNELS] = {0};

float carrierHz = 40000.0f;
unsigned long lastFrame = 0;
bool enabled = false;

IntervalTimer timer;

// ---------------------------------------------------------------------------
// Safety
// ---------------------------------------------------------------------------

bool interlockOk() {
  // Normally-closed switch to ground with INPUT_PULLUP:
  // enclosure closed -> pin LOW -> safe; open -> HIGH -> unsafe.
  return digitalReadFast(ENCLOSURE_PIN) == LOW;
}

void allOff(const char* reason) {
  enabled = false;
  for (int i = 0; i < CHANNELS; i++) {
    amplitude[i] = 0.0f;
    digitalWriteFast(PIN[i], LOW);
  }
  digitalWriteFast(INTERLOCK_LED, LOW);
  if (reason != nullptr) {
    Serial.printf("{\"enabled\":0,\"reason\":\"%s\",\"interlock\":%d}\n",
                  reason, interlockOk() ? 1 : 0);
  }
}

// ---------------------------------------------------------------------------
// Channel output
//
// PROTOTYPE BACKEND: a 32-bit phase accumulator clocked at 1 MHz produces a
// square wave at `carrierHz`, with the top bit as the output. Phase resolution
// at 40 kHz is 360/25 = 14.4 degrees -- fine for visualising, not for a tight
// trap. Amplitude is gate-only in this backend.
//
// FOR A REAL TRAP: replace this function with an AD9833 register write per
// channel (or a multi-channel DDS such as the AD9106):
//   writeRegister(chan, FREQ0, (uint32_t)(carrierHz * TWO32 / REF_CLK));
//   writeRegister(chan, PHASE0, (uint16_t)(phaseDeg[chan] / 360.0 * 4096));
//   setGain(chan, amplitude[chan]);
// That yields <1 degree phase resolution and true amplitude control.
// ---------------------------------------------------------------------------

void writeChannel(int i) {
  if (!enabled || amplitude[i] <= 0.01f) {
    digitalWriteFast(PIN[i], LOW);
    return;
  }
  accum[i] += increment[i];
  digitalWriteFast(PIN[i], (accum[i] & 0x80000000UL) ? HIGH : LOW);
}

void timerIsr() {
  for (int i = 0; i < CHANNELS; i++) writeChannel(i);
}

// ---------------------------------------------------------------------------
// JSON frame
// ---------------------------------------------------------------------------

void applyFrame(const String& line) {
  JsonDocument doc;
  DeserializationError err = deserializeJson(doc, line);
  if (err) {
    allOff("bad_json");
    return;
  }

  const char* schema = doc["schema"] | "";
  if (strcmp(schema, "sonic-levitation/v2") != 0) {
    // Legacy frames without a schema are still accepted if they have channels.
    if (!doc["channels"].is<JsonArray>()) {
      allOff("bad_schema");
      return;
    }
  }

  bool safe = (doc["fits_node"] | false) && (doc["within_air_limit"] | false);
  if (!safe) {
    allOff("safety_gate");
    return;
  }

  float f = doc["carrier_hz"] | 0.0f;
  if (f < 1000.0f || f > 100000.0f) {
    allOff("frequency_range");
    return;
  }

  JsonArray ch = doc["channels"];
  if (ch.size() != CHANNELS) {
    allOff("channel_count");
    return;
  }

  carrierHz = f;
  const uint32_t inc = (uint32_t)(carrierHz * (double)TWO32 / (double)TICK_HZ);

  for (int i = 0; i < CHANNELS; i++) {
    amplitude[i] = constrain((float)(ch[i]["amplitude"] | 0.0f), 0.0f, 1.0f);
    float phase = fmodf((float)(ch[i]["phase_deg"] | 0.0f), 360.0f);
    if (phase < 0) phase += 360.0f;
    phaseDeg[i] = phase;
    increment[i] = inc;
    accum[i] = (uint32_t)(phaseDeg[i] / 360.0 * (double)TWO32);
  }

  // Verify reflector gap from the external encoder before enabling. Left as a
  // hook: wire a linear encoder to ANALOG_IN and compare to doc["gap_m"].
  // if (!gapMatches(doc["gap_m"] | 0.0f)) { allOff("gap_mismatch"); return; }

  enabled = interlockOk();
  digitalWriteFast(INTERLOCK_LED, enabled ? HIGH : LOW);
  lastFrame = millis();

  Serial.printf("{\"enabled\":%d,\"carrier\":%.1f,\"channels\":%d,\"interlock\":%d}\n",
                enabled ? 1 : 0, carrierHz, CHANNELS, interlockOk() ? 1 : 0);
}

// ---------------------------------------------------------------------------

void setup() {
  Serial.begin(115200);
  pinMode(ENCLOSURE_PIN, INPUT_PULLUP);
  pinMode(INTERLOCK_LED, OUTPUT);
  for (int i = 0; i < CHANNELS; i++) {
    pinMode(PIN[i], OUTPUT);
    digitalWriteFast(PIN[i], LOW);
  }
  timer.begin(timerIsr, 1000000UL / TICK_HZ);  // 1 MHz
}

void loop() {
  if (Serial.available() > 0) {
    String line = Serial.readStringUntil('\n');
    line.trim();
    if (line.length() > 0) applyFrame(line);
  }

  if (enabled && (millis() - lastFrame > WATCHDOG_MS)) allOff("watchdog");
  if (enabled && !interlockOk()) allOff("interlock");

  delay(1);
}
