import 'package:geolocator/geolocator.dart';

import '../../domain/entities/posicion.dart';
import '../../domain/services/ubicacion_service.dart';

class GeolocatorUbicacionService implements UbicacionService {
  @override
  Future<ResultadoPermiso> pedirPermiso() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return ResultadoPermiso.servicioDesactivado;
    }

    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    return switch (permiso) {
      LocationPermission.always || LocationPermission.whileInUse =>
        ResultadoPermiso.concedido,
      LocationPermission.deniedForever => ResultadoPermiso.denegadoPermanente,
      _ => ResultadoPermiso.denegado,
    };
  }

  @override
  Future<Posicion> posicionActual(String sesionId) async {
    final lectura = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return Posicion(
      sesionId: sesionId,
      latitud: lectura.latitude,
      longitud: lectura.longitude,
    );
  }

  @override
  Future<void> abrirAjustes() => Geolocator.openAppSettings();
}