import 'dart:math' as math;

class LecturaAceleracion {
  const LecturaAceleracion({
    required this.x,
    required this.y,
    required this.z,
    required this.momento,
  });

  final double x;
  final double y;
  final double z;
  final DateTime momento;

  /// Magnitud del vector de aceleración, en m/s².
  double get magnitud => math.sqrt(x * x + y * y + z * z);
}