import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/evento.dart';
import '../../domain/entities/lectura_aceleracion.dart';
import '../../domain/services/sensor_aceleration.dart';

class SensorsPlusAceleracion implements SensorAceleracion {
  @override
  FuenteLectura get fuente => FuenteLectura.real;

  @override
  Stream<LecturaAceleracion> get lecturas {
    return accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).map(
      (evento) => LecturaAceleracion(
        x: evento.x,
        y: evento.y,
        z: evento.z,
        momento: DateTime.now(),
      ),
    );
  }

  @override
  void detener() {
    // La suscripción la cancela quien escucha el stream.
  }
}