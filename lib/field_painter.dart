import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'array_field.dart';
import 'physics.dart';

class FieldPainter extends CustomPainter {
  FieldPainter({
    required this.result,
    required this.phase,
    required this.nodeIndex,
  });

  final LevitationResult result;
  final double phase;
  final int nodeIndex;

  static const _bg = Color(0xFF0B1020);
  static const _axis = Color(0xFF6C757D);
  static const _wave = Color(0xFF4CC9F0);
  static const _node = Color(0xFFF9C74F);
  static const _object = Color(0xFFFF6B6B);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _bg);

    final left = 44.0;
    final right = size.width - 44.0;
    final midY = size.height / 2.0;
    final span = right - left;
    final amp = size.height * 0.30;

    final axisPaint = Paint()
      ..color = _axis
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(left, midY), Offset(right, midY), axisPaint);

    // Envelope + instantaneous pressure.
    final upper = Path();
    final lower = Path();
    final wave = Path();
    for (var i = 0; i <= 240; i++) {
      final t = i / 240.0;
      final x = left + span * t;
      final kx = 2 * pi * (result.gap * t) / result.wavelength;
      final env = sin(kx).abs() * amp;
      final y = midY - sin(kx) * cos(phase) * amp;
      if (i == 0) {
        upper.moveTo(x, midY - env);
        lower.moveTo(x, midY + env);
        wave.moveTo(x, y);
      } else {
        upper.lineTo(x, midY - env);
        lower.lineTo(x, midY + env);
        wave.lineTo(x, y);
      }
    }
    canvas.drawPath(
      upper,
      Paint()..color = _wave.withValues(alpha: 0.25)..strokeWidth = 1,
    );
    canvas.drawPath(
      lower,
      Paint()..color = _wave.withValues(alpha: 0.25)..strokeWidth = 1,
    );
    canvas.drawPath(
      wave,
      Paint()..color = _wave..strokeWidth = 2.2,
    );

    // Pressure nodes.
    for (final node in result.nodes) {
      final x = left + span * (node / result.gap);
      for (var y = midY - amp - 12; y < midY + amp + 12; y += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x, min(y + 5, midY + amp + 12)),
          Paint()..color = _node.withValues(alpha: 0.8)..strokeWidth = 1.2,
        );
      }
    }

    // Object at the selected node.
    final idx = nodeIndex.clamp(0, result.nodes.length - 1);
    final objectX = left + span * (result.nodes[idx] / result.gap);
    final ratio = result.diameter / result.gap;
    final radius = min(38.0, max(5.0, ratio * span));
    canvas.drawCircle(
      Offset(objectX, midY),
      radius,
      Paint()..color = _object.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      Offset(objectX, midY),
      radius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Transducer and reflector.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, midY - 34, 26, 68),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF4361EE),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - 30, midY - 44, 16, 88),
      Paint()..color = const Color(0xFFADB5BD),
    );

    final label = Paint()..color = Colors.white70;
    // ignore: avoid_unnecessary_containers
    _text(canvas, 'emitter', 6, midY + 44, label, 11);
    _text(canvas, 'reflector', size.width - 66, midY + 56, label, 11);
    _text(canvas, 'L = ${_fmt(result.gap)} m = n·λ/2', left + 6, 12, label, 12);
  }

  void _text(Canvas canvas, String text, double x, double y, Paint paint, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: paint.color, fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }

  String _fmt(double v) {
    if (v.abs() >= 100) return v.toStringAsFixed(0);
    if (v.abs() >= 1) return v.toStringAsFixed(2);
    if (v.abs() >= 0.001) return v.toStringAsFixed(4);
    return v.toStringAsExponential(1);
  }

  @override
  bool shouldRepaint(covariant FieldPainter oldDelegate) {
    return oldDelegate.result != result ||
        oldDelegate.phase != phase ||
        oldDelegate.nodeIndex != nodeIndex;
  }
}

class ArcPainter extends CustomPainter {
  ArcPainter({required this.amplitudes, required this.phases});

