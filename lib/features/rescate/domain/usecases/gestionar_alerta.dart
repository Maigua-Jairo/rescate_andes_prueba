import 'dart:async';

import '../entities/evento.dart';
import '../entities/mensaje.dart';
import '../entities/posicion.dart';
import '../repositories/rescate_repositories.dart';
import '../services/ubicacion_service.dart';

enum FaseAlerta { inactiva, cuentaRegresiva, confirmada }

class EstadoAlerta {
  const EstadoAlerta(this.fase, {this.segundosRestantes = 0});

  final FaseAlerta fase;
  final int segundosRestantes;
}

class GestionarAlerta {
  GestionarAlerta({
    required this.sesionId,
    required EventosRepository eventos,
    required MensajesRepository mensajes,
    required UbicacionService ubicacion,
    required this.alFallar,
    this.segundosEspera = 20,
  })  : _eventos = eventos,
        _mensajes = mensajes,
        _ubicacion = ubicacion;

  final String sesionId;
  final int segundosEspera;
  final void Function(Object error) alFallar;
  final EventosRepository _eventos;
  final MensajesRepository _mensajes;
  final UbicacionService _ubicacion;

  final _estados = StreamController<EstadoAlerta>.broadcast();
  EstadoAlerta _actual = const EstadoAlerta(FaseAlerta.inactiva);
  Timer? _temporizador;
  int _restantes = 0;
  FuenteLectura _fuente = FuenteLectura.real;

  Stream<EstadoAlerta> get estados => _estados.stream;

  /// Inicia la cuenta regresiva. Las caídas detectadas durante una cuenta activa se ignoran.
  void posibleCaida(FuenteLectura fuente) {
    if (_actual.fase != FaseAlerta.inactiva) return;

    _fuente = fuente;
    _restantes = segundosEspera;
    _publicar(EstadoAlerta(
      FaseAlerta.cuentaRegresiva,
      segundosRestantes: _restantes,
    ));
    _registrarEvento(TipoEvento.posibleCaida);

    _temporizador = Timer.periodic(const Duration(seconds: 1), (_) => _avanzar());
  }

  Future<void> estoyBien() async {
    if (_actual.fase != FaseAlerta.cuentaRegresiva) return;

    _temporizador?.cancel();
    _publicar(const EstadoAlerta(FaseAlerta.inactiva));

    await _registrarEvento(TipoEvento.estoyBien);
    await _mensaje('El andinista confirmó que está bien.');
  }

  void dispose() {
    _temporizador?.cancel();
    _estados.close();
  }

  void _avanzar() {
    _restantes--;
    if (_restantes > 0) {
      _publicar(EstadoAlerta(
        FaseAlerta.cuentaRegresiva,
        segundosRestantes: _restantes,
      ));
      return;
    }
    _temporizador?.cancel();
    _confirmarAlerta();
  }

  Future<void> _confirmarAlerta() async {
    _publicar(const EstadoAlerta(FaseAlerta.confirmada));
    try {
      final posicion = await _posicionOpcional();
      await _seguro(() => _eventos.guardar(Evento(
            sesionId: sesionId,
            tipo: TipoEvento.alertaConfirmada,
            fuente: _fuente,
            latitud: posicion?.latitud,
            longitud: posicion?.longitud,
          )));
      await _mensaje(
        'ALERTA: posible caída confirmada. El andinista no respondió en '
        '$segundosEspera segundos.',
      );
    } finally {
      _publicar(const EstadoAlerta(FaseAlerta.inactiva));
    }
  }

  void _publicar(EstadoAlerta estado) {
    _actual = estado;
    if (!_estados.isClosed) _estados.add(estado);
  }

  Future<void> _registrarEvento(TipoEvento tipo) {
    return _seguro(() => _eventos.guardar(Evento(
          sesionId: sesionId,
          tipo: tipo,
          fuente: _fuente,
        )));
  }

  Future<void> _mensaje(String contenido) {
    return _seguro(() => _mensajes.enviar(Mensaje(
          sesionId: sesionId,
          emisor: Emisor.sistema,
          contenido: contenido,
        )));
  }

  Future<Posicion?> _posicionOpcional() async {
    try {
      return await _ubicacion.posicionActual(sesionId);
    } catch (error) {
      alFallar(error);
      return null;
    }
  }

  Future<void> _seguro(Future<void> Function() accion) async {
    try {
      await accion();
    } catch (error) {
      alFallar(error);
    }
  }
}