import '../entities/posicion.dart';

enum ResultadoPermiso { concedido, denegado, denegadoPermanente, servicioDesactivado }

abstract interface class UbicacionService {
  Future<ResultadoPermiso> pedirPermiso();
  Future<Posicion> posicionActual(String sesionId);
  Future<void> abrirAjustes();
}