import '../entities/clima.dart';

abstract interface class ClimaRepository {
  Future<Clima> consultar({required double latitud, required double longitud});
}