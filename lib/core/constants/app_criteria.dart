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
          'Mede o quanto a pessoa anima a turma, puxa conversa e contribui para deixar o ambiente mais descontraído.',
    ),
    PopularityCriterion(
      key: 'presencaVip',
      title: 'Presença VIP',
      description:
          'Avalia o quanto a pessoa é lembrada, percebida ou reconhecida pelos colegas no dia a dia.',
    ),
    PopularityCriterion(
      key: 'aura',
      title: 'Aura',
      description:
          'Representa a energia geral da pessoa: presença, estilo, jeito de ser e impacto que causa no ambiente.',
    ),
    PopularityCriterion(
      key: 'modoParceiro',
      title: 'Modo Parceiro',
      description:
          'Mede o quanto ajuda os colegas, colabora nas atividades e demonstra espírito de parceria.',
    ),
    PopularityCriterion(
      key: 'carismaNatural',
      title: 'Carisma Natural',
      description: 'Avalia a facilidade para socializar, conversar e criar boas relações.',
    ),
    PopularityCriterion(
      key: 'humorDeMilhoes',
      title: 'Humor de Milhões',
      description:
          'Representa o quanto contribui com bom humor, brincadeiras saudáveis e momentos divertidos.',
    ),
    PopularityCriterion(
      key: 'energiaDeGrupo',
      title: 'Energia de Grupo',
      description:
          'Mede a participação em trabalhos, eventos, jogos, dinâmicas e atividades coletivas.',
    ),
    PopularityCriterion(
      key: 'criatividadeCaotica',
      title: 'Criatividade Caótica',
      description:
          'Avalia a capacidade de apresentar ideias diferentes, soluções inesperadas e comentários geniais.',
    ),
    PopularityCriterion(
      key: 'modoAtleta',
      title: 'Modo Atleta',
      description:
          'Representa aptidão esportiva, disposição física e espírito competitivo saudável.',
    ),
    PopularityCriterion(
      key: 'talentoDePalco',
      title: 'Talento de Palco',
      description:
          'Mede aptidão artística, como música, canto, instrumentos, dança, ritmo ou presença em apresentações.',
    ),
    PopularityCriterion(
      key: 'dripEscolar',
      title: 'Drip Escolar',
      description:
          'Avalia o estilo pessoal, considerando roupas, tênis, cabelo, acessórios e presença visual.',
    ),
    PopularityCriterion(
      key: 'coracaoDeDorama',
      title: 'Coração de Dorama',
      description:
          'Representa carisma afetivo, gentileza e aquela vibe de protagonista romântico, sem expor relacionamentos reais.',
    ),
    PopularityCriterion(
      key: 'queridinhoProfessores',
      title: 'Queridinho dos Professores',
      description:
          'Mede a boa relação com os professores, considerando respeito, participação, educação e responsabilidade.',
    ),
    PopularityCriterion(
      key: 'cerebroTurbo',
      title: 'Cérebro Turbo',
      description:
          'Avalia o desempenho nos estudos, a facilidade para aprender, resolver problemas e se destacar academicamente.',
    ),
    PopularityCriterion(
      key: 'caosControlado',
      title: 'Caos Controlado',
      description:
          'Mede o quanto a pessoa é bagunceira, zoeira ou imprevisível, mas ainda dentro dos limites do respeito e da convivência saudável.',
    ),
  ];

  static const int minStars = 1;
  static const int maxStars = 5;
  static const int totalCriteria = 15;
  static const int minTotalScore = totalCriteria * minStars;
  static const int maxTotalScore = totalCriteria * maxStars;

  static List<String> get keys => [for (final c in all) c.key];

  static bool isValidKey(String key) => all.any((c) => c.key == key);

  static PopularityCriterion byKey(String key) {
    return all.firstWhere(
      (c) => c.key == key,
      orElse: () => throw ArgumentError('Critério de popularidade inválido: $key'),
    );
  }
}
