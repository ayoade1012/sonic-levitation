import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'array_field.dart';
import 'field_painter.dart';
import 'physics.dart';
import 'telemetry.dart';

void main() => runApp(const SonicLevitationApp());

class SonicLevitationApp extends StatelessWidget {
  const SonicLevitationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sonic Levitation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4361EE),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SimulatorHome(),
    );
  }
}

class SimulatorHome extends StatefulWidget {
  const SimulatorHome({super.key});

  @override
  State<SimulatorHome> createState() => _SimulatorHomeState();
}

class _SimulatorHomeState extends State<SimulatorHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  int _preset = 1;
  double _logDiameter = lg(0.004);
  double _logDensity = lg(50);
  double _logFrequency = lg(40000);
  int _n = 10;
  int _nodeIndex = 4;
  List<double> _amplitudes = List.filled(19, 0.8);
  List<double> _phases = List.generate(19, (i) => (i * 20.0) % 360.0);
  String _telemetryText = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyPreset(int index) {
    setState(() {
      _preset = index;
      final p = kPresets[index];
      _logDiameter = lg(p.diameter).clamp(-3.0, 3.0).toDouble();
      _logDensity = lg(p.density).clamp(1.0, 3.5).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final diameter = pow(10, _logDiameter).toDouble();
    final density = pow(10, _logDensity).toDouble();
    final frequency = pow(10, _logFrequency).toDouble();
    final result = calculate(
      frequency: frequency,
      n: _n,
      diameter: diameter,
      density: density,
    );
    final nodeIndex = min(_nodeIndex, result.nodes.length - 1);
    final arcRadius = max(result.gap, result.wavelength * 8.0);
    final emitters = buildArcEmitters(
      radius: arcRadius,
      amplitudes: _amplitudes,
      phases: _phases,
    );
    final arrayField = computeArrayField(
      emitters: emitters,
      wavelength: result.wavelength,
      arcRadius: arcRadius,
    );
    final config = _buildConfig(
      result,
      nodeIndex,
      diameter,
      density,
      arcRadius,
      arrayField,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sonic Levitation'),
        actions: [
          IconButton(
            tooltip: 'Copy hardware config',
            icon: const Icon(Icons.copy),
            onPressed: () => _copy(config),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _safetyBanner(result),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 900;
                  final cardWidth = wide ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _controlsCard(result, diameter, density, frequency),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _visualCard(result, nodeIndex, arrayField, emitters),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              _resultsCard(result, arrayField),
              const SizedBox(height: 16),
              _channelsCard(result),
              const SizedBox(height: 16),
              _telemetryCard(),
              const SizedBox(height: 16),
              _exportCard(config),
            ],
          ),
        ),
      ),
    );
  }

  Widget _safetyBanner(LevitationResult r) {
    final danger = r.requiredSplDb > 140 || !r.withinSplLimit || !r.fitsNode;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: danger ? const Color(0xFF7F1D1D) : const Color(0xFF14532D),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(danger ? Icons.warning_amber : Icons.check_circle, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${r.verdict}  Required SPL: ${r.requiredSplDb.toStringAsFixed(1)} dB',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlsCard(
    LevitationResult r,
    double diameter,
    double density,
    double frequency,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Object & field', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _preset,
              decoration: const InputDecoration(
                labelText: 'Object preset',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var i = 0; i < kPresets.length; i++)
                  DropdownMenuItem(value: i, child: Text(kPresets[i].name)),
              ],
              onChanged: (v) => v == null ? null : _applyPreset(v),
            ),
            const SizedBox(height: 6),
            Text(kPresets[_preset].note,
                style: const TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 14),
            _slider(
              label: 'Diameter',
              value: _logDiameter,
              min: -3,
              max: 3,
              display: _fmtLength(diameter),
              onChanged: (v) => setState(() => _logDiameter = v),
            ),
            _slider(
              label: 'Effective density',
              value: _logDensity,
              min: 1,
              max: 3.5,
              display: '${density.toStringAsFixed(0)} kg/m³',
              onChanged: (v) => setState(() => _logDensity = v),
            ),
            _slider(
              label: 'Carrier frequency',
              value: _logFrequency,
              min: -1,
              max: 5,
              display: _fmtFreq(frequency),
              onChanged: (v) => setState(() => _logFrequency = v),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(
                  () => _logFrequency = lg(
                    r.suggestedFrequency.clamp(0.1, 100000.0),
                  ),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Use suggested frequency'),
              ),
            ),
            _slider(
              label: 'Resonance n (gap = n·λ/2)',
              value: _n.toDouble(),
              min: 1,
              max: 40,
              divisions: 39,
              display: 'n = $_n',
              onChanged: (v) => setState(() {
                _n = v.round();
                _nodeIndex = min(_nodeIndex, _n - 1);
              }),
            ),
            _slider(
              label: 'Trapped node',
              value: nodeIndexSafe(r).toDouble(),
              min: 0,
              max: max(1, r.nodes.length - 1).toDouble(),
              divisions: max(1, r.nodes.length - 1),
              display: 'node ${nodeIndexSafe(r) + 1} of ${r.nodes.length}',
              onChanged: (v) => setState(() => _nodeIndex = v.round()),
            ),
          ],
        ),
      ),
    );
  }

  int nodeIndexSafe(LevitationResult r) => min(_nodeIndex, r.nodes.length - 1);

  Widget _visualCard(
    LevitationResult r,
    int nodeIndex,
    ArrayFieldResult field,
    List<ArrayEmitter> emitters,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Standing wave (side view)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                AspectRatio(
                  aspectRatio: 2.2,
                  child: CustomPaint(
                    painter: FieldPainter(
                      result: r,
                      phase: _controller.value * 2 * pi,
                      nodeIndex: nodeIndex,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('19-channel arc (top view)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                AspectRatio(
                  aspectRatio: 2.2,
                  child: CustomPaint(
                    painter: ArcPainter(
                      amplitudes: _amplitudes,
                      phases: _phases,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Solved pressure field (top view)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  '19 direct sources + rigid-reflector images · focus ${field.focusDb.toStringAsFixed(1)} dB',
                  style: const TextStyle(fontSize: 12, color: Colors.white60),
                ),
                const SizedBox(height: 8),
                AspectRatio(
                  aspectRatio: 1.6,
                  child: CustomPaint(
                    painter: ArrayFieldPainter(field: field, emitters: emitters),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _resultsCard(LevitationResult r, ArrayFieldResult field) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Computed design',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _metric('Wavelength λ', _fmtLength(r.wavelength)),
                _metric('λ/2 spacing', _fmtLength(r.halfWavelength)),
                _metric('Gap L', _fmtLength(r.gap)),
                _metric('Node spacing', _fmtLength(r.nodeSpacing)),
                _metric('Peak pressure', '${_fmtPa(r.requiredPeakPa)} Pa'),
                _metric('Required SPL', '${r.requiredSplDb.toStringAsFixed(1)} dB'),
                _metric('Max object at 194 dB', _fmtLength(r.maxDiameterAtLimit)),
                _metric('Fits node', r.fitsNode ? 'yes' : 'no'),
                _metric('Within air limit', r.withinSplLimit ? 'yes' : 'no'),
                _metric('Focus vs mean field', '${field.focusDb.toStringAsFixed(1)} dB'),
                _metric('Focus vs peak', '${field.peakDb.toStringAsFixed(1)} dB'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _channelsCard(LevitationResult r) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const SizedBox(
                  width: 250,
                  child: Text(
                    'Instrument → ultrasonic channels',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _amplitudes = List.filled(19, 1.0);
                  }),
                  child: const Text('All on'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _amplitudes = List.filled(19, 0.0);
                  }),
                  child: const Text('All off'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    final rand = Random();
                    _phases = List.generate(19, (_) => rand.nextDouble() * 360);
                  }),
                  child: const Text('Random phases'),
                ),
                TextButton.icon(
                  onPressed: () => setState(() {
                    final radius = max(r.gap, r.wavelength * 8.0);
                    final preview = buildArcEmitters(
                      radius: radius,
                      amplitudes: _amplitudes,
                      phases: _phases,
                    );
                    _phases = solveFocusPhases(
                      emitters: preview,
                      wavelength: r.wavelength,
                    );
                  }),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Auto-focus phases'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth > 900 ? 220.0 : constraints.maxWidth;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < 19; i++)
                      SizedBox(
                        width: width,
                        child: _channelTile(i),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _channelTile(int i) {
    final isTrumpet = i >= 13;
    final name = isTrumpet ? 'T${i - 12}' : 'D${i + 1}';
    final color = isTrumpet ? const Color(0xFFF9C74F) : const Color(0xFF4CC9F0);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Slider(
            value: _amplitudes[i],
            onChanged: (v) => setState(() => _amplitudes[i] = v),
          ),
          Slider(
            value: _phases[i],
            min: 0,
            max: 360,
            onChanged: (v) => setState(() => _phases[i] = v),
          ),
        ],
      ),
    );
  }

  Widget _telemetryCard() {
    final t = parseTelemetry(_telemetryText);

    late final Color statusColor;
    late final IconData statusIcon;
    late final String statusText;

    if (!t.valid || (t.reason != null && !t.isAcknowledgement)) {
      statusColor = const Color(0xFF7F1D1D);
      statusIcon = Icons.warning_amber;
      statusText = describeReason(t.reason);
    } else if (t.ok || t.isAcknowledgement) {
      statusColor = const Color(0xFF14532D);
      statusIcon = Icons.check_circle;
      statusText = t.isAcknowledgement
          ? 'Command accepted: ${t.calibration}'
          : (t.testChannel != null && t.testChannel! >= 0
              ? 'Test channel ${t.testChannel! + 1} active'
              : 'Array enabled · interlock closed');
    } else {
      statusColor = const Color(0xFF854D0E);
      statusIcon = Icons.pause_circle;
      statusText = 'Array disabled (no rejection reason reported)';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Firmware telemetry',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text(
              'Paste a line from the Teensy serial monitor to check the live rig state.',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 10),
            TextField(
              maxLines: 3,
              minLines: 1,
              onChanged: (v) => setState(() => _telemetryText = v),
              decoration: const InputDecoration(
                labelText: 'Serial output',
                hintText: '{"enabled":1,"carrier":40000,"interlock":1}',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      statusText,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            if (t.valid && !t.isAcknowledgement) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (t.carrierHz != null)
                    _metric('Carrier', _fmtFreq(t.carrierHz!)),
                  if (t.channels != null)
                    _metric('Channels', '${t.channels}'),
                  if (t.interlock != null)
                    _metric('Interlock', t.interlock! ? 'closed' : 'OPEN'),
                  if (t.gapErrMm != null)
                    _metric('Gap error', '${t.gapErrMm!.toStringAsFixed(3)} mm'),
                  if (t.testChannel != null)
                    _metric(
                      'Test channel',
                      t.testChannel! >= 0 ? '${t.testChannel! + 1}' : 'off',
                    ),
                  if (t.calibration != null)
                    _metric('Calibration', t.calibration!),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _exportCard(String config) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const SizedBox(
                  width: 180,
                  child: Text('Hardware export',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _copy(config),
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy JSON'),
                ),
                TextButton.icon(
                  onPressed: () =>
                      _copy('CAL:[${List.filled(19, '0.0').join(',')}]'),
                  icon: const Icon(Icons.tune),
                  label: const Text('Copy CAL template'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xFF0B1020),
              child: SelectableText(
                config,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Colors.white70,
                ),
                maxLines: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildConfig(
    LevitationResult r,
    int nodeIndex,
    double diameter,
    double density,
    double arcRadius,
    ArrayFieldResult field,
  ) {
    final channels = <Map<String, dynamic>>[];
    for (var i = 0; i < 19; i++) {
      final angle = (-45 + i * 5) * pi / 180.0;
      channels.add({
        'id': i < 13 ? 'D${i + 1}' : 'T${i - 12}',
        'type': i < 13 ? 'drum' : 'trumpet',
        'angle_deg': -45 + i * 5,
        'x_m': double.parse((arcRadius * cos(angle)).toStringAsFixed(6)),
        'y_m': double.parse((arcRadius * sin(angle)).toStringAsFixed(6)),
        'amplitude': double.parse(_amplitudes[i].toStringAsFixed(3)),
        'phase_deg': double.parse(_phases[i].toStringAsFixed(1)),
      });
    }
    final map = <String, dynamic>{
      'schema': 'sonic-levitation/v2',
      'carrier_hz': double.parse(r.frequency.toStringAsFixed(2)),
      'wavelength_m': double.parse(r.wavelength.toStringAsFixed(6)),
      'gap_m': double.parse(r.gap.toStringAsFixed(6)),
      'resonance_n': r.n,
      'node_m': double.parse(r.nodes[nodeIndex].toStringAsFixed(6)),
      'arc_radius_m': double.parse(arcRadius.toStringAsFixed(6)),
      'reflector_x_m': double.parse(field.reflectorX.toStringAsFixed(6)),
      'focus_db_vs_mean': double.parse(field.focusDb.toStringAsFixed(1)),
      'focus_db_vs_peak': double.parse(field.peakDb.toStringAsFixed(1)),
      'object': {
        'diameter_m': double.parse(diameter.toStringAsFixed(6)),
        'density_kg_m3': double.parse(density.toStringAsFixed(1)),
      },
      'required_spl_db': double.parse(r.requiredSplDb.toStringAsFixed(1)),
      'fits_node': r.fitsNode,
      'within_air_limit': r.withinSplLimit,
      'channels': channels,
    };
    final encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(map);
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hardware config copied to clipboard')),
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required String display,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 13)),
            const Spacer(),
            Text(display, style: const TextStyle(fontSize: 13, color: Colors.white70)),
          ],
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _metric(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2440),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4361EE).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _fmtLength(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(2)} km';
    if (v >= 1) return '${v.toStringAsFixed(2)} m';
    if (v >= 0.01) return '${(v * 100).toStringAsFixed(1)} cm';
    if (v >= 0.001) return '${(v * 1000).toStringAsFixed(2)} mm';
    return '${(v * 1e6).toStringAsFixed(1)} µm';
  }

  String _fmtFreq(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(2)} kHz';
    return '${v.toStringAsFixed(1)} Hz';
  }

  String _fmtPa(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)} k';
    return v.toStringAsFixed(0);
  }
}
