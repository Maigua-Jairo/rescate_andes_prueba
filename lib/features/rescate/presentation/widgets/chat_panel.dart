import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/entorno.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/repositories/supabase_rescate_repositories.dart';
import '../../domain/entities/mensaje.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';

class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key, required this.emisor, this.embedded = false});

  final Emisor emisor;
  final bool embedded;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final SupabaseMensajesRepository _mensajesRepository;
  late final Stream<List<Mensaje>> _mensajesStream;
  bool _enviando = false;
  int _cantidadMensajes = 0;

  static const List<String> _respuestasRapidas = [
    'En camino',
    'Coordenadas OK',
    'Solicitar apoyo',
  ];

  @override
  void initState() {
    super.initState();
    _mensajesRepository = SupabaseMensajesRepository(Supabase.instance.client);
    _mensajesStream = _mensajesRepository.observar(Entorno.sesionId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _enviarMensaje([String? textoRapido]) async {
    final contenido = (textoRapido ?? _messageController.text).trim();
    if (contenido.isEmpty || _enviando) return;
    if (Entorno.sesionId.trim().isEmpty) {
      _mostrarError('El chat no está disponible: falta configurar SESION_ID.');
      return;
    }

    setState(() => _enviando = true);
    try {
      await _mensajesRepository.enviar(
        Mensaje(
          sesionId: Entorno.sesionId,
          emisor: widget.emisor,
          contenido: contenido,
        ),
      );
      if (!mounted) return;
      if (textoRapido == null) _messageController.clear();
    } catch (error) {
      if (mounted) _mostrarError('No se pudo enviar el mensaje: $error');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    final chatContent = Column(
      children: [
        _buildChatHeader(isCompact),
        Expanded(
          child: Entorno.sesionId.trim().isEmpty
              ? const Center(
                  child: Text(
                    'Configura SESION_ID para usar el chat.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : StreamBuilder<List<Mensaje>>(
                  stream: _mensajesStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'No se pudieron cargar los mensajes. Revisa la conexión.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final mensajes = snapshot.data!;
                    if (mensajes.length != _cantidadMensajes) {
                      _cantidadMensajes = mensajes.length;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(
                            _scrollController.position.maxScrollExtent,
                          );
                        }
                      });
                    }
                    if (mensajes.isEmpty) {
                      return const Center(
                        child: Text(
                          'Aún no hay mensajes. Inicia la conversación.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 12 : 16,
                        vertical: 12,
                      ),
                      itemCount: mensajes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _buildMessageBubble(mensajes[index], isCompact),
                    );
                  },
                ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16),
            itemCount: _respuestasRapidas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final label = _respuestasRapidas[index];
              return ActionChip(
                label: Text(label),
                onPressed: _enviando ? null : () => _enviarMensaje(label),
                backgroundColor: AppColors.surfaceCard,
                side: const BorderSide(color: AppColors.borderSubtle),
                labelStyle: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                padding: EdgeInsets.zero,
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildMessageInputBar(isCompact),
      ],
    );

    if (widget.embedded) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: chatContent,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomPaint(
        painter: const TopographicBackgroundPainter(),
        child: SafeArea(child: chatContent),
      ),
    );
  }

  Widget _buildChatHeader(bool isCompact) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: 10,
      ),
      child: Row(
        children: [
          if (!widget.embedded)
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          const SizedBox(
            width: 30,
            height: 30,
            child: CustomPaint(
              painter: RescatistaIconPainter(color: AppColors.neonPink),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHAT DEL OPERATIVO',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isCompact ? 14 : 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const Text(
                  'Mensajes en tiempo real',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF132E2A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF34D399).withValues(alpha: 0.5),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF34D399)),
                SizedBox(width: 6),
                Text(
                  'EN VIVO',
                  style: TextStyle(
                    color: Color(0xFF34D399),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Mensaje item, bool isCompact) {
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;
    final esPropio = item.emisor == widget.emisor;
    final autor = switch (item.emisor) {
      Emisor.andinista => 'Andinista',
      Emisor.rescatista => 'Rescatista',
      Emisor.sistema => 'Sistema',
    };
    final creadoEn = item.creadoEn?.toLocal();
    final hora = creadoEn == null
        ? ''
        : '${creadoEn.hour.toString().padLeft(2, '0')}:'
              '${creadoEn.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: esPropio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: esPropio
              ? AppColors.neonPink.withValues(alpha: 0.14)
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: esPropio ? AppColors.neonPink : AppColors.borderSubtle,
            width: esPropio ? 1.3 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              autor,
              style: TextStyle(
                color: esPropio ? AppColors.neonPink : AppColors.neonAmber,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.contenido,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                height: 1.32,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                hora,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInputBar(bool isCompact) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 14 : 18,
        0,
        isCompact ? 14 : 18,
        widget.embedded ? 8 : 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderSubtle, width: 1.1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      enabled: !_enviando,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Mensaje al equipo...',
                        hintStyle: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onSubmitted: (_) => _enviarMensaje(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _enviando ? null : () => _enviarMensaje(),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _enviando ? null : AppColors.brandGradient,
                color: _enviando ? AppColors.borderSubtle : null,
              ),
              child: _enviando
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
