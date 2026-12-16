import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/services/sensor_plus_aceleration.dart';
import '../../data/services/simulador_aceleracion.dart';
import '../../domain/entities/evento.dart';
import '../../domain/entities/lectura_aceleracion.dart';
import '../../domain/services/sensor_aceleration.dart';
import '../../domain/usecases/detectar_caida.dart';
import '../../domain/usecases/gestionar_alerta.dart';

class SensorPanel extends StatefulWidget {
  const SensorPanel({super.key, required this.alerta});

  final GestionarAlerta alerta;

  @override
  State<SensorPanel> createState() => _SensorPanelState();
}

class _SensorPanelState extends State<SensorPanel> {
  late final SensorAceleracion _real;
  late final SimuladorAceleracion _simulador;
  StreamSubscription<LecturaAceleracion>? _suscripcionDetector;
  bool _usarSimulador = false;
  double _magnitud = 9.8;

  @override
  void initState() {
    super.initState();
    _real = SensorsPlusAceleracion();
    _simulador = SimuladorAceleracionImpl();
    _conectarDetector();
  }

  @override
  void dispose() {
    _suscripcionDetector?.cancel();
    _simulador.detener();
    _real.detener();
    super.dispose();
  }

  SensorAceleracion get _sensorActivo => _usarSimulador ? _simulador : _real;

  /// Escucha la fuente activa y avisa a la alerta cuando se reconoce una caída.
  void _conectarDetector() {
    _suscripcionDetector?.cancel();
    final sensor = _sensorActivo;
    final detector = DetectorCaida();

    _suscripcionDetector = sensor.lecturas.listen((lectura) {
      if (detector.procesar(lectura)) {
        widget.alerta.posibleCaida(sensor.fuente);
      }
    });
  }

  void _cambiarFuente(bool usarSimulador) {
    setState(() => _usarSimulador = usarSimulador);
    _conectarDetector();
  }

  void _cambiarMagnitud(double valor) {
    setState(() => _magnitud = valor);
    _simulador.fijarMagnitud(valor);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Usar simulador'),
          value: _usarSimulador,
          onChanged: _cambiarFuente,
        ),
        Expanded(
          child: _LecturaView(
            key: ValueKey(_sensorActivo.fuente),
            sensor: _sensorActivo,
          ),
        ),
        _ControlesSimulador(
          activo: _usarSimulador,
          simulador: _simulador,
          magnitud: _magnitud,
          alCambiar: _cambiarMagnitud,
        ),
      ],
    );
  }
}

/// Muestra la lectura actual y la fuente. No sabe qué sensor se eligió.
class _LecturaView extends StatefulWidget {
  const _LecturaView({super.key, required this.sensor});

  final SensorAceleracion sensor;

  @override
  State<_LecturaView> createState() => _LecturaViewState();
}

class _LecturaViewState extends State<_LecturaView> {
  late final Stream<LecturaAceleracion> _flujo;

  @override
  void initState() {
    super.initState();
    _flujo = widget.sensor.lecturas;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esReal = widget.sensor.fuente == FuenteLectura.real;

    return StreamBuilder<LecturaAceleracion>(
      stream: _flujo,
      builder: (context, snapshot) {
        final lectura = snapshot.data;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Chip(
                avatar: Icon(
                  esReal ? Icons.sensors : Icons.science,
                  size: 18,
                ),
                label: Text(esReal ? 'LECTURA REAL' : 'LECTURA SIMULADA'),
              ),
              const SizedBox(height: 12),
              Text(
                lectura == null
                    ? 'Esperando lecturas…'
                    : '${lectura.magnitud.toStringAsFixed(2)} m/s²',
                style: tema.textTheme.headlineMedium,
              ),
              if (lectura != null)
                Text(
                  'x ${lectura.x.toStringAsFixed(2)}  '
                  'y ${lectura.y.toStringAsFixed(2)}  '
                  'z ${lectura.z.toStringAsFixed(2)}',
                  style: tema.textTheme.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ControlesSimulador extends StatelessWidget {
  const _ControlesSimulador({
    required this.activo,
    required this.simulador,
    required this.magnitud,
    required this.alCambiar,
  });

  final bool activo;
  final SimuladorAceleracion simulador;
  final double magnitud;
  final ValueChanged<double> alCambiar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Magnitud simulada: ${magnitud.toStringAsFixed(1)} m/s²'),
          Slider(
            min: 0,
            max: 40,
            value: magnitud,
            onChanged: activo ? alCambiar : null,
          ),
          FilledButton.icon(
            onPressed: activo ? () => simulador.simularCaida() : null,
            icon: const Icon(Icons.warning_amber),
            label: const Text('Simular caída'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}