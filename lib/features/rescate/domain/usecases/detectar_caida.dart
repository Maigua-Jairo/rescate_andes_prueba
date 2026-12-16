import '../entities/lectura_aceleracion.dart';

/// Reconoce la secuencia caída libre seguida de impacto.
/// Es lógica pura: no depende de Flutter ni del sensor concreto.
class DetectorCaida {
  DetectorCaida({
    this.umbralCaidaLibre = 3.0,
    this.duracionMinimaCaidaLibre = const Duration(milliseconds: 150),
    this.umbralImpacto = 25.0,
    this.ventanaImpacto = const Duration(milliseconds: 500),
  });

  final double umbralCaidaLibre;
  final Duration duracionMinimaCaidaLibre;
  final double umbralImpacto;
  final Duration ventanaImpacto;

  DateTime? _inicioCaidaLibre;
  DateTime? _ultimaLecturaBaja;
  bool _caidaLibreConfirmada = false;

  /// Devuelve true solo cuando la secuencia completa se reconoce.
  bool procesar(LecturaAceleracion lectura) {
    final magnitud = lectura.magnitud;

    if (magnitud < umbralCaidaLibre) {
      _inicioCaidaLibre ??= lectura.momento;
      _ultimaLecturaBaja = lectura.momento;
      final duracion = lectura.momento.difference(_inicioCaidaLibre!);
      if (duracion >= duracionMinimaCaidaLibre) {
        _caidaLibreConfirmada = true;
      }
      return false;
    }

    if (_caidaLibreConfirmada) {
      final tiempoDesdeCaida = lectura.momento.difference(_ultimaLecturaBaja!);

      if (magnitud >= umbralImpacto) {
        final dentroDeVentana = tiempoDesdeCaida <= ventanaImpacto;
        _reiniciar();
        return dentroDeVentana;
      }

      // Si la ventana venció sin impacto, se descarta la secuencia.
      if (tiempoDesdeCaida > ventanaImpacto) _reiniciar();
      return false;
    }

    // Una lectura normal interrumpe una caída libre que aún no se confirmó.
    _reiniciar();
    return false;
  }

  void _reiniciar() {
    _inicioCaidaLibre = null;
    _ultimaLecturaBaja = null;
    _caidaLibreConfirmada = false;
  }
}