import 'package:flutter/material.dart';

import '../../domain/usecases/gestionar_alerta.dart';

class AlertaCaidaPanel extends StatelessWidget {
  const AlertaCaidaPanel({super.key, required this.alerta});

  final GestionarAlerta alerta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return StreamBuilder<EstadoAlerta>(
      stream: alerta.estados,
      builder: (context, snapshot) {
        final estado = snapshot.data;
        if (estado == null || estado.fase == FaseAlerta.inactiva) {
          return const SizedBox.shrink();
        }

        final confirmada = estado.fase == FaseAlerta.confirmada;

        return Card(
          color: tema.colorScheme.errorContainer,
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Posible caída detectada',
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  confirmada
                      ? 'Enviando alerta al rescatista…'
                      : 'Responde en ${estado.segundosRestantes} s',
                  style: tema.textTheme.headlineSmall,
                ),
                if (!confirmada) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: alerta.estoyBien,
                    child: const Text('Estoy bien'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}