import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PetPalLogo extends StatelessWidget {
  const PetPalLogo({super.key, this.size = 180, this.showTitle = true});

  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.displayMedium?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: -1.6,
          color: PetPalColors.navy,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _PetPalLogoPainter(),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 18),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: titleStyle,
              children: const [
                TextSpan(text: 'Pet'),
                TextSpan(
                  text: 'Pal',
                  style: TextStyle(color: PetPalColors.teal),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Smart Pet Care & Appointment Management',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF4D6781),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

class _PetPalLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final circlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round
      ..color = PetPalColors.teal;

    final circleRect = Rect.fromCircle(center: center, radius: size.width * 0.36);
    canvas.drawArc(circleRect, math.pi * 0.95, math.pi * 1.75, false, circlePaint);

    final bodyPaint = Paint()..color = PetPalColors.orange;
    final navyPaint = Paint()..color = PetPalColors.navy;
    final whitePaint = Paint()..color = Colors.white;
    final tealPaint = Paint()..color = PetPalColors.teal;

    final dogBody = Path()
      ..moveTo(size.width * 0.30, size.height * 0.74)
      ..quadraticBezierTo(size.width * 0.16, size.height * 0.60, size.width * 0.22, size.height * 0.42)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.25, size.width * 0.42, size.height * 0.22)
      ..quadraticBezierTo(size.width * 0.52, size.height * 0.20, size.width * 0.57, size.height * 0.30)
      ..quadraticBezierTo(size.width * 0.64, size.height * 0.40, size.width * 0.58, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.54, size.height * 0.67, size.width * 0.45, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.37, size.height * 0.82, size.width * 0.30, size.height * 0.74)
      ..close();
    canvas.drawPath(dogBody, bodyPaint);

    final dogEar = Path()
      ..moveTo(size.width * 0.34, size.height * 0.33)
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.28, size.width * 0.24, size.height * 0.15)
      ..quadraticBezierTo(size.width * 0.30, size.height * 0.12, size.width * 0.37, size.height * 0.25)
      ..close();
    canvas.drawPath(dogEar, bodyPaint);

    final catBody = Path()
      ..moveTo(size.width * 0.42, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.54, size.height * 0.68, size.width * 0.62, size.height * 0.57)
      ..quadraticBezierTo(size.width * 0.68, size.height * 0.46, size.width * 0.67, size.height * 0.39)
      ..quadraticBezierTo(size.width * 0.66, size.height * 0.31, size.width * 0.60, size.height * 0.29)
      ..quadraticBezierTo(size.width * 0.53, size.height * 0.27, size.width * 0.49, size.height * 0.33)
      ..quadraticBezierTo(size.width * 0.46, size.height * 0.39, size.width * 0.45, size.height * 0.48)
      ..quadraticBezierTo(size.width * 0.44, size.height * 0.60, size.width * 0.42, size.height * 0.75)
      ..close();
    canvas.drawPath(catBody, whitePaint);
    canvas.drawPath(catBody, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02
      ..color = navyPaint.color);

    final catFaceLeft = Offset(size.width * 0.48, size.height * 0.46);
    final catFaceRight = Offset(size.width * 0.57, size.height * 0.46);
    canvas.drawCircle(catFaceLeft, size.width * 0.012, navyPaint);
    canvas.drawCircle(catFaceRight, size.width * 0.012, navyPaint);
    canvas.drawCircle(Offset(size.width * 0.525, size.height * 0.52), size.width * 0.008, navyPaint);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(size.width * 0.525, size.height * 0.54), width: size.width * 0.08, height: size.height * 0.04),
      0,
      math.pi,
      false,
      navyPaint..strokeWidth = size.width * 0.015..style = PaintingStyle.stroke,
    );

    final dogHead = Path()
      ..moveTo(size.width * 0.46, size.height * 0.25)
      ..quadraticBezierTo(size.width * 0.50, size.height * 0.22, size.width * 0.55, size.height * 0.22)
      ..quadraticBezierTo(size.width * 0.61, size.height * 0.24, size.width * 0.64, size.height * 0.30)
      ..quadraticBezierTo(size.width * 0.64, size.height * 0.38, size.width * 0.56, size.height * 0.41)
      ..quadraticBezierTo(size.width * 0.48, size.height * 0.39, size.width * 0.46, size.height * 0.25)
      ..close();
    canvas.drawPath(dogHead, bodyPaint);

    canvas.drawCircle(Offset(size.width * 0.62, size.height * 0.28), size.width * 0.05, navyPaint);
    canvas.drawCircle(Offset(size.width * 0.34, size.height * 0.69), size.width * 0.17, navyPaint..color = PetPalColors.navy.withOpacity(0.98));
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.71), size.width * 0.06, bodyPaint);

    final pawTile = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.81, size.height * 0.44), width: size.width * 0.16, height: size.width * 0.16),
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(pawTile, tealPaint);
    canvas.drawCircle(Offset(size.width * 0.81, size.height * 0.44), size.width * 0.025, whitePaint);
    for (final offset in [
      Offset(size.width * 0.77, size.height * 0.40),
      Offset(size.width * 0.85, size.height * 0.40),
      Offset(size.width * 0.76, size.height * 0.47),
      Offset(size.width * 0.86, size.height * 0.47),
    ]) {
      canvas.drawCircle(offset, size.width * 0.012, whitePaint);
    }

    final calendar = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width * 0.78, size.height * 0.78), width: size.width * 0.24, height: size.width * 0.18),
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(calendar, whitePaint);
    canvas.drawRRect(calendar, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.022
      ..color = navyPaint.color);
    canvas.drawLine(
      Offset(size.width * 0.71, size.height * 0.71),
      Offset(size.width * 0.71, size.height * 0.69),
      navyPaint..strokeWidth = size.width * 0.016,
    );
    canvas.drawLine(
      Offset(size.width * 0.85, size.height * 0.71),
      Offset(size.width * 0.85, size.height * 0.69),
      navyPaint..strokeWidth = size.width * 0.016,
    );
    canvas.drawCircle(Offset(size.width * 0.81, size.height * 0.79), size.width * 0.03, tealPaint);
    canvas.drawLine(
      Offset(size.width * 0.79, size.height * 0.79),
      Offset(size.width * 0.80, size.height * 0.80),
      whitePaint..strokeWidth = size.width * 0.018,
    );
    canvas.drawLine(
      Offset(size.width * 0.80, size.height * 0.80),
      Offset(size.width * 0.83, size.height * 0.76),
      whitePaint..strokeWidth = size.width * 0.018,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
