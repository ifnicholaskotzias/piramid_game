import 'package:piramid_game_ifpr/core/constants/app_criteria.dart';
import 'package:piramid_game_ifpr/core/result/failure.dart';
import 'package:piramid_game_ifpr/core/result/result.dart';
import 'package:piramid_game_ifpr/data/repositories/avaliacao_repository_impl.dart';
import 'package:piramid_game_ifpr/data/repositories/pessoa_repository_impl.dart';
import 'package:piramid_game_ifpr/data/repositories/ranking_repository_impl.dart';
import 'package:piramid_game_ifpr/data/services/auth_service.dart';
import 'package:piramid_game_ifpr/data/services/in_memory_database_service.dart';
import 'package:piramid_game_ifpr/domain/entities/pessoa.dart';
import 'package:piramid_game_ifpr/domain/entities/usuario.dart';
import 'package:piramid_game_ifpr/domain/repositories/auth_repository.dart';
import 'package:piramid_game_ifpr/domain/usecases/avaliacao/alterar_avaliacao_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/avaliacao/registrar_avaliacao_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/avaliacao/verificar_autoavaliacao_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/pessoa/alterar_pessoa_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/pessoa/cadastrar_pessoa_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/pessoa/remover_pessoa_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/ranking/calcular_ranking_global_usecase.dart';
import 'package:piramid_game_ifpr/domain/usecases/ranking/calcular_ranking_pessoal_usecase.dart';

Usuario criarUsuario(String uid) => Usuario(
      uid: uid,
      email: '$uid@ifpr.edu.br',
      nome: uid,
      provider: 'password',
    );

Map<String, int> notasUniformes(int n) => {for (final k in AppCriteria.keys) k: n};

Pessoa novaPessoa({String nome = 'Ana Clara', DateTime? nascimento}) => Pessoa(
      nome: nome,
      curso: 'TADS',
      turma: 2024,
      dataNascimento: nascimento ?? DateTime(2005, 5, 20),
      criadoPor: '',
    );

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this.usuario]);

  Usuario? usuario;

  void loginComo(String? uid) => usuario = uid == null ? null : criarUsuario(uid);

  @override
  Usuario? get usuarioAtual => usuario;

  @override
  Stream<Usuario?> get mudancasDeAutenticacao => const Stream.empty();

  @override
  Future<Result<Usuario>> cadastrar({required String email, required String senha}) async =>
      const Result.failure(UnknownFailure('não usado'));

  @override
  Future<Result<Usuario>> entrarComEmailSenha({
    required String email,
    required String senha,
  }) async =>
      const Result.failure(UnknownFailure('não usado'));

  @override
  Future<Result<Usuario>> entrarComGoogle() async =>
      const Result.failure(UnknownFailure('não usado'));

  @override
  Future<Result<Usuario?>> verificarAutenticacao() async => Result.success(usuario);

  @override
  Future<Result<void>> sair() async {
    usuario = null;
    return const Result.success(null);
  }

  @override
  Future<Result<String?>> ultimoEmail() async => const Result.success(null);
}

class FakeAuthService implements AuthService, GoogleAuthService {
  AuthAccount? _account;
  final Map<String, String> _senhas = {};

  @override
  AuthAccount? get currentAccount => _account;

  @override
  Stream<AuthAccount?> get authStateChanges async* {
    yield _account;
  }

  @override
  Future<AuthAccount> createUserWithEmail({
    required String email,
    required String password,
  }) async {
    if (_senhas.containsKey(email)) {
      throw const AuthException('Já existe uma conta com esse e-mail.');
    }
    _senhas[email] = password;
    return _account = AuthAccount(uid: 'uid-$email', email: email, provider: 'password');
  }

  @override
  Future<AuthAccount> signInWithEmail({required String email, required String password}) async {
    if (_senhas[email] != password) {
      throw const AuthException('E-mail ou senha incorretos.');
    }
    return _account = AuthAccount(uid: 'uid-$email', email: email, provider: 'password');
  }

  @override
  Future<AuthAccount> signIn() async {
    return _account = const AuthAccount(
      uid: 'uid-google',
      email: 'google@gmail.com',
      displayName: 'Usuário Google',
      provider: 'google.com',
    );
  }

  @override
  Future<void> signOut() async => _account = null;
}

class TestEnv {
  TestEnv() {
    pessoaRepo = PessoaRepositoryImpl(db);
    avaliacaoRepo = AvaliacaoRepositoryImpl(db);
    rankingRepo = RankingRepositoryImpl(db);

    final verificar = VerificarAutoavaliacaoUseCase(auth);
    verificarAutoavaliacao = verificar;
    cadastrarPessoa = CadastrarPessoaUseCase(pessoaRepo, auth);
    alterarPessoa = AlterarPessoaUseCase(pessoaRepo, auth);
    removerPessoa = RemoverPessoaUseCase(pessoaRepo, avaliacaoRepo, auth);
    registrarAvaliacao = RegistrarAvaliacaoUseCase(
      avaliacaoRepository: avaliacaoRepo,
      pessoaRepository: pessoaRepo,
      authRepository: auth,
      verificarAutoavaliacao: verificar,
      agora: () => DateTime(2026, 10, 17, 12),
    );
    alterarAvaliacao = AlterarAvaliacaoUseCase(
      avaliacaoRepository: avaliacaoRepo,
      pessoaRepository: pessoaRepo,
      authRepository: auth,
      verificarAutoavaliacao: verificar,
      agora: () => DateTime(2026, 10, 18, 9),
    );
    rankingPessoal = CalcularRankingPessoalUseCase(rankingRepo, auth);
    rankingGlobal = CalcularRankingGlobalUseCase(rankingRepo);
  }

  final db = InMemoryDatabaseService();
  final auth = FakeAuthRepository();

  late final PessoaRepositoryImpl pessoaRepo;
  late final AvaliacaoRepositoryImpl avaliacaoRepo;
  late final RankingRepositoryImpl rankingRepo;
  late final VerificarAutoavaliacaoUseCase verificarAutoavaliacao;
  late final CadastrarPessoaUseCase cadastrarPessoa;
  late final AlterarPessoaUseCase alterarPessoa;
  late final RemoverPessoaUseCase removerPessoa;
  late final RegistrarAvaliacaoUseCase registrarAvaliacao;
  late final AlterarAvaliacaoUseCase alterarAvaliacao;
  late final CalcularRankingPessoalUseCase rankingPessoal;
  late final CalcularRankingGlobalUseCase rankingGlobal;

  Future<String> cadastrar(String uid, {String nome = 'Ana Clara', bool souEu = false}) async {
    auth.loginComo(uid);
    final result = await cadastrarPessoa(novaPessoa(nome: nome), souEu: souEu);
    return result.dataOrNull!;
  }
}
