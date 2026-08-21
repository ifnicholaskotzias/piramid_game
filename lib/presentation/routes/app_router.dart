import 'package:go_router/go_router.dart';

import '../views/about_screen.dart';
import '../views/home_screen.dart';
import '../views/splash_screen.dart';
import '../views/student_detail_screen.dart';
import '../views/student_form_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/students/new',
        builder: (context, state) => const StudentFormScreen(),
      ),
      GoRoute(
        path: '/students/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return StudentDetailScreen(studentId: id);
        },
      ),
      GoRoute(
        path: '/students/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return StudentFormScreen(studentId: id);
        },
      ),
    ],
  );
}
