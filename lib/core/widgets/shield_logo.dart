import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';

class ShieldLogo extends StatelessWidget {
  const ShieldLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Strings.logoLabel,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: const CustomPaint(painter: _ShieldPainter()),
        ),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter();

  static const _corner = 0.26;
  static const _stroke = 0.065;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final base = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(s * _corner),
    );
    canvas.drawRRect(base, Paint()..color = AppColors.primary);

    Offset p(double x, double y) => Offset(x * s, y * s);
    final line = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * _stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shield = Path()
      ..moveTo(p(0.5, 0.2).dx, p(0.5, 0.2).dy)
      ..lineTo(p(0.74, 0.29).dx, p(0.74, 0.29).dy)
      ..lineTo(p(0.74, 0.5).dx, p(0.74, 0.5).dy)
      ..cubicTo(
        p(0.74, 0.66).dx,
        p(0.74, 0.66).dy,
        p(0.62, 0.76).dx,
        p(0.62, 0.76).dy,
        p(0.5, 0.82).dx,
        p(0.5, 0.82).dy,
      )
      ..cubicTo(
        p(0.38, 0.76).dx,
        p(0.38, 0.76).dy,
        p(0.26, 0.66).dx,
        p(0.26, 0.66).dy,
        p(0.26, 0.5).dx,
        p(0.26, 0.5).dy,
      )
      ..lineTo(p(0.26, 0.29).dx, p(0.26, 0.29).dy)
      ..close();
    canvas.drawPath(shield, line);

    final check = Path()
      ..moveTo(p(0.39, 0.5).dx, p(0.39, 0.5).dy)
      ..lineTo(p(0.47, 0.58).dx, p(0.47, 0.58).dy)
      ..lineTo(p(0.61, 0.42).dx, p(0.61, 0.42).dy);
    canvas.drawPath(check, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
