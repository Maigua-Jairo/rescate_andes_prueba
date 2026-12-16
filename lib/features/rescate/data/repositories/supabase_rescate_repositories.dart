import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/evento.dart';
import '../../domain/entities/mensaje.dart';
import '../../domain/entities/posicion.dart';
import '../../domain/repositories/rescate_repositories.dart';

DateTime? _fecha(Object? valor) =>
    valor == null ? null : DateTime.parse(valor as String);

class SupabasePosicionesRepository implements PosicionesRepository {
  SupabasePosicionesRepository(this._cliente);

  final SupabaseClient _cliente;

  @override
  Future<void> guardar(Posicion posicion) async {
    await _cliente.from('posiciones').insert({
      'sesion_id': posicion.sesionId,
      'latitud': posicion.latitud,
      'longitud': posicion.longitud,
    });
  }

  @override
  Stream<List<Posicion>> observar(String sesionId) {
    return _cliente
        .from('posiciones')
        .stream(primaryKey: ['id'])
        .eq('sesion_id', sesionId)
        .map((filas) {
          final posiciones = filas
              .map((f) => Posicion(
                    sesionId: f['sesion_id'] as String,
                    latitud: (f['latitud'] as num).toDouble(),
                    longitud: (f['longitud'] as num).toDouble(),
                    creadoEn: _fecha(f['created_at']),
                  ))
              .toList();
          posiciones.sort((a, b) =>
              (a.creadoEn ?? DateTime(0)).compareTo(b.creadoEn ?? DateTime(0)));
          return posiciones;
        });
  }
}

class SupabaseMensajesRepository implements MensajesRepository {
  SupabaseMensajesRepository(this._cliente);

  final SupabaseClient _cliente;

  @override
  Future<void> enviar(Mensaje mensaje) async {
    await _cliente.from('mensajes').insert({
      'sesion_id': mensaje.sesionId,
      'emisor': mensaje.emisor.name,
      'contenido': mensaje.contenido,
    });
  }

  @override
  Stream<List<Mensaje>> observar(String sesionId) {
    return _cliente
        .from('mensajes')
        .stream(primaryKey: ['id'])
        .eq('sesion_id', sesionId)
        .map((filas) {
          final mensajes = filas
              .map((f) => Mensaje(
                    sesionId: f['sesion_id'] as String,
                    emisor: Emisor.values.byName(f['emisor'] as String),
                    contenido: f['contenido'] as String,
                    creadoEn: _fecha(f['created_at']),
                  ))
              .toList();
          mensajes.sort((a, b) =>
              (a.creadoEn ?? DateTime(0)).compareTo(b.creadoEn ?? DateTime(0)));
          return mensajes;
        });
  }
}

class SupabaseEventosRepository implements EventosRepository {
  SupabaseEventosRepository(this._cliente);

  final SupabaseClient _cliente;

  static const _tipoATexto = {
    TipoEvento.posibleCaida: 'posible_caida',
    TipoEvento.estoyBien: 'estoy_bien',
    TipoEvento.alertaConfirmada: 'alerta_confirmada',
  };

  static const _textoATipo = {
    'posible_caida': TipoEvento.posibleCaida,
    'estoy_bien': TipoEvento.estoyBien,
    'alerta_confirmada': TipoEvento.alertaConfirmada,
  };

  @override
  Future<void> guardar(Evento evento) async {
    await _cliente.from('eventos').insert({
      'sesion_id': evento.sesionId,
      'tipo': _tipoATexto[evento.tipo],
      'fuente': evento.fuente.name,
      'latitud': evento.latitud,
      'longitud': evento.longitud,
    });
  }

  @override
  Stream<List<Evento>> observar(String sesionId) {
    return _cliente
        .from('eventos')
        .stream(primaryKey: ['id'])
        .eq('sesion_id', sesionId)
        .map((filas) {
          final eventos = filas
              .map((f) => Evento(
                    sesionId: f['sesion_id'] as String,
                    tipo: _textoATipo[f['tipo']]!,
                    fuente: FuenteLectura.values.byName(f['fuente'] as String),
                    latitud: (f['latitud'] as num?)?.toDouble(),
                    longitud: (f['longitud'] as num?)?.toDouble(),
                    creadoEn: _fecha(f['created_at']),
                  ))
              .toList();
          eventos.sort((a, b) =>
              (a.creadoEn ?? DateTime(0)).compareTo(b.creadoEn ?? DateTime(0)));
          return eventos;
        });
  }
}