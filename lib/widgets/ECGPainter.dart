import 'package:flutter/material.dart';

class _ECGPainter extends CustomPainter {
  final List<double> data;

  _ECGPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();

    double dx = 0;
    double stepX = size.width / data.length;

    for (int i = 0; i < data.length; i++) {
      double normalized = data[i] / 700;
      double y = size.height - (normalized * size.height);

      if (i == 0) {
        path.moveTo(dx, y);
      } else {
        path.lineTo(dx, y);
      }

      dx += stepX;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ECGPainter oldDelegate) => true;
}
