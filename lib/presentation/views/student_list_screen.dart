import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../domain/facade/student_facade.dart';
import '../viewmodels/student_list_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/student_list_tile.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen(
      {super.key, required this.facade, this.onStudentChanged});

  final StudentFacade facade;
  final VoidCallback? onStudentChanged;

  @override
  State<StudentListScreen> createState() => StudentListScreenState();
}

class StudentListScreenState extends State<StudentListScreen> {
  late final StudentListViewModel _viewModel =
      StudentListViewModel(widget.facade);

  Future<void> reload() => _viewModel.loadStudentsCommand.execute();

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
        final loading = _viewModel.loadStudentsCommand.running.value;
        final error = _viewModel.loadStudentsCommand.error.value;
        final students = _viewModel.students.value;

        if (loading && students.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null && students.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error.message, textAlign: TextAlign.center),
            ),
          );
        }

        if (students.isEmpty) {
          return const EmptyState(
            icon: Icons.groups_outlined,
            title: 'Nenhum aluno cadastrado',
            message:
                'Toque em "Novo aluno" para começar o ranking de popularidade.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: students.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final student = students[index];
            return StudentListTile(
              student: student,
              onTap: () => context.push('/students/${student.id}'),
              onEdit: () => context.push('/students/${student.id}/edit'),
              onDelete: () =>
                  _confirmDelete(context, student.id!, student.name),
            );
          },
        );
      }),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover aluno'),
        content: Text(
            'Tem certeza que deseja remover "$name"? Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await _viewModel.deleteStudentCommand.execute(id);
      if (result != null && result.isSuccess && context.mounted) {
        widget.onStudentChanged?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$name" foi removido.')),
        );
      }
    }
  }
}
