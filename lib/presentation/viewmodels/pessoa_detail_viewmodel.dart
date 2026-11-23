import 'dart:typed_data';

import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../data/services/pessoa_photo_storage_service.dart';
import '../../domain/entities/avaliacao.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/entities/ranking_entry.dart';
import '../../domain/facade/avaliacao_facade.dart';
import '../../domain/facade/pessoa_facade.dart';
import '../../domain/facade/ranking_facade.dart';

class PessoaDetailViewModel {
  PessoaDetailViewModel({
    required PessoaFacade pessoaFacade,
    required AvaliacaoFacade avaliacaoFacade,
    required RankingFacade rankingFacade,
    required PessoaPhotoStorageService photoStorage,
    required String? Function() uidAtual,
  })  : _pessoaFacade = pessoaFacade,
        _avaliacaoFacade = avaliacaoFacade,
        _rankingFacade = rankingFacade,
        _photoStorage = photoStorage,
        _uidAtual = uidAtual {
    carregarPessoaCommand = Command1<Pessoa, String>(_carregarPessoa);
    atualizarFotoCommand = Command1<void, PessoaPhotoUpload>(_atualizarFoto);
  }

  final PessoaFacade _pessoaFacade;
  final AvaliacaoFacade _avaliacaoFacade;
  final RankingFacade _rankingFacade;
  final PessoaPhotoStorageService _photoStorage;
  final String? Function() _uidAtual;

  final Signal<Pessoa?> pessoa = signal(null);

  final Signal<Avaliacao?> minhaAvaliacao = signal(null);

  final Signal<RankingEntry?> nivelLendaGlobal = signal(null);

  final Signal<bool> ehAutoavaliacao = signal(false);
  final Signal<String?> avisoFoto = signal(null);

  late final Command1<Pessoa, String> carregarPessoaCommand;
  late final Command1<void, PessoaPhotoUpload> atualizarFotoCommand;

  bool get ehCriador {
    final uid = _uidAtual();
    final p = pessoa.value;
    return uid != null && p != null && p.criadoPor == uid;
  }

  Future<Result<Pessoa>> _carregarPessoa(String id) async {
    final result = await _pessoaFacade.buscar(id);
    if (result.isFailure) return result;

    final p = result.dataOrNull!;
    pessoa.value = p;
    ehAutoavaliacao.value = _avaliacaoFacade.ehAutoavaliacao(p);

    final avaliacao = await _avaliacaoFacade.consultarAvaliacao(id);
    avaliacao.fold(
        onSuccess: (a) => minhaAvaliacao.value = a, onFailure: (_) {});

    final ranking = await _rankingFacade.gerarRankingGlobal();
    ranking.fold(
      onSuccess: (entradas) {
        RankingEntry? encontrada;
        for (final e in entradas) {
          if (e.pessoa.id == id) encontrada = e;
        }
        nivelLendaGlobal.value = encontrada;
      },
      onFailure: (_) {},
    );

    return result;
  }

  Future<Result<void>> _atualizarFoto(PessoaPhotoUpload upload) async {
    final atual = pessoa.value;
    final id = atual?.id;
    if (atual == null || id == null) {
      return const Result.failure(NotFoundFailure('Pessoa não encontrada.'));
    }
    if (!ehCriador) {
      return const Result.failure(
        PermissionFailure(
            'Somente quem cadastrou a pessoa pode alterar sua foto.'),
      );
    }

    String? novaUrl;
    try {
      novaUrl = await _photoStorage.upload(
        pessoaId: id,
        bytes: upload.bytes,
        contentType: upload.contentType,
      );
      final atualizada = atual.copyWith(fotoUrl: novaUrl);
      final resultado = await _pessoaFacade.alterar(
        atualizada,
        souEu: atual.usuarioUid != null,
      );
      if (resultado.isFailure) {
        await _photoStorage.deleteByUrl(novaUrl);
        return resultado;
      }

      pessoa.value = atualizada;
      avisoFoto.value = null;
      final fotoAnterior = atual.fotoUrl;
      if (fotoAnterior != null && fotoAnterior != novaUrl) {
        try {
          await _photoStorage.deleteByUrl(fotoAnterior);
        } catch (e) {
          avisoFoto.value =
              'A foto foi atualizada, mas a imagem anterior não foi removida: $e';
        }
      }
      return const Result.success(null);
    } catch (e) {
      if (novaUrl != null) {
        try {
          await _photoStorage.deleteByUrl(novaUrl);
        } catch (cleanupError) {
          return Result.failure(
            UnknownFailure(
              'Não foi possível salvar a foto: $e. Também houve erro ao limpar o upload: '
              '$cleanupError',
            ),
          );
        }
      }
      return Result.failure(
          UnknownFailure('Não foi possível salvar a foto: $e'));
    }
  }
}

class PessoaPhotoUpload {
  const PessoaPhotoUpload({
    required this.bytes,
    required this.contentType,
  });

  final Uint8List bytes;
  final String contentType;
}
