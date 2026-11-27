import 'dart:convert';

/// Parsed status line from the Teensy firmware's USB-serial telemetry.
class FirmwareTelemetry {
  const FirmwareTelemetry({
    required this.valid,
    this.raw,
    this.enabled,
    this.carrierHz,
    this.channels,
    this.interlock,
    this.gapErrMm,
    this.testChannel,
    this.reason,
    this.calibration,
  });

  final bool valid;
  final String? raw;
  final bool? enabled;
  final double? carrierHz;
  final int? channels;
  final bool? interlock;
  final double? gapErrMm;
  final int? testChannel;
  final String? reason;
  final String? calibration;

  /// True only when the firmware reports output enabled and interlock closed.
  bool get ok => valid && enabled == true && interlock != false;

  /// An acknowledgement (e.g. CAL saved) is a valid, non-alarm status.
  bool get isAcknowledgement =>
      valid && reason == null && enabled == null && calibration != null;
}

bool? _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return null;
}

/// Accepts pasted serial output: one or more lines, pretty-printed JSON, or a
/// `CAL?` reply. The last valid JSON object wins.
FirmwareTelemetry parseTelemetry(String input) {
  final lines = input
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  if (lines.isEmpty) {
    return const FirmwareTelemetry(valid: false, reason: 'empty');
  }

  for (var i = lines.length - 1; i >= 0; i--) {
    try {
      final decoded = jsonDecode(lines[i]);
      if (decoded is! Map<String, dynamic>) continue;

      return FirmwareTelemetry(
        valid: true,
        raw: lines[i],
        enabled: _asBool(decoded['enabled']),
        carrierHz: (decoded['carrier'] as num?)?.toDouble(),
        channels: (decoded['channels'] as num?)?.toInt(),
        interlock: _asBool(decoded['interlock']),
        gapErrMm: (decoded['gap_err_mm'] as num?)?.toDouble(),
        testChannel: (decoded['test'] as num?)?.toInt(),
        reason: decoded['reason'] as String?,
        calibration: decoded['calibration'] as String?,
      );
    } on FormatException {
      // Try the previous line — serial monitors often include a command echo.
    }
  }

  return const FirmwareTelemetry(valid: false, reason: 'no_json');
}

String describeReason(String? reason) {
  switch (reason) {
    case 'safety_gate':
      return 'Frame rejected: fits_node or within_air_limit was false.';
    case 'gap_mismatch':
      return 'Reflector encoder disagrees with the exported gap_m.';
    case 'watchdog':
      return 'Serial frames stopped for more than 100 ms. Output dropped.';
    case 'interlock':
      return 'Enclosure opened. Output dropped.';
    case 'frequency_range':
      return 'Carrier outside the 1–100 kHz safety window.';
    case 'channel_count':
      return 'Frame did not contain exactly 19 channels.';
    case 'bad_json':
      return 'Firmware could not parse the JSON frame.';
    case 'bad_schema':
      return 'Unrecognised schema and no channels array.';
    case 'bad_calibration':
      return 'CAL command must contain exactly 19 phase offsets.';
    case 'bad_args':
      return 'ENC command needs scale:offset:tolerance.';
    case 'empty':
      return 'Paste a telemetry line from the serial monitor.';
    case 'no_json':
      return 'No JSON object found in the pasted text.';
    default:
      return reason ?? 'Waiting for telemetry.';
  }
}
