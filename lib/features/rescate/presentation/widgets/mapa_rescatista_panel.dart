import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../domain/entities/posicion.dart';
import '../../domain/repositories/rescate_repositories.dart';

class MapaRescatistaPanel extends StatefulWidget {
  const MapaRescatistaPanel({super.key});

  @override
  State<MapaRescatistaPanel> createState() => _MapaRescatistaPanelState();
}

class _MapaRescatistaPanelState extends State<MapaRescatistaPanel> {
  late final PosicionesRepository _posiciones;

  @override
  void initState() {
    super.initState();
    _posiciones = SupabasePosicionesRepository(Supabase.instance.client);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Posicion>>(
      stream: _posiciones.observar(Entorno.sesionId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No se pudo cargar la posición.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final posiciones = snapshot.data!;
        if (posiciones.isEmpty) {
          return const Center(child: Text('Sin posición registrada'));
        }

        final ultima = posiciones.last;
        final punto = LatLng(ultima.latitud, ultima.longitud);

        return FlutterMap(
          options: MapOptions(initialCenter: punto, initialZoom: 15),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.rescate_andes',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: punto,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}