import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/command/command.dart';
import '../../domain/entities/ranking_entry.dart';
import '../scope/app_scope.dart';
import '../viewmodels/ranking_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/ranking_tile.dart';

enum RankingTipo { pessoal, global }

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key, required this.tipo});

  final RankingTipo tipo;

  @override
  State<RankingScreen> createState() => RankingScreenState();
}

class RankingScreenState extends State<RankingScreen> {
  late final RankingViewModel _viewModel;
  bool _initialized = false;

  bool get _pessoal => widget.tipo == RankingTipo.pessoal;

  Command0<List<RankingEntry>> get _command => _pessoal
      ? _viewModel.carregarRankingPessoalCommand
      : _viewModel.carregarRankingGlobalCommand;

  Signal<List<RankingEntry>> get _ranking =>
      _pessoal ? _viewModel.rankingPessoal : _viewModel.rankingGlobal;

  Future<void> reload() async {
    if (!_initialized) return;
    await _command.execute();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = AppScope.of(context).viewModels.ranking();
      _initialized = true;
      reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: reload,
      child: Watch((context) {
        final carregando = _command.running.value;
        final erro = _command.error.value;
        final ranking = _ranking.value;

        final pergunta = _pessoal
            ? 'Na minha opinião, quem possui o maior Nível Lenda?'
            : 'Na opinião dos usuários do aplicativo, quem possui o maior Nível Lenda?';
        final explicacao = _pessoal
            ? 'Considera exclusivamente as avaliações que você realizou.'
            : 'Considera as avaliações de todos os usuários (média por pessoa).';

        Widget corpo;
        if (carregando && ranking.isEmpty) {
          corpo = const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (erro != null && ranking.isEmpty) {
          corpo = Padding(
            padding: const EdgeInsets.all(24),
            child: Text(erro.message, textAlign: TextAlign.center),
          );
        } else if (ranking.isEmpty) {
          corpo = EmptyState(
            icon: Icons.emoji_events_outlined,
            title: 'Ranking vazio',
            message: _pessoal
                ? 'Avalie pessoas para montar o seu ranking pessoal.'
                : 'Ainda não há avaliações. Avalie alguém para iniciar o ranking do campus.',
          );
        } else {
          corpo = Column(
            children: [
              for (var i = 0; i < ranking.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RankingTile(
                    position: i + 1,
                    entry: ranking[i],
                    mostrarQuantidade: !_pessoal,
                    onTap: () => context.push('/pessoas/${ranking[i].pessoa.id}'),
                  ),
                ),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(pergunta, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(explicacao, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            corpo,
          ],
        );
      }),
    );
  }
}
