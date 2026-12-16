import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';

class SinConexionSatelitalPanel extends StatefulWidget {
  final VoidCallback onReintentarConexion;
  final VoidCallback onGuardarOffline;

  const SinConexionSatelitalPanel({
    super.key,
    required this.onReintentarConexion,
    required this.onGuardarOffline,
  });

  @override
  State<SinConexionSatelitalPanel> createState() =>
      _SinConexionSatelitalPanelState();
}

class _SinConexionSatelitalPanelState extends State<SinConexionSatelitalPanel> {
  int _intentos = 3;
  final int _maxIntentos = 5;
  int _alertasPendientes = 1;

  void _manejarReintento() {
    setState(() {
      if (_intentos < _maxIntentos) {
        _intentos++;
      } else {
        _intentos = 1;
      }
    });
    widget.onReintentarConexion();
  }

  void _manejarGuardadoOffline() {
    setState(() {
      _alertasPendientes++;
    });
    widget.onGuardarOffline();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.surfaceCard,
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Alerta cifrada en cola local. Se enviará al detectar señal Starlink.',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width <= 360;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomPaint(
        painter: const TopographicBackgroundPainter(),
        child: SafeArea(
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
                          // Encabezado superior con estado de desconexión
                          _buildOfflineHeader(isCompact),

                          const Spacer(),

                          // Tarjeta central de error de enlace satelital
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 18 : 22,
                              vertical: isCompact ? 24 : 28,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.borderSubtle,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Ícono triangular de advertencia neón
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: AppColors.neonPink
                                        .withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.neonPink
                                            .withValues(alpha: 0.28),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.warning_amber_rounded,
                                    color: AppColors.neonPink,
                                    size: 38,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                Text(
                                  'SIN CONEXIÓN\nSATELITAL',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.neonPink,
                                    fontSize: isCompact ? 21 : 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    height: 1.15,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  'No se pudo enlazar con CNT • Starlink.\nLas alertas se guardarán en cola local\nhasta recuperar señal.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: isCompact ? 12.5 : 13.5,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Métricas de diagnóstico de antena
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildDiagnosticStat(
                                      label: 'Estado de antena:',
                                      value: 'Desconectado',
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: AppColors.textMuted,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    _buildDiagnosticStat(
                                      label: 'Intentos:',
                                      value: '$_intentos/$_maxIntentos',
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 22),

                                // Botón primario: REINTENTAR CONEXIÓN
                                GestureDetector(
                                  onTap: _manejarReintento,
                                  child: Container(
                                    width: double.infinity,
                                    height: isCompact ? 46 : 50,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradient,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.neonPink
                                              .withValues(alpha: 0.28),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.refresh_rounded,
                                          color: AppColors.textPrimary,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'REINTENTAR CONEXIÓN',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: isCompact ? 13 : 14,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // Botón secundario: GUARDAR ALERTA OFFLINE
                                GestureDetector(
                                  onTap: _manejarGuardadoOffline,
                                  child: Container(
                                    width: double.infinity,
                                    height: isCompact ? 44 : 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.neonPink
                                            .withValues(alpha: 0.55),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.download_rounded,
                                          color: AppColors.neonPink,
                                          size: 19,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'GUARDAR ALERTA OFFLINE',
                                          style: TextStyle(
                                            color: AppColors.neonPink,
                                            fontSize: isCompact ? 12.5 : 13.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // Pie de estado de cola local
                          Text(
                            'Cola local: $_alertasPendientes${_alertasPendientes == 1 ? 'alerta pendiente' : 'alertas pendientes'}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineHeader(bool isCompact) {
    return Row(
      children: [
        const SizedBox(
          width: 34,
          height: 22,
          child: CustomPaint(painter: MountainBeaconPainter()),
        ),
        const SizedBox(width: 8),
        Text(
          'RESCATE\nANDES',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: isCompact ? 13 : 14,
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: 0.6,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.neonPink.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.neonPink.withValues(alpha: 0.7),
              width: 1.1,
            ),
          ),
          child: const Text(
            'Sin señal • Reintentando',
            style: TextStyle(
              color: AppColors.neonPink,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiagnosticStat({
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}