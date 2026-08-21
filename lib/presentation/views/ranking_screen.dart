import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../domain/facade/student_facade.dart';
import '../viewmodels/ranking_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/ranking_tile.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key, required this.facade});

  final StudentFacade facade;

  @override
  State<RankingScreen> createState() => RankingScreenState();
}

class RankingScreenState extends State<RankingScreen> {
  late final RankingViewModel _viewModel = RankingViewModel(widget.facade);

  Future<void> reload() => _viewModel.loadRankingCommand.execute();

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: reload,
      child: Watch((context) {
        final loading = _viewModel.loadRankingCommand.running.value;
        final error = _viewModel.loadRankingCommand.error.value;
        final ranking = _viewModel.ranking.value;

        if (loading && ranking.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null && ranking.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error.message, textAlign: TextAlign.center),
            ),
          );
        }

        if (ranking.isEmpty) {
          return const EmptyState(
            icon: Icons.emoji_events_outlined,
            title: 'Ranking vazio',
            message:
                'Cadastre alunos para ver o ranking de popularidade do campus.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: ranking.length,
          itemBuilder: (context, index) {
            final student = ranking[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RankingTile(
                position: index + 1,
                student: student,
                onTap: () => context.push('/students/${student.id}'),
              ),
            );
          },
        );
      }),
    );
  }
}
