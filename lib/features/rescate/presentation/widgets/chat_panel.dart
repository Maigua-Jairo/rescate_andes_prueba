import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';

class _GuardChatItem {
  final String autor;
  final String texto;
  final String hora;
  final bool esPropio;

  const _GuardChatItem({
    required this.autor,
    required this.texto,
    required this.hora,
    required this.esPropio,
  });
}

class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key});

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_GuardChatItem> _mensajes = [
    const _GuardChatItem(
      autor: 'Patrulla Rescate B',
      texto: 'Ascendiendo desde Refugio José Ribas hacia Yanasacha.',
      hora: '16:28',
      esPropio: false,
    ),
    const _GuardChatItem(
      autor: 'Base Refugio CNT',
      texto: 'Enlace Starlink estable. Coordenadas de Andinista 1 fijadas.',
      hora: '16:31',
      esPropio: false,
    ),
    const _GuardChatItem(
      autor: 'Tú',
      texto: 'Recibido, avanzando por cresta norte con equipo térmico.',
      hora: '16:33',
      esPropio: true,
    ),
  ];

  static const List<String> _respuestasRapidas = [
    'En camino',
    'Coordenadas OK',
    'Solicitar apoyo',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _enviarMensaje([String? textoRapido]) {
    final contenido = (textoRapido ?? _messageController.text).trim();
    if (contenido.isEmpty) return;

    final now = TimeOfDay.now();
    final horaFormateada =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _mensajes.add(
        _GuardChatItem(
          autor: 'Tú',
          texto: contenido,
          hora: horaFormateada,
          esPropio: true,
        ),
      );
      if (textoRapido == null) {
        _messageController.clear();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomPaint(
        painter: const TopographicBackgroundPainter(),
        child: SafeArea(
          child: Column(
            children: [
              // Barra superior del Chat de Guardia
              _buildChatHeader(isCompact),

              // Banner fijo de alerta SOS activa
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 14 : 18,
                  vertical: 6,
                ),
                child: _buildSosPinnedBanner(isCompact),
              ),

              // Lista de mensajes del operativo
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 14 : 18,
                    vertical: 12,
                  ),
                  itemCount: _mensajes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildMessageBubble(_mensajes[index], isCompact);
                  },
                ),
              ),

              // Respuestas tácticas rápidas
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 14 : 18,
                  ),
                  itemCount: _respuestasRapidas.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _respuestasRapidas[index];
                    return GestureDetector(
                      onTap: () => _enviarMensaje(label),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.borderSubtle,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Barra inferior de redacción y envío
              _buildMessageInputBar(isCompact),
            ],
          ),
        ),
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
              painter: RescatistaIconPainter(color: AppColors.neonAmber),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHAT DE GUARDIA',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isCompact ? 14 : 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const Text(
                  'Cotopaxi • 4 activos',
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
                CircleAvatar(
                  radius: 3.5,
                  backgroundColor: Color(0xFF34D399),
                ),
                SizedBox(width: 6),
                Text(
                  'CNT • Starlink',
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

  Widget _buildSosPinnedBanner(bool isCompact) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.neonPink.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.neonPink, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonPink.withValues(alpha: 0.18),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active_outlined,
            color: AppColors.neonPink,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOS Activo: Andinista 1 •',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '-0.6838° S, 78.4372° W (4,850 m)',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: isCompact ? 11 : 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(_GuardChatItem item, bool isCompact) {
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Align(
      alignment: item.esPropio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: item.esPropio
              ? AppColors.neonPink.withValues(alpha: 0.14)
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.esPropio ? AppColors.neonPink : AppColors.borderSubtle,
            width: item.esPropio ? 1.3 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.autor,
              style: TextStyle(
                color: item.esPropio
                    ? AppColors.neonPink
                    : AppColors.neonAmber,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.texto,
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
                item.hora,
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
        12,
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
                  const Icon(
                    Icons.attach_file_rounded,
                    color: AppColors.textMuted,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.mic_none_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _enviarMensaje(),
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.brandGradient,
              ),
              child: const Icon(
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