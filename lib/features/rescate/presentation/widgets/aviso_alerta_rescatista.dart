import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../domain/entities/evento.dart';

class AvisoAlertaRescatista extends StatefulWidget {
  const AvisoAlertaRescatista({super.key});

  @override
  State<AvisoAlertaRescatista> createState() => _AvisoAlertaRescatistaState();
}

class _AvisoAlertaRescatistaState extends State<AvisoAlertaRescatista> {
  late final SupabaseEventosRepository _eventos;
  StreamSubscription<List<Evento>>? _suscripcion;
  bool _primeraCarga = true;
  int _alertasConocidas = 0;
  bool _mostrarAviso = false;

  @override
  void initState() {
    super.initState();
    _eventos = SupabaseEventosRepository(Supabase.instance.client);
    _suscripcion = _eventos.observar(Entorno.sesionId).listen(_procesar);
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }

  void _procesar(List<Evento> eventos) {
    if (!mounted) return;

    final cantidad = eventos
        .where((e) => e.tipo == TipoEvento.alertaConfirmada)
        .length;

    if (_primeraCarga) {
      _primeraCarga = false;
      _alertasConocidas = cantidad;
      return;
    }

    if (cantidad > _alertasConocidas) {
      setState(() => _mostrarAviso = true);
    }
    _alertasConocidas = cantidad;
  }

  @override
  Widget build(BuildContext context) {
    if (!_mostrarAviso) return const SizedBox.shrink();

    final tema = Theme.of(context);
    return Card(
      color: tema.colorScheme.errorContainer,
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: const Icon(Icons.warning_amber),
        title: const Text('Alerta de posible caída confirmada'),
        subtitle: const Text('Revisa el mapa y el chat.'),
        trailing: TextButton(
          onPressed: () => setState(() => _mostrarAviso = false),
          child: const Text('Cerrar'),
        ),
      ),
    );
  }
}