import 'package:flutter/material.dart';

class AgedPaper extends StatelessWidget {
  const AgedPaper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFE7CF8C)),
      child: CustomPaint(
        painter: const _AgedPaperPainter(),
        child: child,
      ),
    );
  }
}

class _AgedPaperPainter extends CustomPainter {
  const _AgedPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final edgePaint = Paint()
      ..color = const Color(0x22905F26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;
    canvas.drawRect(Offset.zero & size, edgePaint);

    final stainPaint = Paint()..color = const Color(0x1E6C4A24);
    final stains = <Offset>[
      Offset(size.width * 0.14, size.height * 0.10),
      Offset(size.width * 0.82, size.height * 0.18),
      Offset(size.width * 0.30, size.height * 0.78),
      Offset(size.width * 0.72, size.height * 0.65),
    ];
    for (final stain in stains) {
      canvas.drawOval(
        Rect.fromCenter(center: stain, width: size.width * 0.18, height: size.height * 0.08),
        stainPaint,
      );
    }

    final fiberPaint = Paint()
      ..color = const Color(0x226C4A24)
      ..strokeWidth = 0.7;
    for (var i = 0; i < 34; i += 1) {
      final y = (i * 47) % size.height;
      final start = Offset((i * 29) % size.width, y);
      final end = Offset((start.dx + size.width * 0.22) % size.width, y + 9);
      canvas.drawLine(start, end, fiberPaint);
    }

    final creasePaint = Paint()
      ..color = const Color(0x246C4A24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.22)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.18, size.width * 0.62, size.height * 0.30)
      ..quadraticBezierTo(size.width * 0.82, size.height * 0.38, size.width * 0.92, size.height * 0.34);
    canvas.drawPath(path, creasePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
