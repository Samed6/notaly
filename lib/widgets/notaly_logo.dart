import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo vectoriel de Notaly : une page avec un coin corné et des lignes de
/// texte, dans un carré arrondi noir — reflète l'icône de l'application
/// (voir assets/icon/icon.png) pour une identité visuelle cohérente.
class NotalyLogo extends StatelessWidget {
  final double size;

  const NotalyLogo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NotalyLogoPainter(),
      ),
    );
  }
}

class _NotalyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgRadius = size.width * 0.22;
    final bgPaint = Paint()..color = AppColors.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(bgRadius)),
      bgPaint,
    );

    final pageW = size.width * 0.44;
    final pageH = size.height * 0.54;
    final pageX = (size.width - pageW) / 2;
    final pageY = (size.height - pageH) / 2;
    final fold = pageW * 0.28;

    final pagePath = Path()
      ..moveTo(pageX, pageY)
      ..lineTo(pageX + pageW - fold, pageY)
      ..lineTo(pageX + pageW, pageY + fold)
      ..lineTo(pageX + pageW, pageY + pageH)
      ..lineTo(pageX, pageY + pageH)
      ..close();
    canvas.drawPath(pagePath, Paint()..color = AppColors.onPrimary);

    final foldPath = Path()
      ..moveTo(pageX + pageW - fold, pageY)
      ..lineTo(pageX + pageW, pageY)
      ..lineTo(pageX + pageW, pageY + fold)
      ..close();
    canvas.drawPath(foldPath, Paint()..color = AppColors.outlineVariant);

    final lineX0 = pageX + pageW * 0.18;
    final lineX1 = pageX + pageW * 0.82;
    final lineHeight = pageH * 0.05;
    final startY = pageY + pageH * 0.46;
    final gap = pageH * 0.16;
    final widths = [1.0, 1.0, 0.6];
    final linePaint = Paint()..color = AppColors.primary;
    for (var i = 0; i < widths.length; i++) {
      final y0 = startY + i * gap;
      final x1 = lineX0 + (lineX1 - lineX0) * widths[i];
      final rect = Rect.fromLTRB(lineX0, y0, x1, y0 + lineHeight);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(lineHeight / 2)),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
