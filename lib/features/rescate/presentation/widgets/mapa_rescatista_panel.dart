import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/mensaje.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';
import 'chat_panel.dart';

class MapaRescatistaPanel extends StatefulWidget {
  final VoidCallback onCambiarRol;

  /// Widget opcional para inyectar tu mapa original (ej. FlutterMap / GoogleMap)
  /// sin modificar su configuración ni diseño interno.
  final Widget? mapaOriginal;

  const MapaRescatistaPanel({
    super.key,
    required this.onCambiarRol,
    this.mapaOriginal,
  });

  @override
  State<MapaRescatistaPanel> createState() => _MapaRescatistaPanelState();
}

class _MapaRescatistaPanelState extends State<MapaRescatistaPanel> {
  bool _alertaVisible = true;

  void _abrirChatGuardia() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const ChatPanel(emisor: Emisor.rescatista),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    return Column(
      children: [
        // Encabezado superior Guardia Rescate
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 18,
            vertical: 12,
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: widget.onCambiarRol,
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: CustomPaint(
                    painter: RescatistaIconPainter(color: AppColors.neonAmber),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GUARDIA RESCATE',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: isCompact ? 14.5 : 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const Text(
                      'Operativo Cotopaxi & Chimborazo',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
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
        ),

        // Área del mapa original intacto + tarjetas tácticas superpuestas
        Expanded(
          child: Stack(
            children: [
              // Aquí se renderiza tu mapa original sin alteraciones
              Positioned.fill(
                child:
                    widget.mapaOriginal ??
                    Container(
                      color: AppColors.background,
                      alignment: Alignment.center,
                      child: const Text(
                        'Vista de Mapa Original',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
              ),

              // Tarjetas inferiores superpuestas (Alerta recibida + Chat de Guardia)
              Positioned(
                left: isCompact ? 14 : 18,
                right: isCompact ? 14 : 18,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_alertaVisible) ...[
                      _buildIncomingAlertCard(isCompact),
                      const SizedBox(height: 10),
                    ],
                    _buildGuardChatPreview(isCompact),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIncomingAlertCard(bool isCompact) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neonPink, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonPink.withValues(alpha: 0.22),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.neonPink,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Alerta recibida • Sector Yanasacha',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isCompact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _alertaVisible = false),
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(left: 28, top: 2, bottom: 10),
            child: Text(
              'Distancia: 1.4 km • Andinista en peligro',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _abrirChatGuardia,
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.reply_rounded,
                          color: AppColors.neonCoral,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Responder',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppColors.surfaceCard,
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          'Ruta trazada hacia Sector Yanasacha (1.4 km)',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.neonPink.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.neonPink.withValues(alpha: 0.7),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.near_me_outlined,
                          color: AppColors.neonCoral,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Navegar',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuardChatPreview(bool isCompact) {
    return GestureDetector(
      onTap: _abrirChatGuardia,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 14,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1.1),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chat de Guardia • 4 activos',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Equipo Alfa en camino hacia Yanasacha...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: isCompact ? 11.5 : 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
