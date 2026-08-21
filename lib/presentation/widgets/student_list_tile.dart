import 'package:flutter/material.dart';

import '../../domain/entities/student.dart';

class StudentListTile extends StatelessWidget {
  const StudentListTile({
    super.key,
    required this.student,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Student student;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasNickname = student.nickname != null && student.nickname!.isNotEmpty;

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(student.name),
        subtitle: Text(
          '${hasNickname ? '"${student.nickname}" · ' : ''}${student.course} · ${student.classYear}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${student.totalScore}', style: theme.textTheme.titleMedium),
                Text('Nível Lenda', style: theme.textTheme.bodySmall),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(value: 'delete', child: Text('Remover')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
