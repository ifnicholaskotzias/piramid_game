import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/entities/ranking_entry.dart';
import 'pessoa_avatar.dart';

class PessoaListTile extends StatelessWidget {
  const PessoaListTile({
    super.key,
    required this.pessoa,
    required this.nivelLenda,
    required this.podeGerenciar,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Pessoa pessoa;

  final RankingEntry? nivelLenda;
  final bool podeGerenciar;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: PessoaAvatar(pessoa: pessoa),
        title: Text(pessoa.nome),
        subtitle: Text(
          '${pessoa.temApelido ? '"${pessoa.apelido}" · ' : ''}${pessoa.curso} · ${pessoa.turma}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  nivelLenda == null
                      ? '—'
                      : formatPontuacao(nivelLenda!.pontuacao),
                  style: theme.textTheme.titleMedium,
                ),
                Text('Nível Lenda', style: theme.textTheme.bodySmall),
              ],
            ),
            if (podeGerenciar)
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
