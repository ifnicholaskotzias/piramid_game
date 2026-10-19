import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o App')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('PiramidGame IFPR-Pgua', style: theme.textTheme.headlineSmall),
          Text('Ranking de Popularidade · IFPR – Campus Paranaguá',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          Text(
            'O PiramidGame IFPR-Pgua é um aplicativo desenvolvido em Flutter para fins '
            'didáticos. Ele permite cadastrar pessoas do IFPR – Campus Paranaguá e avaliá-las '
            'em critérios descontraídos de convivência, destaque e participação.',
            style: body,
          ),
          const SizedBox(height: 12),
          Text(
            'Critérios e Nível Lenda',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Cada avaliação atribui notas de 1 a 5 estrelas em 15 categorias. A soma dessas '
            'notas forma o Nível Lenda (de 15 a 75 pontos). Você pode avaliar qualquer pessoa, '
            'menos a si próprio, e mantém apenas uma avaliação ativa por pessoa — para mudar '
            'de opinião, altere a avaliação existente.',
            style: body,
          ),
          const SizedBox(height: 12),
          Text('Rankings', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            'Ranking pessoal: baseado exclusivamente nas avaliações que você realizou, '
            'respondendo "na minha opinião, quem possui o maior Nível Lenda?".\n\n'
            'Ranking global: calculado a partir das avaliações de todos os usuários, usando '
            'a média das avaliações recebidas por cada pessoa, e respondendo "na opinião dos '
            'usuários do aplicativo, quem possui o maior Nível Lenda?".',
            style: body,
          ),
          const SizedBox(height: 12),
          Text('Tecnologia', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            'O acesso ao aplicativo utiliza o Firebase Authentication (e-mail e senha ou conta '
            'Google). Os dados — usuários, pessoas, avaliações e notas — são armazenados '
            'remotamente no Firestore, e por isso ficam disponíveis em qualquer dispositivo '
            'onde você entrar com a mesma conta. O armazenamento local (SharedPreferences) '
            'guarda apenas preferências simples, como o tema.\n\n'
            'O aplicativo também permite alternar entre tema claro e tema escuro.',
            style: body,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
