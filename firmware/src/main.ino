/*
 * Sonic Levitation — Teensy 4.1 controller
 *
 * Reads one `sonic-levitation/v2` JSON frame per line from USB serial and
 * drives 19 ultrasonic channels. Safety gates are enforced before output.
 * Requires ArduinoJson 7.x and Teensyduino.
 *
 * Part of a proprietary Sharp Studio project.
 */

#include <Arduino.h>
#include <ArduinoJson.h>
#include <string.h>

// 1 = 19x AD9833 DDS (recommended: <1 degree phase, true frequency lock)
// 0 = prototype GPIO square waves (~14 degree phase steps, gate-only amplitude)
#define USE_DDS 1

#if USE_DDS
#include "dds_backend.h"
#endif

constexpr int CHANNELS = 19;

// SPI pins on Teensy 4.1 are 11 (MOSI), 12 (MISO), 13 (SCK). These chip-select
// pins deliberately avoid them. `PIN` is used only by the prototype backend.
constexpr uint8_t DDS_CS[CHANNELS] = {
  2, 3, 4, 5, 6, 7, 8, 9, 14, 15,
  16, 17, 18, 19, 20, 21, 24, 25, 26
};
constexpr uint8_t PIN[CHANNELS] = {
  2, 3, 4, 5, 6, 7, 8, 9, 14, 15,
  16, 17, 18, 19, 20, 21, 24, 25, 26
};
constexpr uint8_t ENCLOSURE_PIN = 27;  // INPUT_PULLUP, NC switch to GND
constexpr uint8_t INTERLOCK_LED = 28;

constexpr unsigned long WATCHDOG_MS = 100;
constexpr uint32_t TICK_HZ = 1000000UL;
constexpr uint32_t TWO32 = 4294967296UL;

float amplitude[CHANNELS] = {0};
float phaseDeg[CHANNELS] = {0};
uint32_t accum[CHANNELS] = {0};
uint32_t increment[CHANNELS] = {0};

float carrierHz = 40000.0f;
unsigned long lastFrame = 0;
bool enabled = false;

#if USE_DDS
AD9833Channel dds[CHANNELS] = {
  DDS_CS[0], DDS_CS[1], DDS_CS[2], DDS_CS[3], DDS_CS[4],
  DDS_CS[5], DDS_CS[6], DDS_CS[7], DDS_CS[8], DDS_CS[9],
  DDS_CS[10], DDS_CS[11], DDS_CS[12], DDS_CS[13], DDS_CS[14],
  DDS_CS[15], DDS_CS[16], DDS_CS[17], DDS_CS[18]
};
#else
IntervalTimer timer;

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
#endif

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
#if USE_DDS
    dds[i].disable();
#else
    digitalWriteFast(PIN[i], LOW);
#endif
  }
  digitalWriteFast(INTERLOCK_LED, LOW);
  if (reason != nullptr) {
    Serial.printf("{\"enabled\":0,\"reason\":\"%s\",\"interlock\":%d}\n",
                  reason, interlockOk() ? 1 : 0);
  }
}

// ---------------------------------------------------------------------------
// Output programming
// ---------------------------------------------------------------------------

void programChannels() {
#if USE_DDS
  for (int i = 0; i < CHANNELS; i++) {
    if (amplitude[i] <= 0.01f) {
      dds[i].disable();
      continue;
    }
    dds[i].setFrequency(carrierHz);
    dds[i].setPhase(phaseDeg[i]);
    dds[i].enable();
  }
#else
  const uint32_t inc =
      static_cast<uint32_t>(carrierHz * (double)TWO32 / (double)TICK_HZ);
  for (int i = 0; i < CHANNELS; i++) increment[i] = inc;
#endif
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
  for (int i = 0; i < CHANNELS; i++) {
    amplitude[i] = constrain((float)(ch[i]["amplitude"] | 0.0f), 0.0f, 1.0f);
    float phase = fmodf((float)(ch[i]["phase_deg"] | 0.0f), 360.0f);
    if (phase < 0) phase += 360.0f;
    phaseDeg[i] = phase;
#if !USE_DDS
    accum[i] = static_cast<uint32_t>(phaseDeg[i] / 360.0 * (double)TWO32);
#endif
  }

  // Reflector-gap verification hook: wire an encoder to an analog input and
  // compare its reading to doc["gap_m"] before enabling output.
  // if (!gapMatches(doc["gap_m"] | 0.0f)) { allOff("gap_mismatch"); return; }

  programChannels();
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

#if USE_DDS
  SPI.begin();
  SPI.setBitOrder(MSBFIRST);
  SPI.setDataMode(SPI_MODE2);  // AD9833 clocks data on the falling edge
  SPI.setClockDivider(SPI_CLOCK_DIV16);
  for (int i = 0; i < CHANNELS; i++) dds[i].begin();
#else
  for (int i = 0; i < CHANNELS; i++) {
    pinMode(PIN[i], OUTPUT);
    digitalWriteFast(PIN[i], LOW);
  }
  timer.begin(timerIsr, 1000000UL / TICK_HZ);
#endif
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
