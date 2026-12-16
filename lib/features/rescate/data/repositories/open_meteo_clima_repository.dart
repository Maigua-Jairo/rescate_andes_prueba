import 'dart:convert';
import 'dart:io';

import '../../domain/entities/clima.dart';
import '../../domain/repositories/clima_repository.dart';

class OpenMeteoClimaRepository implements ClimaRepository {
  static const _host = 'api.open-meteo.com';
  static const _limite = Duration(seconds: 10);

  @override
  Future<Clima> consultar({
    required double latitud,
    required double longitud,
  }) {
    return _obtener(latitud, longitud).timeout(_limite);
  }

  Future<Clima> _obtener(double latitud, double longitud) async {
    final uri = Uri.https(_host, '/v1/forecast', {
      'latitude': '$latitud',
      'longitude': '$longitud',
      'current': 'temperature_2m,wind_speed_10m',
      'wind_speed_unit': 'ms',
    });

    final cliente = HttpClient();
    try {
      final peticion = await cliente.getUrl(uri);
      final respuesta = await peticion.close();

      if (respuesta.statusCode != 200) {
        throw HttpException('Estado ${respuesta.statusCode}', uri: uri);
      }

      final cuerpo = await respuesta.transform(utf8.decoder).join();
      final json = jsonDecode(cuerpo) as Map<String, dynamic>;
      final actual = json['current'] as Map<String, dynamic>;

      return Clima(
        temperaturaC: (actual['temperature_2m'] as num).toDouble(),
        vientoMs: (actual['wind_speed_10m'] as num).toDouble(),
      );
    } finally {
      cliente.close();
    }
  }
}