import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/open_meteo_clima_repository.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../domain/entities/clima.dart';
import '../../domain/repositories/clima_repository.dart';
import '../../domain/repositories/rescate_repositories.dart';

class ClimaCard extends StatefulWidget {
  const ClimaCard({super.key});

  @override
  State<ClimaCard> createState() => _ClimaCardState();
}

class _ClimaCardState extends State<ClimaCard> {
  late final PosicionesRepository _posiciones;
  final ClimaRepository _clima = OpenMeteoClimaRepository();

  bool _cargando = true;
  bool _error = false;
  bool _sinPosicion = false;
  Clima? _datos;

  @override
  void initState() {
    super.initState();
    _posiciones = SupabasePosicionesRepository(Supabase.instance.client);
    _actualizar();
  }

  Future<void> _actualizar() async {
    try {
      final posiciones = await _posiciones.observar(Entorno.sesionId).first;
      if (!mounted) return;

      if (posiciones.isEmpty) {
        setState(() {
          _cargando = false;
          _error = false;
          _sinPosicion = true;
          _datos = null;
        });
        return;
      }

      final ultima = posiciones.last;
      final datos = await _clima.consultar(
        latitud: ultima.latitud,
        longitud: ultima.longitud,
      );
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = false;
        _sinPosicion = false;
        _datos = datos;
      });
    } catch (error) {
      debugPrint('Error al consultar el clima: $error');
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = true;
        _sinPosicion = false;
        _datos = null;
      });
    }
  }

  void _pedirActualizacion() {
    setState(() => _cargando = true);
    _actualizar();
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error) {
      return const Text('No se pudo obtener el clima');
    }
    if (_sinPosicion) {
      return const Text('Sin posición registrada');
    }
    final datos = _datos!;
    return Text(
      'Temperatura: ${datos.temperaturaC.toStringAsFixed(1)} °C · '
      'Viento: ${datos.vientoMs.toStringAsFixed(1)} m/s',
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Clima en la posición del andinista',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            _contenido(),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _cargando ? null : _pedirActualizacion,
              child: Text(_error ? 'Reintentar' : 'Actualizar'),
            ),
          ],
        ),
      ),
    );
  }
}