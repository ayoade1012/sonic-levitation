import 'dart:math';

/// One emitter in the 19-channel horizontal-plane array.
class ArrayEmitter {
  const ArrayEmitter({
    required this.id,
    required this.x,
    required this.y,
    required this.isTrumpet,
    required this.amplitude,
    required this.phaseDeg,
  });

  final String id;
  final double x; // metres, object at origin
  final double y; // metres
  final bool isTrumpet;
  final double amplitude; // 0..1
  final double phaseDeg; // 0..360
}

/// 13 drums (-45..+15 deg) then 6 trumpets (+20..+45 deg), 5 deg steps.
List<ArrayEmitter> buildArcEmitters({
  required double radius,
  required List<double> amplitudes,
  required List<double> phases,
}) {
  const count = 19;
  return List<ArrayEmitter>.generate(count, (i) {
    final angle = (-45 + i * 5) * pi / 180.0;
    return ArrayEmitter(
      id: i < 13 ? 'D${i + 1}' : 'T${i - 12}',
      x: radius * cos(angle),
      y: radius * sin(angle),
      isTrumpet: i >= 13,
      amplitude: i < amplitudes.length ? amplitudes[i] : 1.0,
      phaseDeg: i < phases.length ? phases[i] : 0.0,
    );
  }, growable: false);
}

/// Time-reversal focusing: choose each phase so its direct wave arrives in
/// phase at the target. This is the phase-lock target for the real array.
List<double> solveFocusPhases({
  required List<ArrayEmitter> emitters,
  required double wavelength,
  double targetX = 0.0,
  double targetY = 0.0,
}) {
  final k = 2.0 * pi / wavelength;
  return emitters.map((e) {
    final d = sqrt(
      pow(e.x - targetX, 2).toDouble() + pow(e.y - targetY, 2).toDouble(),
    );
    final deg = ((-k * d) * 180.0 / pi) % 360.0;
    return (deg + 360.0) % 360.0;
  }).toList();
}

/// Complex pressure map from 19 direct sources plus their rigid-reflector
/// image sources. Intensity values are normalised to 0..1 after solving.
class ArrayFieldResult {
  ArrayFieldResult({
    required this.values,
    required this.width,
    required this.height,
    required this.bounds,
    required this.arcRadius,
    required this.reflectorX,
    required this.focusDb,
    required this.peakDb,
  });

  final List<double> values; // row-major, normalised 0..1
  final int width;
  final int height;
  final double bounds; // half-extent in metres
  final double arcRadius;
  final double reflectorX;
  final double focusDb; // target intensity vs mean field, dB
  final double peakDb; // target intensity vs loudest point, dB
}

ArrayFieldResult computeArrayField({
  required List<ArrayEmitter> emitters,
  required double wavelength,
  required double arcRadius,
  int grid = 64,
}) {
  final bounds = arcRadius * 1.15;
  final reflectorX = -arcRadius * 0.55;
  final k = 2.0 * pi / wavelength;
  final minDistance = max(wavelength * 0.05, 1e-6);

  // Mirror every emitter across the rigid reflector plane. A rigid wall gives
  // a pressure antinode at the surface, so the image carries the same phase.
  final images = emitters
      .map((e) => ArrayEmitter(
            id: '${e.id}\'',
            x: 2.0 * reflectorX - e.x,
            y: e.y,
            isTrumpet: e.isTrumpet,
            amplitude: e.amplitude,
            phaseDeg: e.phaseDeg,
          ))
      .toList();

  final sources = <ArrayEmitter>[...emitters, ...images];

  final raw = List<double>.filled(grid * grid, 0.0);
  var targetRaw = 0.0;
  var sum = 0.0;
  var maxRaw = 0.0;
  final targetCell = grid ~/ 2;

  for (var gy = 0; gy < grid; gy++) {
    final y = -bounds + 2.0 * bounds * gy / (grid - 1);
    for (var gx = 0; gx < grid; gx++) {
      final x = -bounds + 2.0 * bounds * gx / (grid - 1);
      var real = 0.0;
      var imag = 0.0;

      for (final source in sources) {
        if (source.amplitude <= 0) continue;
        final dx = x - source.x;
        final dy = y - source.y;
        final d = max(sqrt(dx * dx + dy * dy), minDistance);
        final weight = source.amplitude / sqrt(d);
        final phase = k * d + source.phaseDeg * pi / 180.0;
        real += weight * cos(phase);
        imag += weight * sin(phase);
      }

      final intensity = real * real + imag * imag;
      final index = gy * grid + gx;
      raw[index] = intensity;
      if (intensity > maxRaw) maxRaw = intensity;
      sum += intensity;
      if (gx == targetCell && gy == targetCell) targetRaw = intensity;
    }
  }

  final mean = sum / (grid * grid);
  final scale = maxRaw > 0 ? 1.0 / maxRaw : 0.0;
  final values = raw.map((v) => (v * scale).clamp(0.0, 1.0).toDouble()).toList();

  double toDb(double ratio) {
    if (ratio <= 0 || mean <= 0) return -120.0;
    return 10.0 * log(ratio) / log(10.0);
  }

  return ArrayFieldResult(
    values: values,
    width: grid,
    height: grid,
    bounds: bounds,
    arcRadius: arcRadius,
    reflectorX: reflectorX,
    focusDb: toDb(targetRaw / mean),
    peakDb: toDb(targetRaw / maxRaw),
  );
}
