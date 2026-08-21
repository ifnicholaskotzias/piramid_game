import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o App')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('PiramidGame IFPR', style: theme.textTheme.headlineSmall),
          Text('Ranking de Popularidade dos Alunos', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          Text(
            'O Ranking de Popularidade dos Alunos é um aplicativo desenvolvido em Flutter '
            'para fins didáticos. Ele permite cadastrar alunos do IFPR – Campus Paranaguá e '
            'avaliá-los em critérios descontraídos de convivência, destaque e participação '
            'na turma.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Cada aluno recebe notas de 1 a 5 estrelas em 15 categorias. A soma dessas notas '
            'forma o Nível Lenda, usado para organizar o ranking geral.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Todos os dados são armazenados localmente no dispositivo utilizando SQLite por '
            'meio do pacote sqflite. O aplicativo também permite alternar entre tema claro e '
            'tema escuro.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
