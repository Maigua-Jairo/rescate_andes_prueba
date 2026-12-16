import 'dart:async';

import '../../domain/entities/evento.dart';
import '../../domain/entities/lectura_aceleracion.dart';
import '../../domain/services/sensor_aceleration.dart';

class SimuladorAceleracionImpl implements SimuladorAceleracion {
  SimuladorAceleracionImpl({
    this.intervalo = const Duration(milliseconds: 50),
  }) {
    _reloj = Timer.periodic(intervalo, (_) {
      if (!_enSecuencia) _emitir(_magnitud);
    });
  }

  final Duration intervalo;
  final _controlador = StreamController<LecturaAceleracion>.broadcast();
  late final Timer _reloj;
  double _magnitud = 9.8;
  bool _enSecuencia = false;

  @override
  FuenteLectura get fuente => FuenteLectura.simulada;

  @override
  Stream<LecturaAceleracion> get lecturas => _controlador.stream;

  @override
  void fijarMagnitud(double valor) => _magnitud = valor;

  @override
  Future<void> simularCaida() async {
    if (_enSecuencia) return;
    _enSecuencia = true;

    // Caída libre: el teléfono casi no registra aceleración (≈ 500 ms).
    for (var i = 0; i < 10; i++) {
      _emitir(0);
      await Future<void>.delayed(intervalo);
    }

    // Impacto: magnitud fijada con el deslizante (≈ 200 ms).
    for (var i = 0; i < 4; i++) {
      _emitir(_magnitud);
      await Future<void>.delayed(intervalo);
    }

    _enSecuencia = false;
  }

  void _emitir(double magnitud) {
    if (_controlador.isClosed) return;
    _controlador.add(
      LecturaAceleracion(x: 0, y: 0, z: magnitud, momento: DateTime.now()),
    );
  }

  @override
  void detener() {
    _reloj.cancel();
    _controlador.close();
  }
}