import 'package:flutter/material.dart';
import '../../../rescate/domain/entities/mensaje.dart';
import '../../../rescate/presentation/widgets/andinista_panel.dart';
import '../../../rescate/presentation/widgets/aviso_alerta_rescatista.dart';
import '../../../rescate/presentation/widgets/chat_panel.dart';
import '../../../rescate/presentation/widgets/clima_card.dart';
import '../../../rescate/presentation/widgets/mapa_rescatista_panel.dart';
import '../../domain/entities/rol.dart';

class PantallaRolPage extends StatelessWidget {
  const PantallaRolPage({super.key, required this.rol});

  final Rol rol;

  String get _titulo => switch (rol) {
        Rol.andinista => 'Andinista',
        Rol.rescatista => 'Rescatista',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulo),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).popUntil((ruta) => ruta.isFirst),
            child: const Text('Salir'),
          ),
        ],
      ),
      body: switch (rol) {
        Rol.andinista => const AndinistaPanel(),
        Rol.rescatista => const Column(
            children: [
              AvisoAlertaRescatista(),
              Expanded(flex: 2, child: MapaRescatistaPanel()),
              ClimaCard(),
              Expanded(flex: 3, child: ChatPanel(emisor: Emisor.rescatista)),
            ],
          ),
      },
    );
  }
}