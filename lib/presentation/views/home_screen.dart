import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../scope/app_scope.dart';
import 'pessoa_list_screen.dart';
import 'ranking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _pessoasKey = GlobalKey<PessoaListScreenState>();
  final _rankingPessoalKey = GlobalKey<RankingScreenState>();
  final _rankingGlobalKey = GlobalKey<RankingScreenState>();

  static const _titulos = ['Pessoas', 'Ranking pessoal', 'Ranking global'];

  void _selecionar(int i) {
    setState(() => _index = i);
    switch (i) {
      case 0:
        _pessoasKey.currentState?.reload();
      case 1:
        _rankingPessoalKey.currentState?.reload();
      case 2:
        _rankingGlobalKey.currentState?.reload();
    }
  }

  Future<void> _confirmarLogout(BuildContext context) async {
    final auth = AppScope.of(context).authViewModel;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja encerrar a sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;
    final result = await auth.logoutCommand.execute();
    if (!context.mounted) return;
    if (result != null && result.isSuccess) {
      context.go('/login');
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Erro ao sair.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_index]),
        actions: [
          Watch((context) {
            final isDark = scope.themeViewModel.isDarkMode.value;
            return IconButton(
              tooltip: 'Alternar tema',
              icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
              onPressed: () => scope.themeViewModel.alternarTemaCommand.execute(!isDark),
            );
          }),
          IconButton(
            tooltip: 'Sobre o app',
            icon: const Icon(Icons.info_outline),
            onPressed: () => context.push('/about'),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmarLogout(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          PessoaListScreen(key: _pessoasKey),
          RankingScreen(key: _rankingPessoalKey, tipo: RankingTipo.pessoal),
          RankingScreen(key: _rankingGlobalKey, tipo: RankingTipo.global),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selecionar,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Pessoas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Meu ranking',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Global',
          ),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                final salvo = await context.push<bool>('/pessoas/new');
                if (salvo == true) await _pessoasKey.currentState?.reload();
              },
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Nova pessoa'),
            )
          : null,
    );
  }
}
