import '../entities/evento.dart';
import '../entities/lectura_aceleracion.dart';

abstract interface class SensorAceleracion {
  FuenteLectura get fuente;
  Stream<LecturaAceleracion> get lecturas;
  void detener();
}

abstract interface class SimuladorAceleracion implements SensorAceleracion {
  void fijarMagnitud(double valor);
  Future<void> simularCaida();
}