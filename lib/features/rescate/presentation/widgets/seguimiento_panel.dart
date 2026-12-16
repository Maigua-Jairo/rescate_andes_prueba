import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../data/services/geolocator_ubicacion_service.dart';
import '../../domain/services/ubicacion_service.dart';
import '../../domain/usecases/seguir_posicion.dart';

class SeguimientoPanel extends StatefulWidget {
  const SeguimientoPanel({super.key});

  @override
  State<SeguimientoPanel> createState() => _SeguimientoPanelState();
}

class _SeguimientoPanelState extends State<SeguimientoPanel> {
  late final UbicacionService _ubicacion;
  late final SeguirPosicion _seguimiento;
  ResultadoPermiso? _resultado;

  @override
  void initState() {
    super.initState();
    _ubicacion = GeolocatorUbicacionService();
    _seguimiento = SeguirPosicion(
      ubicacion: _ubicacion,
      posiciones: SupabasePosicionesRepository(Supabase.instance.client),
      sesionId: Entorno.sesionId,
      alFallar: (error) => debugPrint('Error al guardar la posición: $error'),
    );
    _iniciar();
  }

  Future<void> _iniciar() async {
    setState(() => _resultado = null);
    final resultado = await _seguimiento.iniciar();
    if (mounted) setState(() => _resultado = resultado);
  }

  @override
  void dispose() {
    _seguimiento.detener();
    super.dispose();
  }

  String _mensaje(ResultadoPermiso resultado) => switch (resultado) {
        ResultadoPermiso.denegado =>
          'Necesitamos tu ubicación para que el rescatista vea tu posición en el mapa. Concédela para continuar.',
        ResultadoPermiso.denegadoPermanente =>
          'Desactivaste el permiso de ubicación. Para compartir tu posición, habilítalo en los ajustes de la aplicación.',
        ResultadoPermiso.servicioDesactivado =>
          'Activa el GPS de tu teléfono para compartir tu posición.',
        ResultadoPermiso.concedido => '',
      };

  @override
  Widget build(BuildContext context) {
    final resultado = _resultado;

    if (resultado == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (resultado == ResultadoPermiso.concedido) {
      return const Center(
        child: Text('Compartiendo tu posición cada 15 segundos'),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, size: 48),
            const SizedBox(height: 16),
            Text(_mensaje(resultado), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: _iniciar, child: const Text('Reintentar')),
            if (resultado == ResultadoPermiso.denegadoPermanente) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: _ubicacion.abrirAjustes,
                child: const Text('Abrir ajustes'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}