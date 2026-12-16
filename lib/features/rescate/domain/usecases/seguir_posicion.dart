import 'dart:async';

import '../repositories/rescate_repositories.dart';
import '../services/ubicacion_service.dart';

class SeguirPosicion {
  SeguirPosicion({
    required UbicacionService ubicacion,
    required PosicionesRepository posiciones,
    required this.sesionId,
    required this.alFallar,
    this.intervalo = const Duration(seconds: 15),
  })  : _ubicacion = ubicacion,
        _posiciones = posiciones;

  final UbicacionService _ubicacion;
  final PosicionesRepository _posiciones;
  final String sesionId;
  final void Function(Object error) alFallar;
  final Duration intervalo;
  Timer? _temporizador;

  Future<ResultadoPermiso> iniciar() async {
    final resultado = await _ubicacion.pedirPermiso();
    if (resultado == ResultadoPermiso.concedido && _temporizador == null) {
      _temporizador = Timer.periodic(intervalo, (_) => _enviarPosicion());
    }
    return resultado;
  }

  Future<void> _enviarPosicion() async {
    try {
      final posicion = await _ubicacion.posicionActual(sesionId);
      await _posiciones.guardar(posicion);
    } catch (error) {
      alFallar(error);
    }
  }

  void detener() {
    _temporizador?.cancel();
    _temporizador = null;
  }
}