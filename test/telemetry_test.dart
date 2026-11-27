import 'package:flutter_test/flutter_test.dart';
import 'package:sonic_levitation/telemetry.dart';

void main() {
  test('parses enabled frame with gap error', () {
    final t = parseTelemetry(
      '{"enabled":1,"carrier":40000.0,"channels":19,"interlock":1,'
      '"gap_err_mm":0.042,"test":-1}',
    );

    expect(t.valid, isTrue);
    expect(t.ok, isTrue);
    expect(t.carrierHz, 40000.0);
    expect(t.channels, 19);
    expect(t.gapErrMm, closeTo(0.042, 1e-9));
    expect(t.testChannel, -1);
  });

  test('parses rejection reason and numeric booleans', () {
    final t = parseTelemetry('{"enabled":0,"reason":"gap_mismatch","interlock":1}');

    expect(t.valid, isTrue);
    expect(t.ok, isFalse);
    expect(t.reason, 'gap_mismatch');
    expect(describeReason(t.reason), contains('encoder'));
  });

  test('uses the last JSON object when a command echo is included', () {
    final t = parseTelemetry(
      'CAL:[0,0]\n{"calibration":"saved"}\n'
      '{"enabled":1,"carrier":40000,"interlock":1}',
    );

    expect(t.valid, isTrue);
    expect(t.enabled, isTrue);
    expect(t.calibration, isNull);
  });

  test('handles CAL reply and empty input', () {
    final cal = parseTelemetry('{"calibration":"saved"}');
    expect(cal.valid, isTrue);
    expect(cal.calibration, 'saved');

    final empty = parseTelemetry('   ');
    expect(empty.valid, isFalse);
    expect(empty.reason, 'empty');
  });
}