  final List<double> amplitudes;
  final List<double> phases;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0B1020));

    final center = Offset(size.width * 0.62, size.height * 0.55);
    final radius = min(size.width, size.height) * 0.34;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF4361EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Reflector opposite the arc midpoint.
    final rx = center.dx - radius - 34;
    canvas.drawRect(
      Rect.fromLTWH(rx, center.dy - 42, 12, 84),
      Paint()..color = const Color(0xFFADB5BD),
    );

    canvas.drawLine(
      Offset(center.dx + radius + 10, center.dy),
      Offset(rx + 12, center.dy),
      Paint()
        ..color = const Color(0xFF6C757D).withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );

    for (var i = 0; i < 19; i++) {
      final angle = (-45 + i * 5) * pi / 180.0;
      final pos = Offset(
        center.dx + radius * cos(angle),
        center.dy - radius * sin(angle),
      );
      final isTrumpet = i >= 13;
      final baseColor = isTrumpet ? const Color(0xFFF9C74F) : const Color(0xFF4CC9F0);
      final alpha = 0.35 + 0.65 * amplitudes[i];
      final paint = Paint()..color = baseColor.withValues(alpha: alpha);

      if (isTrumpet) {
        final p = Path()
          ..moveTo(pos.dx - 6, pos.dy - 5)
          ..lineTo(pos.dx + 7, pos.dy)
          ..lineTo(pos.dx - 6, pos.dy + 5)
          ..close();
        canvas.drawPath(p, paint);
      } else {
        canvas.drawCircle(pos, 5.5, paint);
      }

      canvas.drawLine(
        pos,
        center,
        Paint()..color = baseColor.withValues(alpha: 0.12 + 0.2 * amplitudes[i])..strokeWidth = 1,
      );
    }

    canvas.drawCircle(center, 9, Paint()..color = const Color(0xFFFF6B6B));
    canvas.drawCircle(
      center,
      9,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final tp = TextPainter(
      text: const TextSpan(
        text: '13 drums  ·  6 trumpets  ·  90° arc',
        style: TextStyle(color: Colors.white70, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(12, size.height - 22));
  }

  @override
  bool shouldRepaint(covariant ArcPainter oldDelegate) {
    return oldDelegate.amplitudes != amplitudes || oldDelegate.phases != phases;
  }
}

/// Heatmap of the solved complex pressure field (horizontal plane).
class ArrayFieldPainter extends CustomPainter {
  ArrayFieldPainter({required this.field, required this.emitters});

  final ArrayFieldResult field;
  final List<ArrayEmitter> emitters;

  static const _navy = Color(0xFF0B1020);
  static const _blue = Color(0xFF1D4ED8);
  static const _cyan = Color(0xFF4CC9F0);
  static const _amber = Color(0xFFF9C74F);
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / field.width;
    final ch = size.height / field.height;

    for (var gy = 0; gy < field.height; gy++) {
      for (var gx = 0; gx < field.width; gx++) {
        final v = field.values[gy * field.width + gx];
        canvas.drawRect(
          Rect.fromLTWH(gx * cw, gy * ch, cw + 0.6, ch + 0.6),
          Paint()..color = _heat(v),
        );
      }
    }

    double px(double x) => (x + field.bounds) / (2 * field.bounds) * size.width;
    double py(double y) => size.height - (y + field.bounds) / (2 * field.bounds) * size.height;

    // Rigid reflector plane.
    final rx = px(field.reflectorX);
    canvas.drawRect(
      Rect.fromLTWH(rx - 3, 0, 6, size.height),
      Paint()..color = const Color(0xFFADB5BD).withValues(alpha: 0.85),
    );

    // Trap target at the object.
    canvas.drawCircle(
      Offset(px(0), py(0)),
      8,
      Paint()..color = const Color(0xFFFF6B6B),
    );
    canvas.drawCircle(
      Offset(px(0), py(0)),
      13,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Emitters. Filled markers show amplitude; outline marks the phase angle.
    for (final e in emitters) {
      final pos = Offset(px(e.x), py(e.y));
      final base = e.isTrumpet ? _amber : _cyan;
      canvas.drawCircle(
        pos,
        4.5,
        Paint()..color = base.withValues(alpha: 0.3 + 0.7 * e.amplitude),
      );
      final a = e.phaseDeg * pi / 180.0;
      canvas.drawLine(
        pos,
        pos + Offset(7 * cos(a), -7 * sin(a)),
        Paint()..color = Colors.white..strokeWidth = 1.2,
      );
    }

    final label = TextPainter(
      text: TextSpan(
        text: 'focus ${field.focusDb.toStringAsFixed(1)} dB vs mean  ·  '
            '${field.peakDb.toStringAsFixed(1)} dB vs peak',
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 20, label.width + 12, 20),
      Paint()..color = _navy.withValues(alpha: 0.75),
    );
    label.paint(canvas, Offset(6, size.height - 17));
  }

  Color _heat(double t) {
    final v = t.clamp(0.0, 1.0);
    if (v < 0.25) return Color.lerp(_navy, _blue, v / 0.25)!;
    if (v < 0.5) return Color.lerp(_blue, _cyan, (v - 0.25) / 0.25)!;
    if (v < 0.75) return Color.lerp(_cyan, _amber, (v - 0.5) / 0.25)!;
    return Color.lerp(_amber, _white, (v - 0.75) / 0.25)!;
  }

  @override
  bool shouldRepaint(covariant ArrayFieldPainter oldDelegate) {
    return oldDelegate.field != field || oldDelegate.emitters != emitters;
  }
}
