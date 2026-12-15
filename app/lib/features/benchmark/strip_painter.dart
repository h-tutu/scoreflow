import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';
import 'package:scoreflow_core/scoreflow_core.dart';

/// Synthetic 20-page strip. M0 measures layout + paint + cache pressure without
/// depending on real image decode; the real virtual strip painter lands in M3.
class StripPainter extends CustomPainter {
  StripPainter({
    required this.layout,
    required this.scrollY,
    required this.readingLine,
  }) : super(repaint: scrollY);

  final ScoreLayout layout;
  final ValueListenable<double> scrollY;
  final double readingLine;

  static final Paint _paper = Paint()..color = AppColors.paper;
  static final Paint _edge = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.16)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  static final Paint _staff = Paint()
    ..color = AppColors.ink.withValues(alpha: 0.72)
    ..strokeWidth = 1.1;
  static final Paint _seam = Paint()
    ..color = AppColors.accent.withValues(alpha: 0.22)
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);

    final y = scrollY.value;
    final viewTop = y - size.height * 0.5;
    final viewBottom = y + size.height * 1.5;

    for (final page in layout.pages) {
      if (page.bottom < viewTop || page.top > viewBottom) continue;
      final top = page.top - y;
      final rect = Rect.fromLTWH(0, top, size.width, page.displayHeight);

      canvas.save();
      canvas.clipRect(rect);
      canvas.drawRect(rect, _paper);
      canvas.drawRect(rect.deflate(0.5), _edge);
      _drawPageInk(canvas, rect, page.index);
      canvas.restore();

      canvas.drawLine(
        Offset(0, page.bottom - y),
        Offset(size.width, page.bottom - y),
        _seam,
      );
    }

    final readingY = size.height * readingLine;
    _drawDashedLine(
      canvas,
      Offset(0, readingY),
      Offset(size.width, readingY),
      Paint()
        ..color = AppColors.accent.withValues(alpha: 0.7)
        ..strokeWidth = 1,
    );
    _drawLabel(canvas, 'READ', Offset(12, readingY - 18), AppColors.accent);
  }

  void _drawPageInk(Canvas canvas, Rect rect, int index) {
    final left = rect.left + 20;
    final right = rect.right - 20;
    final top = rect.top + 22;
    final bottom = rect.bottom - 22;
    if (right <= left || bottom <= top) return;

    _drawLabel(
      canvas,
      'P${index + 1}',
      Offset(right - 30, top - 4),
      AppColors.ink.withValues(alpha: 0.45),
    );

    const systemCount = 7;
    final systemHeight = (bottom - top) / systemCount;
    for (var system = 0; system < systemCount; system++) {
      final center = top + systemHeight * (system + 0.5);
      final lineGap = (systemHeight * 0.06).clamp(3.0, 6.0).toDouble();
      for (var line = -2; line <= 2; line++) {
        final lineY = center + line * lineGap;
        canvas.drawLine(Offset(left, lineY), Offset(right, lineY), _staff);
      }
      // A short phrase mark to make the synthetic page less uniform.
      final markY = center + lineGap * 2.8;
      canvas.drawLine(
        Offset(left + 12, markY),
        Offset(left + 58 + (system * 13) % 80, markY),
        Paint()
          ..color = AppColors.ink.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
      );
    }
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 6.0;
    const gap = 5.0;
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final length = ui.Offset(dx, dy).distance;
    if (length <= 0) return;
    final ux = dx / length;
    final uy = dy / length;
    var distance = 0.0;
    while (distance < length) {
      final start = Offset(from.dx + ux * distance, from.dy + uy * distance);
      final endDistance = distance + dash;
      final capped = endDistance > length ? length : endDistance;
      final end = Offset(from.dx + ux * capped, from.dy + uy * capped);
      canvas.drawLine(start, end, paint);
      distance += dash + gap;
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant StripPainter oldDelegate) =>
      oldDelegate.layout != layout || oldDelegate.readingLine != readingLine;
}
