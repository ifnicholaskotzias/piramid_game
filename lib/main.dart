import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import 'app/app_container.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/scope/app_scope.dart';
import 'presentation/scope/view_model_factory.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Ponto de composição: aqui são escolhidas as implementações concretas
  // (Firestore, Firebase Auth, SharedPreferences).
  final container = AppContainer.firebase();

  final authViewModel = AuthViewModel(container.authFacade);
  final themeViewModel = ThemeViewModel(container.temaFacade);
  await themeViewModel.carregarTemaCommand.execute();

  final viewModels = ViewModelFactory(
    authFacade: container.authFacade,
    pessoaFacade: container.pessoaFacade,
    avaliacaoFacade: container.avaliacaoFacade,
    rankingFacade: container.rankingFacade,
  );

  runApp(
    PiramidGameApp(
      authViewModel: authViewModel,
      themeViewModel: themeViewModel,
      viewModels: viewModels,
    ),
  );
}

class PiramidGameApp extends StatefulWidget {
  const PiramidGameApp({
    super.key,
    required this.authViewModel,
    required this.themeViewModel,
    required this.viewModels,
  });

  final AuthViewModel authViewModel;
  final ThemeViewModel themeViewModel;
  final ViewModelFactory viewModels;

  @override
  State<PiramidGameApp> createState() => _PiramidGameAppState();
}

class _PiramidGameAppState extends State<PiramidGameApp> {
  late final GoRouter _router = AppRouter.create(widget.authViewModel);

  @override
  void dispose() {
    _router.dispose();
    widget.authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      authViewModel: widget.authViewModel,
      themeViewModel: widget.themeViewModel,
      viewModels: widget.viewModels,
      child: Watch((context) {
        return MaterialApp.router(
          title: 'PiramidGame IFPR-Pgua',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.themeViewModel.themeMode,
          routerConfig: _router,
        );
      }),
    );
  }
}
