#!/usr/bin/env python3
"""Independent cross-check of the numbers used by physics.dart.

No third-party dependencies. Run:

    python3 validation/cross_check.py

The expected values here are the ones asserted in test/physics_test.dart.
If the Dart tests and this script agree, the two implementations agree.
"""
from math import sqrt, pi, log10

C = 343.0          # m/s
RHO0 = 1.204       # kg/m^3
G = 9.81           # m/s^2
P_REF = 20e-6      # Pa
PHI = 2.0 / 3.0
P_MAX = P_REF * sqrt(2.0) * 10 ** (194.0 / 20.0)  # ~141.8 kPa


def wavelength(frequency):
    return C / frequency


def required_peak(frequency, density):
    k = 2 * pi * frequency / C
    return sqrt(32 * RHO0 * C * C * density * G / (3 * k * PHI))


def spl_db(peak_pa):
    return 20 * log10(peak_pa / (sqrt(2.0) * P_REF))


def max_diameter(density):
    return (3 * pi * PHI * P_MAX * P_MAX) / (
        32 * RHO0 * C * C * density * G
    )


PRESETS = [
    ("Feather", 0.10, 30, 1370),
    ("EPS bead", 0.004, 50, 34300),
    ("Water droplet", 0.002, 1000, 40000),
    ("Rock sphere", 0.10, 2700, 1370),
    ("Mountain", 1000.0, 2700, 0.137),
]


def main():
    print(f"{'object':<14} {'d (m)':>9} {'rho':>6} {'f (Hz)':>10} "
          f"{'lambda':>10} {'SPL dB':>8} {'d_max':>9} verdict")
    print("-" * 78)
    for name, diameter, density, frequency in PRESETS:
        lam = wavelength(frequency)
        spl = spl_db(required_peak(frequency, density))
        ceiling = max_diameter(density)
        verdict = "OK" if spl <= 194.0 and diameter < lam / 2 else "IMPOSSIBLE"
        print(f"{name:<14} {diameter:>9.4g} {density:>6.0f} {frequency:>10.4g} "
              f"{lam:>10.4g} {spl:>8.1f} {ceiling:>9.3f} {verdict}")

    print()
    print("spot checks")
    print(f"  lambda @ 40 kHz       = {wavelength(40000):.6f} m "
          "(expected 0.008575)")
    print(f"  lambda/2 @ 40 kHz     = {wavelength(40000) / 2:.6f} m "
          "(expected 0.0042875)")
    print(f"  SPL, EPS @ 40 kHz     = "
          f"{spl_db(required_peak(40000, 50)):.1f} dB")
    print(f"  SPL, water @ 40 kHz   = "
          f"{spl_db(required_peak(40000, 1000)):.1f} dB")
    print(f"  SPL, water @ 60 Hz    = "
          f"{spl_db(required_peak(60, 1000)):.1f} dB")
    print(f"  d_max, rock           = {max_diameter(2700):.3f} m")
    print(f"  d_max, foam-like      = {max_diameter(30):.1f} m")


if __name__ == "__main__":
    main()
