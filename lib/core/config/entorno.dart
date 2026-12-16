/// Valores de configuración que se pasan al compilar con --dart-define.
abstract final class Entorno {
  static const sesionId = String.fromEnvironment('SESION_ID');
}