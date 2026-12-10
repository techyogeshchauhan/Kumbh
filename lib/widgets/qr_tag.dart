import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/theme.dart';
import '../domain/qr_payload.dart';
import 'common.dart';

/// Slip with a dashed border: item tag, child's band or handover receipt.
class QrTag extends StatelessWidget {
  const QrTag({
    super.key,
    required this.code,
    required this.heading,
    required this.lines,
  });

  final QrPayload code;
  final String heading;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final data = code.encode();
    return CustomPaint(
      foregroundPainter: _DashedBorder(context.kp.saffron),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.kp.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          spacing: 14,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: QrImageView(
                data: data,
                size: 120,
                padding: const EdgeInsets.all(8),
                backgroundColor: Colors.white,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                semanticsLabel: data,
              ),
            ),
            Expanded(
              child: Gapped(
                gap: 2,
                children: [
                  Text(heading, style: context.text.headlineSmall),
                  for (final t in lines)
                    Text(t, style: context.text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(16),
        ),
      );
    for (final m in outline.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
