import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/mensaje.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';
import 'chat_panel.dart';

class AndinistaPanel extends StatefulWidget {
  final VoidCallback onCambiarRol;

  const AndinistaPanel({super.key, required this.onCambiarRol});

  @override
  State<AndinistaPanel> createState() => _AndinistaPanelState();
}

class _AndinistaPanelState extends State<AndinistaPanel> {
  bool _deteccionCaidaActiva = true;
  bool _alertaEnviada = false;

  void _activarAlertaSos() {
    setState(() {
      _alertaEnviada = !_alertaEnviada;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceCard,
        behavior: SnackBarBehavior.floating,
        content: Text(
          _alertaEnviada
              ? 'ALERTA SOS enviada por enlace satelital CNT • Starlink'
              : 'Alerta SOS cancelada',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }

  void _enviarUbicacionActual() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.surfaceCard,
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Coordenadas (-0.6838° S, 78.4372° W) enviadas a Guardia Rescate',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    return CustomPaint(
      painter: const TopographicBackgroundPainter(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 16.0 : 22.0,
                    vertical: 14.0,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(isCompact),
                      const SizedBox(height: 18),
                      _buildTelemetryCard(isCompact),
                      const Spacer(),
                      _buildSosButton(isCompact),
                      const SizedBox(height: 12),
                      Text(
                        _alertaEnviada
                            ? 'Señal de emergencia transmitiendo'
                            : 'Presione por 3 segundos',
                        style: TextStyle(
                          color: _alertaEnviada
                              ? AppColors.neonPink
                              : AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      _buildFallDetectionCard(isCompact),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _enviarUbicacionActual,
                        child: Container(
                          width: double.infinity,
                          height: isCompact ? 48 : 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.neonPink.withValues(
                                  alpha: 0.28,
                                ),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'ENVIAR UBICACIÓN ACTUAL',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: isCompact ? 13.5 : 14.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.textPrimary,
                                size: 19,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: isCompact ? 390 : 410,
                        child: const ChatPanel(
                          emisor: Emisor.andinista,
                          embedded: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Conexión satelital activa • Refugios CNT + Starlink',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isCompact) {
    return Row(
      children: [
        const SizedBox(
          width: 34,
          height: 22,
          child: CustomPaint(painter: MountainBeaconPainter()),
        ),
        const SizedBox(width: 8),
        Text(
          'RESCATE ANDES',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: isCompact ? 14.5 : 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: widget.onCambiarRol,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.neonPink.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.neonPink.withValues(alpha: 0.7),
                width: 1.1,
              ),
            ),
            child: const Text(
              'Andinista',
              style: TextStyle(
                color: AppColors.neonPink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTelemetryCard(bool isCompact) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 18,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.1),
      ),
      child: Column(
        children: [
          Text(
            '-0.6838° S, 78.4372° W',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isCompact ? 18 : 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '4,850 m • Volcán Cotopaxi',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTelemetryBadge(
                icon: Icons.my_location_rounded,
                label: 'GPS Activo',
                accent: AppColors.neonPink,
              ),
              const SizedBox(width: 10),
              _buildTelemetryBadge(
                icon: Icons.terrain_rounded,
                label: 'Altitud Barom.',
                accent: AppColors.neonAmber,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryBadge({
    required IconData icon,
    required String label,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSosButton(bool isCompact) {
    final outerSize = isCompact ? 176.0 : 196.0;
    final middleSize = isCompact ? 150.0 : 168.0;
    final innerSize = isCompact ? 126.0 : 142.0;

    return GestureDetector(
      onLongPress: _activarAlertaSos,
      onTap: _activarAlertaSos,
      child: Container(
        width: outerSize,
        height: outerSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.neonPink.withValues(alpha: 0.22),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.neonPink.withValues(alpha: 0.25),
              blurRadius: 28,
              spreadRadius: 2,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Container(
          width: middleSize,
          height: middleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.neonCoral.withValues(alpha: 0.55),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: innerSize,
            height: innerSize,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  AppColors.neonMagenta,
                  AppColors.neonPink,
                  AppColors.neonAmber,
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.sensors_rounded,
                  color: AppColors.textPrimary,
                  size: 28,
                ),
                const SizedBox(height: 4),
                const Text(
                  'ALERTA',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  'SOS',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isCompact ? 26 : 30,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallDetectionCard(bool isCompact) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _deteccionCaidaActiva = !_deteccionCaidaActiva;
        });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 14 : 18,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _deteccionCaidaActiva
                ? AppColors.borderSubtle
                : AppColors.neonPink.withValues(alpha: 0.4),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: _deteccionCaidaActiva
                    ? const Color(0xFF34D399)
                    : AppColors.textMuted,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _deteccionCaidaActiva
                    ? 'Detección de caída activa'
                    : 'Detección de caída pausada',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.personal_injury_outlined,
              color: _deteccionCaidaActiva
                  ? AppColors.neonPink
                  : AppColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
