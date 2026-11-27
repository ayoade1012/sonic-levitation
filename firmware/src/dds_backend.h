#pragma once

#include <Arduino.h>
#include <SPI.h>

// AD9833 reference clock used by common 25 MHz modules.
constexpr uint32_t DDS_REF_CLK = 25000000UL;

// AD9833 serial control words.
constexpr uint16_t AD9833_FREQ0 = 0x4000;   // bits 15:14 = 01
constexpr uint16_t AD9833_PHASE0 = 0xC000;  // bits 15:14 = 11
constexpr uint16_t AD9833_B28 = 0x2000;     // allow 28-bit frequency write
constexpr uint16_t AD9833_RESET = 0x0100;   // internal reset
constexpr uint16_t AD9833_SLEEP1 = 0x0020;  // sleep the internal clock

/// One AD9833 on its own chip-select pin. 19 of these give independently
/// phase-locked 40 kHz channels with ~0.088 degree phase resolution
/// (12-bit phase register: 360 / 4096).
class AD9833Channel {
 public:
  explicit AD9833Channel(uint8_t csPin) : cs_(csPin) {}

  void begin() {
    pinMode(cs_, OUTPUT);
    digitalWrite(cs_, HIGH);
    disable();
  }

  void setFrequency(float hz) {
    // Frequency word = f / f_ref * 2^28.
    const uint32_t word = static_cast<uint32_t>(
        static_cast<double>(hz) * 268435456.0 /
        static_cast<double>(DDS_REF_CLK));
    write(AD9833_B28);
    write(static_cast<uint16_t>(AD9833_FREQ0 | (word & 0x3FFF)));
    write(static_cast<uint16_t>(AD9833_FREQ0 | ((word >> 14) & 0x3FFF)));
  }

  void setPhase(float degrees) {
    float wrapped = fmodf(degrees, 360.0f);
    if (wrapped < 0) wrapped += 360.0f;
    const uint16_t phase = static_cast<uint16_t>(wrapped / 360.0f * 4096.0f) & 0x0FFF;
    write(static_cast<uint16_t>(AD9833_PHASE0 | (phase << 2)));
  }

  void enable() {
    // Clear RESET and SLEEP1, keep B28 set so frequency writes stay 28-bit.
    write(AD9833_B28);
  }

  void disable() {
    write(static_cast<uint16_t>(AD9833_B28 | AD9833_RESET | AD9833_SLEEP1));
  }

 private:
  void write(uint16_t word) {
    digitalWrite(cs_, LOW);
    SPI.transfer16(word);
    digitalWrite(cs_, HIGH);
  }

  uint8_t cs_;
};
