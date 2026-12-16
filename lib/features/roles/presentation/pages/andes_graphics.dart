import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Fondo con curvas de nivel topográficas estáticas en las esquinas
class TopographicBackgroundPainter extends CustomPainter {
  const TopographicBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Curvas topográficas esquina superior derecha
    for (int i = 0; i < 9; i++) {
      final offset = i * 16.0;
      final path = Path()
        ..moveTo(size.width * 0.42 + offset, 0)
        ..cubicTo(
          size.width * 0.48 + offset,
          size.height * 0.10,
          size.width * 0.72,
          size.height * 0.12 + offset * 0.6,
          size.width,
          size.height * 0.22 + offset * 0.8,
        );
      canvas.drawPath(path, paint);
    }

    // Curvas topográficas esquina inferior izquierda
    for (int i = 0; i < 10; i++) {
      final offset = i * 15.0;
      final path = Path()
        ..moveTo(0, size.height * 0.66 + offset * 0.6)
        ..cubicTo(
          size.width * 0.24,
          size.height * 0.70 + offset * 0.5,
          size.width * 0.34 + offset * 0.4,
          size.height * 0.86,
          size.width * 0.48 + offset * 0.7,
          size.height,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logotipo vectorial de montañas + torre de radio con degradado neón
class MountainBeaconPainter extends CustomPainter {
  const MountainBeaconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradientPaint = Paint()
      ..shader = AppColors.brandGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Silueta de tres cumbres andinas
    final mountainPath = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..lineTo(w * 0.27, h * 0.56)
      ..lineTo(w * 0.34, h * 0.65)
      ..lineTo(w * 0.49, h * 0.34)
      ..lineTo(w * 0.65, h * 0.63)
      ..lineTo(w * 0.74, h * 0.51)
      ..lineTo(w * 0.92, h * 0.88);
    canvas.drawPath(mountainPath, gradientPaint);

    // Aristas internas y relieve de nieve
    final ridgePath = Path()
      ..moveTo(w * 0.49, h * 0.34)
      ..lineTo(w * 0.45, h * 0.54)
      ..lineTo(w * 0.52, h * 0.62)
      ..lineTo(w * 0.47, h * 0.76)
      ..moveTo(w * 0.41, h * 0.50)
      ..lineTo(w * 0.45, h * 0.54)
      ..moveTo(w * 0.55, h * 0.47)
      ..lineTo(w * 0.50, h * 0.52)
      ..moveTo(w * 0.27, h * 0.56)
      ..lineTo(w * 0.25, h * 0.70)
      ..lineTo(w * 0.30, h * 0.76)
      ..moveTo(w * 0.74, h * 0.51)
      ..lineTo(w * 0.73, h * 0.68)
      ..lineTo(w * 0.79, h * 0.78);
    canvas.drawPath(ridgePath, gradientPaint);

    // Torre repetidora satelital en la cumbre derecha
    final towerTop = Offset(w * 0.68, h * 0.24);
    final towerPath = Path()
      ..moveTo(w * 0.62, h * 0.58)
      ..lineTo(towerTop.dx, towerTop.dy)
      ..lineTo(w * 0.73, h * 0.52)
      ..moveTo(w * 0.64, h * 0.46)
      ..lineTo(w * 0.71, h * 0.42)
      ..moveTo(w * 0.66, h * 0.35)
      ..lineTo(w * 0.70, h * 0.33);
    canvas.drawPath(towerPath, gradientPaint);

    // Nodo emisor central
    final dotPaint = Paint()
      ..shader = AppColors.brandGradient.createShader(rect)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(towerTop, 3.0, dotPaint);

    // Ondas de señal izquierda y derecha
    final wavePaint = Paint()
      ..shader = AppColors.brandGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 1; i <= 3; i++) {
      final radius = i * 6.5;
      // Arco izquierdo
      canvas.drawArc(
        Rect.fromCircle(center: towerTop, radius: radius),
        2.45,
        1.38,
        false,
        wavePaint,
      );
      // Arco derecho
      canvas.drawArc(
        Rect.fromCircle(center: towerTop, radius: radius),
        -0.69,
        1.38,
        false,
        wavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ícono lineal de Andinista con pin de ubicación GPS
class AndinistaIconPainter extends CustomPainter {
  final Color color;

  const AndinistaIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Cabeza y gorro
    canvas.drawCircle(Offset(w * 0.36, h * 0.23), w * 0.08, paint);

    // Mochila de expedición
    final backpack = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.33, w * 0.11, h * 0.24),
      const Radius.circular(4),
    );
    canvas.drawRRect(backpack, paint);

    // Torso y piernas en ascenso
    final body = Path()
      ..moveTo(w * 0.33, h * 0.34)
      ..lineTo(w * 0.31, h * 0.56)
      ..lineTo(w * 0.22, h * 0.80)
      ..moveTo(w * 0.31, h * 0.56)
      ..lineTo(w * 0.43, h * 0.67)
      ..lineTo(w * 0.41, h * 0.82)
      // Brazo y bastón de trekking
      ..moveTo(w * 0.35, h * 0.38)
      ..lineTo(w * 0.48, h * 0.48)
      ..moveTo(w * 0.49, h * 0.41)
      ..lineTo(w * 0.49, h * 0.83);
    canvas.drawPath(body, paint);

    // Pendiente de montaña bajo el andinista
    final slope = Path()
      ..moveTo(w * 0.15, h * 0.84)
      ..lineTo(w * 0.52, h * 0.84)
      ..lineTo(w * 0.66, h * 0.62)
      ..lineTo(w * 0.84, h * 0.62);
    canvas.drawPath(slope, paint);

    // Pin de ubicación GPS arriba a la derecha
    final pinCenter = Offset(w * 0.72, h * 0.29);
    final pinPath = Path()
      ..moveTo(pinCenter.dx, h * 0.50)
      ..quadraticBezierTo(
        w * 0.57,
        h * 0.37,
        w * 0.58,
        h * 0.28,
      )
      ..arcToPoint(
        Offset(w * 0.86, h * 0.28),
        radius: Radius.circular(w * 0.14),
        clockwise: true,
      )
      ..quadraticBezierTo(
        w * 0.87,
        h * 0.37,
        pinCenter.dx,
        h * 0.50,
      );
    canvas.drawPath(pinPath, paint);
    canvas.drawCircle(pinCenter, w * 0.045, paint);
  }

  @override
  bool shouldRepaint(covariant AndinistaIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Ícono lineal de Rescatista con casco y brújula de guardia
class RescatistaIconPainter extends CustomPainter {
  final Color color;

  const RescatistaIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Casco de rescate
    final helmet = Path()
      ..moveTo(w * 0.27, h * 0.27)
      ..arcToPoint(
        Offset(w * 0.57, h * 0.27),
        radius: Radius.circular(w * 0.15),
        clockwise: true,
      )
      ..moveTo(w * 0.23, h * 0.27)
      ..lineTo(w * 0.61, h * 0.27);
    canvas.drawPath(helmet, paint);

    // Emblema frontal del casco
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.42, h * 0.21),
        width: w * 0.08,
        height: h * 0.06,
      ),
      paint,
    );

    // Rostro
    final face = Path()
      ..moveTo(w * 0.30, h * 0.28)
      ..lineTo(w * 0.30, h * 0.36)
      ..arcToPoint(
        Offset(w * 0.54, h * 0.36),
        radius: Radius.circular(w * 0.12),
        clockwise: false,
      )
      ..lineTo(w * 0.54, h * 0.28);
    canvas.drawPath(face, paint);

    // Chaqueta / uniforme de guardia
    final jacket = Path()
      ..moveTo(w * 0.18, h * 0.72)
      ..lineTo(w * 0.18, h * 0.57)
      ..quadraticBezierTo(w * 0.18, h * 0.49, w * 0.28, h * 0.48)
      ..lineTo(w * 0.42, h * 0.58)
      ..lineTo(w * 0.56, h * 0.48)
      ..moveTo(w * 0.42, h * 0.58)
      ..lineTo(w * 0.42, h * 0.72)
      ..moveTo(w * 0.26, h * 0.60)
      ..lineTo(w * 0.35, h * 0.60)
      ..lineTo(w * 0.35, h * 0.65)
      ..lineTo(w * 0.26, h * 0.65)
      ..close();
    canvas.drawPath(jacket, paint);

    // Brújula de navegación abajo a la derecha
    final compassCenter = Offset(w * 0.68, h * 0.63);
    canvas.drawCircle(compassCenter, w * 0.16, paint);
    // Aro superior de la brújula
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.68, h * 0.44), radius: w * 0.04),
      0,
      3.1416 * 2,
      false,
      paint,
    );
    // Aguja de la brújula
    final needle = Path()
      ..moveTo(w * 0.62, h * 0.69)
      ..lineTo(w * 0.66, h * 0.60)
      ..lineTo(w * 0.74, h * 0.57)
      ..lineTo(w * 0.70, h * 0.66)
      ..close();
    canvas.drawPath(needle, paint);
  }

  @override
  bool shouldRepaint(covariant RescatistaIconPainter oldDelegate) =>
      oldDelegate.color != color;
}