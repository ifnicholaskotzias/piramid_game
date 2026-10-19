import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/constants/app_collections.dart';
import 'package:piramid_game_ifpr/core/constants/app_criteria.dart';
import 'package:piramid_game_ifpr/core/result/failure.dart';
import 'package:piramid_game_ifpr/data/models/avaliacao_model.dart';
import 'package:piramid_game_ifpr/data/models/pessoa_model.dart';
import 'package:piramid_game_ifpr/data/repositories/auth_repository_impl.dart';
import 'package:piramid_game_ifpr/data/repositories/preference_repository_impl.dart';
import 'package:piramid_game_ifpr/data/services/in_memory_database_service.dart';
import 'package:piramid_game_ifpr/data/services/in_memory_local_storage_service.dart';
import 'package:piramid_game_ifpr/data/services/document_database_service.dart';
import 'package:piramid_game_ifpr/domain/entities/avaliacao.dart';

import '../helpers/fakes.dart';

void main() {
  group('mappers (formato do Firestore da seção 15)', () {
    test('avaliação grava um campo por critério + pontuacaoTotal', () {
      final avaliacao = Avaliacao.criar(
        avaliadorUid: 'u1',
        pessoaId: 'p1',
        notas: notasUniformes(3),
        dataAvaliacao: DateTime(2026, 1, 2),
      );

      final map = AvaliacaoMapper.toMap(avaliacao);
      expect(map['avaliadorUid'], 'u1');
      expect(map['pessoaId'], 'p1');
      expect(map['pontuacaoTotal'], 45);
      expect(map['dataAvaliacao'], DateTime(2026, 1, 2));
      for (final key in AppCriteria.keys) {
        expect(map[key], 3, reason: key);
      }

      final volta = AvaliacaoMapper.fromMap('u1_p1', map);
      expect(volta.notas, avaliacao.notas);
      expect(volta.pontuacaoTotal, 45);
    });

    test('pessoa faz ida e volta', () {
      final pessoa = novaPessoa(nome: 'Maria').copyWith(criadoPor: 'u1', usuarioUid: 'u1');
      final volta = PessoaMapper.fromMap('id1', PessoaMapper.toMap(pessoa));
      expect(volta.id, 'id1');
      expect(volta.nome, 'Maria');
      expect(volta.curso, 'TADS');
      expect(volta.turma, 2024);
      expect(volta.dataNascimento, pessoa.dataNascimento);
      expect(volta.criadoPor, 'u1');
      expect(volta.usuarioUid, 'u1');
    });
  });

  group('DocumentDatabaseService (implementação em memória)', () {
    test('add/get/set/delete e filtros', () async {
      final db = InMemoryDatabaseService();
      final id = await db.addDocument('c', {'a': 1, 'b': 'x'});
      await db.setDocument('c', 'fixo', {'a': 2, 'b': 'x'});

      expect((await db.getDocument('c', id))!.data['a'], 1);
      expect(await db.getDocument('c', 'nada'), isNull);
      expect(await db.getDocuments('c', filters: [const QueryFilter('b', 'x')]), hasLength(2));
      expect(await db.getDocuments('c', filters: [const QueryFilter('a', 2)]), hasLength(1));

      await db.deleteDocuments('c', filters: [const QueryFilter('b', 'x')]);
      expect(await db.getDocuments('c'), isEmpty);
    });

    test('não compartilha referências mutáveis com quem leu', () async {
      final db = InMemoryDatabaseService();
      await db.setDocument('c', '1', {'a': 1});
      final lido = (await db.getDocument('c', '1'))!;
      lido.data['a'] = 99;
      expect((await db.getDocument('c', '1'))!.data['a'], 1);
    });
  });

  group('AuthRepositoryImpl', () {
    late FakeAuthService authService;
    late InMemoryDatabaseService db;
    late InMemoryLocalStorageService storage;
    late AuthRepositoryImpl repo;

    setUp(() {
      authService = FakeAuthService();
      db = InMemoryDatabaseService();
      storage = InMemoryLocalStorageService();
      repo = AuthRepositoryImpl(
        authService: authService,
        googleAuthService: authService,
        database: db,
        localStorage: storage,
      );
    });

    test('cadastrar cria usuário, registra em `usuarios` e guarda só o e-mail em cache', () async {
      final result = await repo.cadastrar(email: 'ana@ifpr.edu.br', senha: 'segredo123');
      final usuario = result.dataOrNull!;

      expect(usuario.email, 'ana@ifpr.edu.br');
      expect(usuario.nome, 'ana');
      expect(repo.usuarioAtual?.uid, usuario.uid);

      final doc = await db.getDocument(AppCollections.usuarios, usuario.uid);
      expect(doc!.data['email'], 'ana@ifpr.edu.br');
      expect(doc.data['provider'], 'password');

      expect((await repo.ultimoEmail()).dataOrNull, 'ana@ifpr.edu.br');
      expect(await storage.getString('session_uid'), usuario.uid);
    });

    test('a senha nunca é armazenada localmente nem no banco', () async {
      await repo.cadastrar(email: 'ana@ifpr.edu.br', senha: 'segredo123');

      for (final key in ['session_uid', 'session_email', 'session_nome', 'last_email']) {
        expect(await storage.getString(key), isNot(contains('segredo123')));
      }
      for (final doc in await db.getDocuments(AppCollections.usuarios)) {
        expect(doc.data.values.map((v) => '$v'), isNot(contains('segredo123')));
      }
    });

    test('login com senha errada devolve AuthFailure', () async {
      await repo.cadastrar(email: 'ana@ifpr.edu.br', senha: 'segredo123');
      await repo.sair();

      final result = await repo.entrarComEmailSenha(email: 'ana@ifpr.edu.br', senha: 'errada');
      expect(result.failureOrNull, isA<AuthFailure>());
      expect(repo.usuarioAtual, isNull);
    });

    test('login com Google registra provider google.com', () async {
      final usuario = (await repo.entrarComGoogle()).dataOrNull!;
      expect(usuario.nome, 'Usuário Google');
      final doc = await db.getDocument(AppCollections.usuarios, usuario.uid);
      expect(doc!.data['provider'], 'google.com');
    });

    test('verificarAutenticacao e logout', () async {
      expect((await repo.verificarAutenticacao()).dataOrNull, isNull);

      await repo.entrarComGoogle();
      expect((await repo.verificarAutenticacao()).dataOrNull, isNotNull);

      await repo.sair();
      expect((await repo.verificarAutenticacao()).dataOrNull, isNull);
      expect(await storage.getString('session_uid'), isNull);
    });
  });

  group('PreferenceRepositoryImpl', () {
    test('guarda a preferência de tema localmente', () async {
      final repo = PreferenceRepositoryImpl(InMemoryLocalStorageService());
      expect((await repo.carregarTemaEscuro()).dataOrNull, isFalse);
      await repo.salvarTemaEscuro(true);
      expect((await repo.carregarTemaEscuro()).dataOrNull, isTrue);
    });
  });
}
