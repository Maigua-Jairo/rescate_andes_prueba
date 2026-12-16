import 'package:flutter/material.dart';
import '../../domain/entities/rol.dart';
import 'pantalla_rol_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  void _entrarComo(BuildContext context, Rol rol) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PantallaRolPage(rol: rol)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Rescate Andes',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 48),
              FilledButton(
                onPressed: () => _entrarComo(context, Rol.andinista),
                child: const Text('Entrar como andinista'),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => _entrarComo(context, Rol.rescatista),
                child: const Text('Entrar como rescatista'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}