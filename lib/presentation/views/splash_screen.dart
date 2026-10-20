import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../scope/app_scope.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _iniciar();
    }
  }

  Future<void> _iniciar() async {
    final auth = AppScope.of(context).authViewModel;

    await Future.wait<Object?>([
      auth.verificarAutenticacaoCommand.execute(),
      Future<void>.delayed(const Duration(milliseconds: 1500)),
    ]);

    if (!mounted) return;
    context.go(auth.autenticado ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events_rounded, size: 96, color: theme.colorScheme.onPrimary),
              const SizedBox(height: 24),
              Text(
                'PiramidGame IFPR-Pgua',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'IFPR – Campus Paranaguá',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Descubra quem domina o Nível Lenda do campus.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onPrimary.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: theme.colorScheme.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
