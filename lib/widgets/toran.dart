import 'package:flutter/material.dart';

/// A brass step pattern drawn along the waterline.
class Toran extends StatelessWidget {
  const Toran({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 8,
    width: double.infinity,
    child: CustomPaint(painter: _ToranPainter()),
  );
}

class _ToranPainter extends CustomPainter {
  const _ToranPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final steps = Path()..moveTo(0, 6);
    for (var x = 0.0; x < size.width; x += 32) {
      steps
        ..relativeLineTo(6, 0)
        ..relativeLineTo(0, -2)
        ..relativeLineTo(5, 0)
        ..relativeLineTo(0, -2)
        ..relativeLineTo(10, 0)
        ..relativeLineTo(0, 2)
        ..relativeLineTo(5, 0)
        ..relativeLineTo(0, 2)
        ..relativeLineTo(6, 0);
    }
    canvas.drawPath(
      steps,
      Paint()
        ..color = const Color(0xFFECBC70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(_ToranPainter oldDelegate) => false;
}
