import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/avaliacao_repository_impl.dart';
import '../data/repositories/pessoa_repository_impl.dart';
import '../data/repositories/preference_repository_impl.dart';
import '../data/repositories/ranking_repository_impl.dart';
import '../data/services/auth_service.dart';
import '../data/services/document_database_service.dart';
import '../data/services/firebase_auth_service.dart';
import '../data/services/firebase_pessoa_photo_storage_service.dart';
import '../data/services/firestore_service.dart';
import '../data/services/google_auth_service.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/pessoa_photo_storage_service.dart';
import '../data/services/shared_preferences_service.dart';
import '../domain/facade/auth_facade.dart';
import '../domain/facade/avaliacao_facade.dart';
import '../domain/facade/pessoa_facade.dart';
import '../domain/facade/ranking_facade.dart';
import '../domain/facade/tema_facade.dart';
import '../domain/usecases/auth/autenticar_email_senha_usecase.dart';
import '../domain/usecases/auth/autenticar_google_usecase.dart';
import '../domain/usecases/auth/cadastrar_usuario_usecase.dart';
import '../domain/usecases/auth/obter_ultimo_email_usecase.dart';
import '../domain/usecases/auth/realizar_logout_usecase.dart';
import '../domain/usecases/auth/verificar_usuario_autenticado_usecase.dart';
import '../domain/usecases/avaliacao/alterar_avaliacao_usecase.dart';
import '../domain/usecases/avaliacao/buscar_avaliacoes_do_usuario_usecase.dart';
import '../domain/usecases/avaliacao/consultar_avaliacao_usecase.dart';
import '../domain/usecases/avaliacao/registrar_avaliacao_usecase.dart';
import '../domain/usecases/avaliacao/verificar_autoavaliacao_usecase.dart';
import '../domain/usecases/pessoa/alterar_pessoa_usecase.dart';
import '../domain/usecases/pessoa/buscar_pessoa_por_id_usecase.dart';
import '../domain/usecases/pessoa/buscar_todas_pessoas_usecase.dart';
import '../domain/usecases/pessoa/cadastrar_pessoa_usecase.dart';
import '../domain/usecases/pessoa/remover_pessoa_usecase.dart';
import '../domain/usecases/ranking/calcular_ranking_global_usecase.dart';
import '../domain/usecases/ranking/calcular_ranking_pessoal_usecase.dart';
import '../domain/usecases/tema/alterar_tema_usecase.dart';
import '../domain/usecases/tema/carregar_tema_salvo_usecase.dart';

class AppContainer {
  AppContainer({
    required DocumentDatabaseService database,
    required AuthService authService,
    required GoogleAuthService googleAuthService,
    required LocalStorageService localStorage,
    required this.pessoaPhotoStorage,
  }) {
    // Repositories
    final authRepository = AuthRepositoryImpl(
      authService: authService,
      googleAuthService: googleAuthService,
      database: database,
      localStorage: localStorage,
    );
    final pessoaRepository = PessoaRepositoryImpl(database);
    final avaliacaoRepository = AvaliacaoRepositoryImpl(database);
    final rankingRepository = RankingRepositoryImpl(database);
    final preferenceRepository = PreferenceRepositoryImpl(localStorage);

    // Use cases
    final verificarAutoavaliacao =
        VerificarAutoavaliacaoUseCase(authRepository);

    // Facades
    authFacade = AuthFacade(
      authRepository: authRepository,
      cadastrarUsuario: CadastrarUsuarioUseCase(authRepository),
      autenticarEmailSenha: AutenticarEmailSenhaUseCase(authRepository),
      autenticarGoogle: AutenticarGoogleUseCase(authRepository),
      verificarUsuarioAutenticado:
          VerificarUsuarioAutenticadoUseCase(authRepository),
      realizarLogout: RealizarLogoutUseCase(authRepository),
      obterUltimoEmail: ObterUltimoEmailUseCase(authRepository),
    );

    pessoaFacade = PessoaFacade(
      cadastrarPessoa: CadastrarPessoaUseCase(pessoaRepository, authRepository),
      alterarPessoa: AlterarPessoaUseCase(pessoaRepository, authRepository),
      removerPessoa: RemoverPessoaUseCase(
          pessoaRepository, avaliacaoRepository, authRepository),
      buscarTodasPessoas: BuscarTodasPessoasUseCase(pessoaRepository),
      buscarPessoaPorId: BuscarPessoaPorIdUseCase(pessoaRepository),
    );

    avaliacaoFacade = AvaliacaoFacade(
      registrarAvaliacao: RegistrarAvaliacaoUseCase(
        avaliacaoRepository: avaliacaoRepository,
        pessoaRepository: pessoaRepository,
        authRepository: authRepository,
        verificarAutoavaliacao: verificarAutoavaliacao,
      ),
      alterarAvaliacao: AlterarAvaliacaoUseCase(
        avaliacaoRepository: avaliacaoRepository,
        pessoaRepository: pessoaRepository,
        authRepository: authRepository,
        verificarAutoavaliacao: verificarAutoavaliacao,
      ),
      consultarAvaliacao:
          ConsultarAvaliacaoUseCase(avaliacaoRepository, authRepository),
      buscarAvaliacoesDoUsuario:
          BuscarAvaliacoesDoUsuarioUseCase(avaliacaoRepository, authRepository),
      verificarAutoavaliacao: verificarAutoavaliacao,
    );

    rankingFacade = RankingFacade(
      calcularRankingPessoal:
          CalcularRankingPessoalUseCase(rankingRepository, authRepository),
      calcularRankingGlobal: CalcularRankingGlobalUseCase(rankingRepository),
    );

    temaFacade = TemaFacade(
      alterarTema: AlterarTemaUseCase(preferenceRepository),
      carregarTemaSalvo: CarregarTemaSalvoUseCase(preferenceRepository),
    );
  }

  factory AppContainer.firebase() {
    return AppContainer(
      database: FirestoreService(),
      authService: FirebaseAuthService(),
      googleAuthService: FirebaseGoogleAuthService(),
      localStorage: SharedPreferencesService(),
      pessoaPhotoStorage: FirebasePessoaPhotoStorageService(),
    );
  }

  late final AuthFacade authFacade;
  late final PessoaFacade pessoaFacade;
  late final AvaliacaoFacade avaliacaoFacade;
  late final RankingFacade rankingFacade;
  late final TemaFacade temaFacade;
  final PessoaPhotoStorageService pessoaPhotoStorage;
}
