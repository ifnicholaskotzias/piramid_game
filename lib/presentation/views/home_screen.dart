import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../scope/app_scope.dart';
import 'ranking_screen.dart';
import 'student_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _studentListKey = GlobalKey<StudentListScreenState>();
  final _rankingKey = GlobalKey<RankingScreenState>();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final pages = [
      StudentListScreen(
        key: _studentListKey,
        facade: scope.facade,
        onStudentChanged: () => _rankingKey.currentState?.reload(),
      ),
      RankingScreen(key: _rankingKey, facade: scope.facade),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PiramidGame IFPR'),
        actions: [
          Watch((context) {
            final isDark = scope.themeViewModel.isDarkMode.value;
            return IconButton(
              tooltip: 'Alternar tema',
              icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
              onPressed: () =>
                  scope.themeViewModel.toggleThemeCommand.execute(!isDark),
            );
          }),
          IconButton(
            tooltip: 'Sobre o app',
            icon: const Icon(Icons.info_outline),
            onPressed: () => context.push('/about'),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Alunos',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Ranking',
          ),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await context.push<bool>('/students/new');
                if (saved == true) {
                  await _studentListKey.currentState?.reload();
                  await _rankingKey.currentState?.reload();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Novo aluno'),
            )
          : null,
    );
  }
}
