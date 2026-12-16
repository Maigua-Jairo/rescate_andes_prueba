class Posicion {
  const Posicion({
    required this.sesionId,
    required this.latitud,
    required this.longitud,
    this.creadoEn,
  });

  final String sesionId;
  final double latitud;
  final double longitud;
  final DateTime? creadoEn;
}