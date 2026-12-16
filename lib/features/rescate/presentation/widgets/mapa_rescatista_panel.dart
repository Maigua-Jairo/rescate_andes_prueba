import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';
import 'chat_panel.dart';

class MapaRescatistaPanel extends StatefulWidget {
  final VoidCallback onCambiarRol;

  const MapaRescatistaPanel({
    super.key,
    required this.onCambiarRol,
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
        pageBuilder: (_, _, _) => const ChatPanel(),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _TacticalTopographicMapPainter(),
                ),
              ),
              Positioned(
                top: 44,
                left: isCompact ? 28 : 42,
                child: const _MapPinMarker(
                  label: 'Andinista 1\nAlerta SOS',
                  color: AppColors.neonPink,
                  icon: Icons.hiking_rounded,
                  isAlert: true,
                ),
              ),
              Positioned(
                top: 96,
                right: isCompact ? 24 : 36,
                child: const _MapPinMarker(
                  label: 'Patrulla Rescate B',
                  color: AppColors.neonAmber,
                  icon: Icons.health_and_safety_outlined,
                  isAlert: false,
                ),
              ),
              Positioned(
                bottom: _alertaVisible ? 210 : 96,
                right: isCompact ? 28 : 44,
                child: const _RefugeMarker(
                  nombre: 'Refugio\nJosé Ribas',
                  altitud: '(4,864m)',
                ),
              ),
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
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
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
                          'Ruta topográfica trazada hacia Sector Yanasacha (1.4 km)',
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

class _MapPinMarker extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final bool isAlert;

  const _MapPinMarker({
    required this.label,
    required this.color,
    required this.icon,
    required this.isAlert,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.22),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
            boxShadow: isAlert
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _RefugeMarker extends StatelessWidget {
  final String nombre;
  final String altitud;

  const _RefugeMarker({
    required this.nombre,
    required this.altitud,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.cabin_outlined,
          color: AppColors.neonAmber,
          size: 26,
        ),
        const SizedBox(height: 3),
        Text(
          '$nombre\n$altitud',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _TacticalTopographicMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final contourPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final summitCenter = Offset(size.width * 0.56, size.height * 0.34);
    for (int i = 1; i <= 14; i++) {
      final rx = i * 26.0;
      final ry = i * 19.0;
      final path = Path()
        ..moveTo(summitCenter.dx - rx, summitCenter.dy)
        ..cubicTo(
          summitCenter.dx - rx * 0.8,
          summitCenter.dy - ry * 1.15,
          summitCenter.dx + rx * 0.7,
          summitCenter.dy - ry * 0.95,
          summitCenter.dx + rx,
          summitCenter.dy + ry * 0.1,
        )
        ..cubicTo(
          summitCenter.dx + rx * 0.85,
          summitCenter.dy + ry * 1.1,
          summitCenter.dx - rx * 0.75,
          summitCenter.dy + ry * 0.9,
          summitCenter.dx - rx,
          summitCenter.dy,
        );
      canvas.drawPath(path, contourPaint);
    }

    final routeRect = Offset.zero & size;
    final routePaint = Paint()
      ..shader = AppColors.brandGradient.createShader(routeRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(size.width * 0.06, size.height * 0.54)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.58,
        size.width * 0.38,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.30,
        size.width * 0.76,
        size.height * 0.46,
      );
    canvas.drawPath(routePath, routePaint);

    final waypointPaint = Paint()
      ..color = AppColors.neonCoral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (final pt in [
      Offset(size.width * 0.41, size.height * 0.39),
      Offset(size.width * 0.51, size.height * 0.43),
    ]) {
      canvas.drawCircle(pt, 9, waypointPaint);
      canvas.drawCircle(pt, 2.5, waypointPaint..style = PaintingStyle.fill);
      waypointPaint.style = PaintingStyle.stroke;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}