import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../data/services/geolocator_ubicacion_service.dart';
import '../../domain/entities/mensaje.dart';
import '../../domain/usecases/gestionar_alerta.dart';
import 'alerta_caida_panel.dart';
import 'chat_panel.dart';
import 'seguimiento_panel.dart';
import 'sensor_panel.dart';

class AndinistaPanel extends StatefulWidget {
  const AndinistaPanel({super.key});

  @override
  State<AndinistaPanel> createState() => _AndinistaPanelState();
}

class _AndinistaPanelState extends State<AndinistaPanel> {
  late final GestionarAlerta _alerta;

  @override
  void initState() {
    super.initState();
    final cliente = Supabase.instance.client;
    _alerta = GestionarAlerta(
      sesionId: Entorno.sesionId,
      eventos: SupabaseEventosRepository(cliente),
      mensajes: SupabaseMensajesRepository(cliente),
      ubicacion: GeolocatorUbicacionService(),
      alFallar: (error) => debugPrint('Error en la alerta: $error'),
    );
  }

  @override
  void dispose() {
    _alerta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 200, child: const SeguimientoPanel()),
        SizedBox(height: 300, child: SensorPanel(alerta: _alerta)),
        AlertaCaidaPanel(alerta: _alerta),
        Expanded(child: ChatPanel(emisor: Emisor.andinista)),
      ],
    );
  }
}