import 'dart:math';

const double _ln10 = 2.302585092994046;

double lg(double x) => log(x) / _ln10;

const double speedOfSound = 343.0;      // m/s, air at 20 C
const double airDensity = 1.204;        // kg/m^3
const double gravity = 9.81;            // m/s^2
const double referencePressure = 20e-6; // Pa
const double contrastFactor = 2.0 / 3.0;
const double maxSplDb = 194.0;          // theoretical undistorted limit in air

// 10^(194/20) = 5.011872336272725e9. Peak = sqrt(2) * RMS.
// This is ~141.8 kPa, the undistorted pressure ceiling in air.
const double maxPeakPressure =
    referencePressure * 1.41421356237 * 5.011872336272725e9;

class ObjectPreset {
  const ObjectPreset({
    required this.name,
    required this.diameter,
    required this.density,
    required this.note,
  });

  final String name;
  final double diameter; // metres
  final double density;  // kg/m^3
  final String note;
}

const List<ObjectPreset> kPresets = [
  ObjectPreset(
    name: 'Feather',
    diameter: 0.10,
    density: 30,
    note: 'Porous object; effective density and contrast are lower than keratin.',
  ),
  ObjectPreset(
    name: 'EPS bead',
    diameter: 0.004,
    density: 50,
    note: 'Classic acoustic-levitator target.',
  ),
  ObjectPreset(
    name: 'Water droplet',
    diameter: 0.002,
    density: 1000,
    note: 'Dense small target.',
  ),
  ObjectPreset(
    name: 'Rock sphere',
    diameter: 0.10,
    density: 2700,
    note: '10 cm granite; near the practical SPL ceiling.',
  ),
  ObjectPreset(
    name: 'Mountain',
    diameter: 1000,
    density: 2700,
    note: '1 km of rock; physically impossible with sound in air.',
  ),
];

class LevitationResult {
  LevitationResult({
    required this.frequency,
    required this.wavelength,
    required this.halfWavelength,
    required this.gap,
    required this.n,
    required this.nodeSpacing,
    required this.nodes,
    required this.diameter,
    required this.density,
    required this.requiredPeakPa,
    required this.requiredSplDb,
    required this.fitsNode,
    required this.withinSplLimit,
    required this.maxDiameterAtLimit,
    required this.suggestedFrequency,
    required this.verdict,
  });

  final double frequency;
  final double wavelength;
  final double halfWavelength;
  final double gap;
  final int n;
  final double nodeSpacing;
  final List<double> nodes;
  final double diameter;
  final double density;
  final double requiredPeakPa;
  final double requiredSplDb;
  final bool fitsNode;
  final bool withinSplLimit;
  final double maxDiameterAtLimit;
  final double suggestedFrequency;
  final String verdict;
}

double suggestedFrequency(double diameter) {
  final maxF = speedOfSound / (2.0 * diameter);
  return max(0.01, min(40000.0, maxF * 0.8));
}

double maxDiameterAtLimit(double density) {
  final p2 = maxPeakPressure * maxPeakPressure;
  return (3.0 * pi * contrastFactor * p2) /
      (32.0 * airDensity * speedOfSound * speedOfSound * density * gravity);
}

LevitationResult calculate({
  required double frequency,
  required int n,
  required double diameter,
  required double density,
}) {
  final lambda = speedOfSound / frequency;
  final half = lambda / 2.0;
  final gap = n * half;
  final k = 2.0 * pi * frequency / speedOfSound;

  final nodes = List<double>.generate(
    n,
    (m) => (2 * m + 1) * lambda / 4.0,
    growable: false,
  );

  final peak = sqrt(
    32.0 *
        airDensity *
        speedOfSound *
        speedOfSound *
        density *
        gravity /
        (3.0 * k * contrastFactor),
  );
  final spl = 20.0 * lg(peak / (sqrt(2.0) * referencePressure));

  final fits = diameter <= half;
  final withinLimit = spl <= maxSplDb;

  String verdict;
  if (!fits) {
    verdict = 'TOO LARGE: object exceeds the λ/2 node spacing.';
  } else if (!withinLimit) {
    verdict = 'IMPOSSIBLE: required SPL exceeds the 194 dB air limit.';
  } else if (spl > 160) {
    verdict = 'EXTREME: enclosed array + hearing protection required.';
  } else if (spl > 150) {
    verdict = 'FEASIBLE: high-power ultrasonic transducer needed.';
  } else {
    verdict = 'FEASIBLE: standard levitator power range.';
  }

  return LevitationResult(
    frequency: frequency,
    wavelength: lambda,
    halfWavelength: half,
    gap: gap,
    n: n,
    nodeSpacing: half,
    nodes: nodes,
    diameter: diameter,
    density: density,
    requiredPeakPa: peak,
    requiredSplDb: spl,
    fitsNode: fits,
    withinSplLimit: withinLimit,
    maxDiameterAtLimit: maxDiameterAtLimit(density),
    suggestedFrequency: suggestedFrequency(diameter),
    verdict: verdict,
  );
}
