#!/usr/bin/env python3
"""Standing-wave acoustic levitation calculator for air at 20 C, 1 atm.

Run:  python3 calc.py
"""
import math

C = 343.0          # speed of sound, m/s
RHO0 = 1.204       # density of air, kg/m^3
G = 9.81           # gravity, m/s^2
P_REF = 20e-6      # reference pressure, Pa
PHI = 2.0 / 3.0    # acoustic contrast factor, rigid/water-like object in air


def wavelength(f):
    return C / f


def half_wavelength(f):
    return C / (2.0 * f)


def gap(f, n=1):
    """Emitter-reflector separation for the nth resonance."""
    return n * half_wavelength(f)


def node_positions(f, n):
    """Pressure-node distances from the emitter for gap(f, n)."""
    return [(2 * m + 1) * C / (4.0 * f) for m in range(n)]


def p_peak_required(f, rho_p, phi=PHI):
    """Peak acoustic pressure needed to balance gravity on a small sphere."""
    k = 2.0 * math.pi * f / C
    return math.sqrt(32.0 * RHO0 * C**2 * rho_p * G / (3.0 * k * phi))


def spl_from_peak(p_peak):
    """SPL in dB from peak pressure amplitude (uses rms = peak / sqrt(2))."""
    return 20.0 * math.log10(p_peak / (math.sqrt(2.0) * P_REF))


def main():
    print("Musical pitches -> reflector gaps")
    print(f"{'f (Hz)':>8} {'lambda (m)':>12} {'lambda/2 (m)':>13} {'L n=1,2,3 (m)':>26}")
    for name, f in [("bass drum", 60), ("bass drum", 100), ("tom", 150),
                    ("snare", 180), ("trumpet Bb3", 233.08), ("trumpet A4", 440),
                    ("trumpet C6", 1046.5)]:
        gaps = ", ".join(f"{gap(f, n):.3f}" for n in (1, 2, 3))
        print(f"{f:8.1f} {wavelength(f):12.4f} {half_wavelength(f):13.4f} {gaps:>26}"
              f"   {name}")

    print("\nUltrasonic carriers -> gaps and size limits")
    print(f"{'f (kHz)':>8} {'lambda (mm)':>12} {'lambda/2 (mm)':>14} {'max dia (mm)':>13}")
    for f in (17000, 20000, 25000, 40000):
        print(f"{f/1000:8.1f} {wavelength(f)*1000:12.2f} "
              f"{half_wavelength(f)*1000:14.2f} {half_wavelength(f)*1000:13.2f}")

    print("\n40 kHz, n=10: L = %.2f mm" % (gap(40000, 10) * 1000))
    print("nodes (mm): " + ", ".join(f"{x*1000:.2f}" for x in node_positions(40000, 10)))

    print("\nRequired SPL (light foam rho=50, water-like rho=1000)")
    print(f"{'f (Hz)':>9} {'p_peak foam (Pa)':>18} {'SPL foam (dB)':>14} "
          f"{'p_peak water (Pa)':>18} {'SPL water (dB)':>15}")
    for f in (60, 100, 233.08, 440, 1046.5, 17000, 20000, 40000):
        pf = p_peak_required(f, 50.0)
        pw = p_peak_required(f, 1000.0)
        print(f"{f:9.1f} {pf:18.1f} {spl_from_peak(pf):14.1f} "
              f"{pw:18.1f} {spl_from_peak(pw):15.1f}")


if __name__ == "__main__":
    main()
