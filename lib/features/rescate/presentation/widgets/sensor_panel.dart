import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../roles/presentation/pages/andes_graphics.dart';

class PrecisionGpsInsuficientePanel extends StatefulWidget {
  final VoidCallback onRecalibrarSensores;
  final VoidCallback onContinuarConGpsEstimado;

  const PrecisionGpsInsuficientePanel({
    super.key,
    required this.onRecalibrarSensores,
    required this.onContinuarConGpsEstimado,
  });

  @override
  State<PrecisionGpsInsuficientePanel> createState() =>
      _PrecisionGpsInsuficientePanelState();
}

class _PrecisionGpsInsuficientePanelState
    extends State<PrecisionGpsInsuficientePanel> {
  int _precisionActualMetros = 124;
  int _satelitesVisibles = 2;

  void _recalibrar() {
    setState(() {
      _precisionActualMetros = 68;
      _satelitesVisibles = 4;
    });
    widget.onRecalibrarSensores();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.surfaceCard,
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Brújula y barómetro recalibrados. Buscando constelación GNSS...',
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
                          // Encabezado superior con badge de advertencia ámbar
                          _buildWeakGpsHeader(isCompact),

                          const Spacer(),

                          // Tarjeta modal de error de precisión GPS
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 18 : 22,
                              vertical: isCompact ? 24 : 28,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard.withValues(alpha: 0.96),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.neonAmber,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.neonAmber
                                      .withValues(alpha: 0.22),
                                  blurRadius: 22,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Ícono de satélite bloqueado en ámbar neón
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: AppColors.neonAmber
                                        .withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.satellite_alt_rounded,
                                    color: AppColors.neonAmber,
                                    size: 36,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                Text(
                                  'PRECISIÓN GPS\nINSUFICIENTE',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.neonAmber,
                                    fontSize: isCompact ? 21 : 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    height: 1.15,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  'Señal bloqueada por relieve de montaña\n(Error ±120 m). Muévete a un área\ndespejada para fijar coordenadas.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: isCompact ? 12.5 : 13.5,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Métricas de precisión actual y satélites
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildGpsStat(
                                      title: 'Precisión actual: ±$_precisionActualMetros m',
                                      subtitle: '(Requerido: <15 m)',
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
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
                                    _buildGpsStat(
                                      title: 'Satélites:',
                                      subtitle: '$_satelitesVisibles visibles',
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 22),

                                // Botón primario: RECALIBRAR SENSORES
                                GestureDetector(
                                  onTap: _recalibrar,
                                  child: Container(
                                    width: double.infinity,
                                    height: isCompact ? 46 : 50,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.neonOrange,
                                          AppColors.neonAmber,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.neonAmber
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
                                          Icons.explore_outlined,
                                          color: AppColors.textPrimary,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'RECALIBRAR SENSORES',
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

                                // Botón secundario: CONTINUAR CON GPS ESTIMADO
                                GestureDetector(
                                  onTap: widget.onContinuarConGpsEstimado,
                                  child: Container(
                                    width: double.infinity,
                                    height: isCompact ? 44 : 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.neonAmber
                                            .withValues(alpha: 0.55),
                                        width: 1.2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'CONTINUAR CON GPS ESTIMADO',
                                      style: TextStyle(
                                        color: AppColors.neonAmber,
                                        fontSize: isCompact ? 12 : 13,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // Pie de modo degradado
                          const Text(
                            'Modo degradado activo • Operativo Cotopaxi',
                            textAlign: TextAlign.center,
                            style: TextStyle(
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

  Widget _buildWeakGpsHeader(bool isCompact) {
    return Row(
      children: [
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
                'GUARDIA RESCATE',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: isCompact ? 14 : 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const Text(
                'Operativo Cotopaxi & Chimborazo',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.neonAmber.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.neonAmber.withValues(alpha: 0.75),
              width: 1.1,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.neonAmber,
                size: 14,
              ),
              SizedBox(width: 4),
              Text(
                'GPS Débil',
                style: TextStyle(
                  color: AppColors.neonAmber,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGpsStat({
    required String title,
    required String subtitle,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}