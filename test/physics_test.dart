import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sonic_levitation/array_field.dart';
import 'package:sonic_levitation/physics.dart';

void main() {
  group('standing-wave physics', () {
    test('40 kHz wavelength, half-wavelength and gap', () {
      final r = calculate(
        frequency: 40000,
        n: 10,
        diameter: 0.004,
        density: 50,
      );

      expect(r.wavelength, closeTo(0.008575, 1e-6));
      expect(r.halfWavelength, closeTo(0.0042875, 1e-6));
      expect(r.gap, closeTo(0.042875, 1e-6));
      expect(r.fitsNode, isTrue);
    });

    test('nodes sit at odd quarter wavelengths', () {
      final r = calculate(
        frequency: 40000,
        n: 4,
        diameter: 0.001,
        density: 50,
      );

      expect(r.nodes.length, 4);
      expect(r.nodes[0], closeTo(r.wavelength / 4, 1e-9));
      expect(r.nodes[1], closeTo(3 * r.wavelength / 4, 1e-9));
      expect(r.nodes[2], closeTo(5 * r.wavelength / 4, 1e-9));
    });

    test('higher frequency needs less pressure for the same object', () {
      final low = calculate(
        frequency: 20000,
        n: 5,
        diameter: 0.002,
        density: 1000,
      );
      final high = calculate(
        frequency: 40000,
        n: 10,
        diameter: 0.002,
        density: 1000,
      );

      expect(high.requiredPeakPa, lessThan(low.requiredPeakPa));
      expect(high.requiredSplDb, lessThan(low.requiredSplDb));
    });

    test('mountain is flagged impossible and rock is near the limit', () {
      final mountain = calculate(
        frequency: 0.137,
        n: 1,
        diameter: 1000,
        density: 2700,
      );
      final rock = calculate(
        frequency: 1370,
        n: 1,
        diameter: 0.1,
        density: 2700,
      );

      expect(mountain.withinSplLimit, isFalse);
      expect(mountain.verdict, contains('IMPOSSIBLE'));
      expect(rock.withinSplLimit, isTrue);
      expect(rock.requiredSplDb, greaterThan(180));
    });

    test('194 dB ceiling gives ~1 m for rock and ~95 m for foam', () {
      expect(maxDiameterAtLimit(2700), closeTo(1.05, 0.02));
      expect(maxDiameterAtLimit(30), closeTo(94.7, 1.0));
    });

    test('suggested frequency shrinks as object grows', () {
      final small = suggestedFrequency(0.002);
      final large = suggestedFrequency(0.2);
      expect(small, greaterThan(large));
    });
  });

  group('array field solver', () {
    final amplitudes = List<double>.filled(19, 1.0);
    final phases = List<double>.filled(19, 0.0);
    final emitters = buildArcEmitters(
      radius: 0.05,
      amplitudes: amplitudes,
      phases: phases,
    );

    test('arc has 13 drums then 6 trumpets across 90 degrees', () {
      expect(emitters.length, 19);
      expect(emitters[0].id, 'D1');
      expect(emitters[12].id, 'D13');
      expect(emitters[13].id, 'T1');
      expect(emitters[18].id, 'T6');
      expect(emitters.first.isTrumpet, isFalse);
      expect(emitters.last.isTrumpet, isTrue);
    });

    test('focus phases cancel geometric distance at the target', () {
      final solved = solveFocusPhases(
        emitters: emitters,
        wavelength: 0.008575,
      );
      final k = 2 * pi / 0.008575;

      for (var i = 0; i < emitters.length; i++) {
        final e = emitters[i];
        final d = sqrt(e.x * e.x + e.y * e.y);
        final residual = ((k * d + solved[i] * pi / 180.0) %
            (2 * pi));
        final wrapped = min(residual, 2 * pi - residual);
        expect(wrapped, lessThan(1e-6));
      }
    });

    test('field is finite, normalised and focused at the object', () {
      final field = computeArrayField(
        emitters: emitters,
        wavelength: 0.008575,
        arcRadius: 0.05,
        grid: 32,
      );

      expect(field.values.length, 32 * 32);
      for (final v in field.values) {
        expect(v, greaterThanOrEqualTo(0.0));
        expect(v, lessThanOrEqualTo(1.0));
      }
      expect(field.focusDb.isFinite, isTrue);
      expect(field.peakDb, lessThanOrEqualTo(0.0));
    });
  });
}
