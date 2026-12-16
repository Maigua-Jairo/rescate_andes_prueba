import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../domain/entities/mensaje.dart';
import '../../domain/repositories/rescate_repositories.dart';

class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key, required this.emisor});

  final Emisor emisor;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  late final MensajesRepository _mensajes;
  late final Stream<List<Mensaje>> _flujo;
  final _controlador = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mensajes = SupabaseMensajesRepository(Supabase.instance.client);
    _flujo = _mensajes.observar(Entorno.sesionId);
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _controlador.text.trim();
    if (texto.isEmpty) return;

    _controlador.clear();
    try {
      await _mensajes.enviar(
        Mensaje(
          sesionId: Entorno.sesionId,
          emisor: widget.emisor,
          contenido: texto,
        ),
      );
    } catch (error) {
      debugPrint('Error al enviar el mensaje: $error');
      if (!mounted) return;
      _controlador.text = texto;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo enviar el mensaje')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<Mensaje>>(
            stream: _flujo,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('No se pudo cargar el chat.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final mensajes = snapshot.data!;
              if (mensajes.isEmpty) {
                return const Center(child: Text('Aún no hay mensajes'));
              }

              // reverse: true muestra el más reciente abajo sin desplazarse.
              final invertidos = mensajes.reversed.toList();
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(12),
                itemCount: invertidos.length,
                itemBuilder: (context, indice) {
                  final mensaje = invertidos[indice];
                  return _BurbujaMensaje(
                    mensaje: mensaje,
                    propio: mensaje.emisor == widget.emisor,
                  );
                },
              );
            },
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controlador,
                  onSubmitted: (_) => _enviar(),
                  decoration: const InputDecoration(
                    hintText: 'Escribe un mensaje',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _enviar,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BurbujaMensaje extends StatelessWidget {
  const _BurbujaMensaje({required this.mensaje, required this.propio});

  final Mensaje mensaje;
  final bool propio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    if (mensaje.emisor == Emisor.sistema) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: tema.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    mensaje.contenido,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: propio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: propio
              ? tema.colorScheme.primary
              : tema.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          mensaje.contenido,
          style: TextStyle(
            color: propio
                ? tema.colorScheme.onPrimary
                : tema.colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}