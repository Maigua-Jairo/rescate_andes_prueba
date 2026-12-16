import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/rol.dart';
import 'andes_graphics.dart';
import 'pantalla_rol_page.dart';

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  Rol _rolSeleccionado = Rol.andinista;

  void _ingresarAlOperativo() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaRolPage(rol: _rolSeleccionado),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    // Escalado proporcional seguro para pantallas compactas (360dp, ej. Redmi 9C)
    final isCompact = screenWidth <= 360;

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
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 18.0 : 24.0,
                        vertical: 16.0,
                      ),
                      child: Column(
                        children: [
                          // Barra superior de estado satelital
                          _buildSatelliteHeader(),

                          const Spacer(flex: 2),

                          // Logotipo montaña + antena neón
                          SizedBox(
                            width: isCompact ? 156 : 180,
                            height: isCompact ? 96 : 112,
                            child: const CustomPaint(
                              painter: MountainBeaconPainter(),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Título principal
                          Text(
                            'RESCATE ANDES',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: isCompact ? 26 : 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              height: 1.1,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Subtítulo
                          Text(
                            'MONITOREO Y AUXILIO EN MONTAÑA',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: isCompact ? 11.5 : 12.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.1,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Cápsula de volcanes monitoreados
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePill,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.borderSubtle,
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'Cotopaxi & Chimborazo',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          const Spacer(flex: 2),

                          // Etiqueta de selección de rol
                          const Text(
                            'Selecciona tu rol',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Tarjetas de selección de rol
                          Row(
                            children: [
                              Expanded(
                                child: _RoleSelectionCard(
                                  rol: Rol.andinista,
                                  isSelected:
                                      _rolSeleccionado == Rol.andinista,
                                  isCompact: isCompact,
                                  onTap: () {
                                    setState(() {
                                      _rolSeleccionado = Rol.andinista;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(width: isCompact ? 12 : 16),
                              Expanded(
                                child: _RoleSelectionCard(
                                  rol: Rol.rescatista,
                                  isSelected:
                                      _rolSeleccionado == Rol.rescatista,
                                  isCompact: isCompact,
                                  onTap: () {
                                    setState(() {
                                      _rolSeleccionado = Rol.rescatista;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          const Spacer(flex: 2),

                          // Botón principal CTA estático con degradado neón
                          _PrimaryOperativoButton(
                            onPressed: _ingresarAlOperativo,
                            isCompact: isCompact,
                          ),

                          const SizedBox(height: 18),

                          // Pie de página técnico
                          const Text(
                            'Conexión satelital activa • Refugios CNT + Starlink',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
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

  Widget _buildSatelliteHeader() {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: AppColors.neonAmber,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'CNT • Starlink',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _RoleSelectionCard extends StatelessWidget {
  final Rol rol;
  final bool isSelected;
  final bool isCompact;
  final VoidCallback onTap;

  const _RoleSelectionCard({
    required this.rol,
    required this.isSelected,
    required this.isCompact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAndinista = rol == Rol.andinista;
    final activeColor =
        isAndinista ? AppColors.neonPink : AppColors.neonAmber;
    final inactiveBorder = isAndinista
        ? AppColors.neonPink.withValues(alpha: 0.45)
        : AppColors.neonAmber.withValues(alpha: 0.45);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: isCompact ? 188 : 204,
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 10 : 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : inactiveBorder,
            width: isSelected ? 2.0 : 1.1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.24),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Indicador circular en esquina superior derecha cuando está seleccionado
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.55),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 6),
                SizedBox(
                  width: isCompact ? 62 : 70,
                  height: isCompact ? 62 : 70,
                  child: CustomPaint(
                    painter: isAndinista
                        ? AndinistaIconPainter(color: activeColor)
                        : RescatistaIconPainter(color: activeColor),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  rol.titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  rol.descripcion,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: isCompact ? 11 : 11.8,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryOperativoButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isCompact;

  const _PrimaryOperativoButton({
    required this.onPressed,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: isCompact ? 50 : 54,
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.neonPink.withValues(alpha: 0.30),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'INGRESAR AL OPERATIVO',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: isCompact ? 14 : 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}