enum TipoEvento { posibleCaida, estoyBien, alertaConfirmada }

enum FuenteLectura { real, simulada }

class Evento {
  const Evento({
    required this.sesionId,
    required this.tipo,
    required this.fuente,
    this.latitud,
    this.longitud,
    this.creadoEn,
  });

  final String sesionId;
  final TipoEvento tipo;
  final FuenteLectura fuente;
  final double? latitud;
  final double? longitud;
  final DateTime? creadoEn;
}