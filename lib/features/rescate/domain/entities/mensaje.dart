enum Emisor { andinista, rescatista, sistema }

class Mensaje {
  const Mensaje({
    required this.sesionId,
    required this.emisor,
    required this.contenido,
    this.creadoEn,
  });

  final String sesionId;
  final Emisor emisor;
  final String contenido;
  final DateTime? creadoEn;
}