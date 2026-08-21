import 'package:flutter/material.dart';

import '../../domain/entities/student.dart';

class RankingTile extends StatelessWidget {
  const RankingTile({
    super.key,
    required this.position,
    required this.student,
    required this.onTap,
  });

  final int position;
  final Student student;
  final VoidCallback onTap;

  static const Map<int, Color> _medalColors = {
    1: Color(0xFFFFC107),
    2: Color(0xFF9E9E9E),
    3: Color(0xFFCD7F32),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTopThree = position <= 3;
    final medalColor = _medalColors[position];
    final hasNickname = student.nickname != null && student.nickname!.isNotEmpty;

    return Card(
      elevation: isTopThree ? 3 : 1,
      color: isTopThree ? medalColor?.withOpacity(0.12) : null,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isTopThree ? medalColor : theme.colorScheme.secondaryContainer,
          child: Text(
            '$position',
            style: TextStyle(
              color: isTopThree ? Colors.white : theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          student.name,
          style: TextStyle(fontWeight: isTopThree ? FontWeight.bold : FontWeight.normal),
        ),
        subtitle: Text(
          '${hasNickname ? '"${student.nickname}" · ' : ''}${student.course} · ${student.classYear}',
        ),
        trailing: Text('${student.totalScore} pts', style: theme.textTheme.titleMedium),
      ),
    );
  }
}
