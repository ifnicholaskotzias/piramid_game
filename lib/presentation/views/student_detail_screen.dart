import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/constants/app_criteria.dart';
import '../scope/app_scope.dart';
import '../viewmodels/student_detail_viewmodel.dart';
import '../widgets/star_rating_display.dart';

class StudentDetailScreen extends StatefulWidget {
  const StudentDetailScreen({super.key, required this.studentId});

  final int studentId;

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late final StudentDetailViewModel _viewModel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = StudentDetailViewModel(AppScope.of(context).facade);
      _viewModel.loadStudentCommand.execute(widget.studentId);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do aluno'),
        actions: [
          IconButton(
            tooltip: 'Editar aluno',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/students/${widget.studentId}/edit'),
          ),
        ],
      ),
      body: Watch((context) {
        final loading = _viewModel.loadStudentCommand.running.value;
        final error = _viewModel.loadStudentCommand.error.value;
        final student = _viewModel.student.value;

        if (loading && student == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null && student == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error.message, textAlign: TextAlign.center),
            ),
          );
        }

        if (student == null) {
          return const Center(child: Text('Aluno não encontrado.'));
        }

        final ratingsByKey = {for (final r in student.ratings) r.criterionKey: r.score};
        final hasNickname = student.nickname != null && student.nickname!.isNotEmpty;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student.name, style: Theme.of(context).textTheme.headlineSmall),
                    if (hasNickname)
                      Text(
                        '"${student.nickname}"',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text(student.course)),
                        Chip(label: Text('Turma ${student.classYear}')),
                        Chip(label: Text(_formatDate(student.birthDate))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.military_tech, color: Colors.amber),
                        const SizedBox(width: 8),
                        Text(
                          'Nível Lenda: ${student.totalScore} pontos',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Critérios de popularidade', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final criterion in AppCriteria.all)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(criterion.title),
                  subtitle: Text(criterion.description),
                  trailing: StarRatingDisplay(value: ratingsByKey[criterion.key] ?? 0),
                ),
              ),
          ],
        );
      }),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
