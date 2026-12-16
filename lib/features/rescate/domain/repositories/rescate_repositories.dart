import '../entities/evento.dart';
import '../entities/mensaje.dart';
import '../entities/posicion.dart';

abstract interface class PosicionesRepository {
  Future<void> guardar(Posicion posicion);
  Stream<List<Posicion>> observar(String sesionId);
}

abstract interface class MensajesRepository {
  Future<void> enviar(Mensaje mensaje);
  Stream<List<Mensaje>> observar(String sesionId);
}

abstract interface class EventosRepository {
  Future<void> guardar(Evento evento);
  Stream<List<Evento>> observar(String sesionId);
}