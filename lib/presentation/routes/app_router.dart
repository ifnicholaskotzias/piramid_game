import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../views/about_screen.dart';
import '../views/avaliar_screen.dart';
import '../views/home_screen.dart';
import '../views/login_screen.dart';
import '../views/pessoa_detail_screen.dart';
import '../views/pessoa_form_screen.dart';
import '../views/register_screen.dart';
import '../views/splash_screen.dart';

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(AuthViewModel auth) {
    _stop = effect(() {
      auth.usuario.value;
      notifyListeners();
    });
  }

  late final void Function() _stop;

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static GoRouter create(AuthViewModel auth) {
    return GoRouter(
      initialLocation: splash,
      refreshListenable: _AuthRefreshListenable(auth),
      redirect: (context, state) {
        final location = state.matchedLocation;

        if (location == splash) return null;

        final autenticado = auth.autenticado;
        final rotaPublica = location == login || location == register;

        if (!autenticado && !rotaPublica) return login;
        if (autenticado && rotaPublica) return home;
        return null;
      },
      routes: [
        GoRoute(path: splash, builder: (context, state) => const SplashScreen()),
        GoRoute(path: login, builder: (context, state) => const LoginScreen()),
        GoRoute(path: register, builder: (context, state) => const RegisterScreen()),
        GoRoute(path: home, builder: (context, state) => const HomeScreen()),
        GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
        GoRoute(path: '/pessoas/new', builder: (context, state) => const PessoaFormScreen()),
        GoRoute(
          path: '/pessoas/:id',
          builder: (context, state) =>
              PessoaDetailScreen(pessoaId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/pessoas/:id/edit',
          builder: (context, state) =>
              PessoaFormScreen(pessoaId: state.pathParameters['id']),
        ),
        GoRoute(
          path: '/pessoas/:id/avaliar',
          builder: (context, state) => AvaliarScreen(pessoaId: state.pathParameters['id']!),
        ),
      ],
    );
  }
}
