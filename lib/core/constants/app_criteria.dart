class PopularityCriterion {
  final String key;
  final String title;
  final String description;

  const PopularityCriterion({
    required this.key,
    required this.title,
    required this.description,
  });
}

class AppCriteria {
  AppCriteria._();

  static const List<PopularityCriterion> all = [
    PopularityCriterion(
      key: 'resenha',
      title: 'Resenha',
      description:
          'Mede o quanto o aluno anima a turma, puxa conversa e contribui para deixar o ambiente mais descontraído.',
    ),
    PopularityCriterion(
      key: 'presenca_vip',
      title: 'Presença VIP',
      description:
          'Avalia o quanto o aluno é lembrado, percebido ou reconhecido pelos colegas no dia a dia da turma.',
    ),
    PopularityCriterion(
      key: 'aura',
      title: 'Aura',
      description:
          'Representa a energia geral do aluno, incluindo presença, estilo, jeito de ser e impacto causado no ambiente.',
    ),
    PopularityCriterion(
      key: 'modo_parceiro',
      title: 'Modo Parceiro',
      description:
          'Mede o quanto o aluno ajuda os colegas, colabora nas atividades e demonstra espírito de parceria.',
    ),
    PopularityCriterion(
      key: 'carisma_natural',
      title: 'Carisma Natural',
      description:
          'Avalia a facilidade do aluno para socializar, conversar e criar boas relações com os colegas.',
    ),
    PopularityCriterion(
      key: 'humor_de_milhoes',
      title: 'Humor de Milhões',
      description:
          'Representa o quanto o aluno contribui com bom humor, brincadeiras saudáveis e momentos divertidos.',
    ),
    PopularityCriterion(
      key: 'energia_de_grupo',
      title: 'Energia de Grupo',
      description:
          'Mede a participação do aluno em trabalhos, eventos, jogos, dinâmicas e atividades coletivas da turma.',
    ),
    PopularityCriterion(
      key: 'criatividade_caotica',
      title: 'Criatividade Caótica',
      description:
          'Avalia a capacidade do aluno de ter ideias diferentes, soluções inesperadas e comentários geniais.',
    ),
    PopularityCriterion(
      key: 'modo_atleta',
      title: 'Modo Atleta',
      description:
          'Representa a aptidão esportiva, a disposição física e o espírito competitivo saudável do aluno.',
    ),
    PopularityCriterion(
      key: 'talento_de_palco',
      title: 'Talento de Palco',
      description:
          'Mede a aptidão artística do aluno, como música, canto, instrumentos, dança, ritmo ou presença em apresentações.',
    ),
    PopularityCriterion(
      key: 'drip_escolar',
      title: 'Drip Escolar',
      description:
          'Avalia o estilo pessoal do aluno, considerando roupas, tênis, cabelo, acessórios e presença visual.',
    ),
    PopularityCriterion(
      key: 'coracao_de_dorama',
      title: 'Coração de Dorama',
      description:
          'Representa o carisma afetivo, a gentileza e a vibe de protagonista romântico, sem expor relacionamentos reais.',
    ),
    PopularityCriterion(
      key: 'queridinho_dos_professores',
      title: 'Queridinho dos Professores',
      description:
          'Mede a boa relação do aluno com os professores, considerando respeito, participação, educação e responsabilidade.',
    ),
    PopularityCriterion(
      key: 'cerebro_turbo',
      title: 'Cérebro Turbo',
      description:
          'Avalia o desempenho nos estudos, a facilidade para aprender, resolver problemas e se destacar academicamente.',
    ),
    PopularityCriterion(
      key: 'caos_controlado',
      title: 'Caos Controlado',
      description:
          'Mede o quanto o aluno é bagunceiro, zoeiro ou imprevisível, mas ainda dentro dos limites do respeito e da convivência saudável.',
    ),
  ];

  static const int minStars = 1;
  static const int maxStars = 5;
  static const int totalCriteria = 15;
  static const int minTotalScore = totalCriteria * minStars;
  static const int maxTotalScore = totalCriteria * maxStars;

  static PopularityCriterion byKey(String key) {
    return all.firstWhere(
      (c) => c.key == key,
      orElse: () => throw ArgumentError('Critério de popularidade inválido: $key'),
    );
  }
}
