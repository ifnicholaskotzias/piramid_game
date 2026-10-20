import '../../domain/facade/auth_facade.dart';
import '../../domain/facade/avaliacao_facade.dart';
import '../../domain/facade/pessoa_facade.dart';
import '../../domain/facade/ranking_facade.dart';
import '../viewmodels/avaliar_viewmodel.dart';
import '../viewmodels/pessoa_detail_viewmodel.dart';
import '../viewmodels/pessoa_form_viewmodel.dart';
import '../viewmodels/pessoa_list_viewmodel.dart';
import '../viewmodels/ranking_viewmodel.dart';

class ViewModelFactory {
  ViewModelFactory({
    required AuthFacade authFacade,
    required PessoaFacade pessoaFacade,
    required AvaliacaoFacade avaliacaoFacade,
    required RankingFacade rankingFacade,
  })  : _authFacade = authFacade,
        _pessoaFacade = pessoaFacade,
        _avaliacaoFacade = avaliacaoFacade,
        _rankingFacade = rankingFacade;

  final AuthFacade _authFacade;
  final PessoaFacade _pessoaFacade;
  final AvaliacaoFacade _avaliacaoFacade;
  final RankingFacade _rankingFacade;

  String? _uidAtual() => _authFacade.usuarioAtual?.uid;

  PessoaListViewModel pessoaList() => PessoaListViewModel(
        pessoaFacade: _pessoaFacade,
        rankingFacade: _rankingFacade,
        uidAtual: _uidAtual,
      );

  PessoaFormViewModel pessoaForm() => PessoaFormViewModel(_pessoaFacade);

  PessoaDetailViewModel pessoaDetail() => PessoaDetailViewModel(
        pessoaFacade: _pessoaFacade,
        avaliacaoFacade: _avaliacaoFacade,
        rankingFacade: _rankingFacade,
        uidAtual: _uidAtual,
      );

  AvaliarViewModel avaliar() => AvaliarViewModel(
        pessoaFacade: _pessoaFacade,
        avaliacaoFacade: _avaliacaoFacade,
      );

  RankingViewModel ranking() => RankingViewModel(_rankingFacade);
}
