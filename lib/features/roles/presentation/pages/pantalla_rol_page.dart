import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../rescate/presentation/widgets/andinista_panel.dart';
import '../../../rescate/presentation/widgets/mapa_rescatista_panel.dart';
import '../../domain/entities/rol.dart';
import 'inicio_page.dart';

class PantallaRolPage extends StatelessWidget {
  final Rol rol;

  const PantallaRolPage({
    super.key,
    required this.rol,
  });

  void _cambiarRol(BuildContext context) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const InicioPage(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: rol == Rol.andinista
            ? AndinistaPanel(onCambiarRol: () => _cambiarRol(context))
            : MapaRescatistaPanel(onCambiarRol: () => _cambiarRol(context)),
      ),
    );
  }
}