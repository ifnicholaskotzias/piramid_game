import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/ranking_entry.dart';

class RankingTile extends StatelessWidget {
  const RankingTile({
    super.key,
    required this.position,
    required this.entry,
    required this.mostrarQuantidade,
    required this.onTap,
  });

  final int position;
  final RankingEntry entry;

  final bool mostrarQuantidade;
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
    final pessoa = entry.pessoa;

    final quantidade = entry.quantidadeAvaliacoes;
    final detalhes = [
      if (pessoa.temApelido) '"${pessoa.apelido}"',
      '${pessoa.curso} · ${pessoa.turma}',
      if (mostrarQuantidade) '$quantidade ${quantidade == 1 ? 'avaliação' : 'avaliações'}',
    ].join(' · ');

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
          pessoa.nome,
          style: TextStyle(fontWeight: isTopThree ? FontWeight.bold : FontWeight.normal),
        ),
        subtitle: Text(detalhes),
        trailing: Text(
          '${formatPontuacao(entry.pontuacao)} pts',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}
