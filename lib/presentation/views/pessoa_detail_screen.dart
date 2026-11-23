import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/constants/app_criteria.dart';
import '../../core/utils/formatters.dart';
import '../scope/app_scope.dart';
import '../viewmodels/pessoa_detail_viewmodel.dart';
import '../widgets/pessoa_avatar.dart';
import '../widgets/star_rating_display.dart';

class PessoaDetailScreen extends StatefulWidget {
  const PessoaDetailScreen({super.key, required this.pessoaId});

  final String pessoaId;

  @override
  State<PessoaDetailScreen> createState() => _PessoaDetailScreenState();
}

class _PessoaDetailScreenState extends State<PessoaDetailScreen> {
  late final PessoaDetailViewModel _viewModel;
  bool _initialized = false;

  Future<void> _carregar() =>
      _viewModel.carregarPessoaCommand.execute(widget.pessoaId);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = AppScope.of(context).viewModels.pessoaDetail();
      _initialized = true;
      _carregar();
    }
  }

  Future<void> _selecionarFoto(BuildContext context) async {
    try {
      final arquivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (arquivo == null || !context.mounted) return;

      final bytes = await arquivo.readAsBytes();
      if (!context.mounted) return;
      if (bytes.lengthInBytes >= 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A imagem deve ter menos de 5 MB.')),
        );
        return;
      }

      final result = await _viewModel.atualizarFotoCommand.execute(
        PessoaPhotoUpload(
          bytes: bytes,
          contentType: arquivo.mimeType ?? 'image/jpeg',
        ),
      );
      if (result == null || !context.mounted) return;

      final aviso = _viewModel.avisoFoto.value;
      final mensagem = result.isFailure
          ? result.failureOrNull!.message
          : aviso ?? 'Foto atualizada!';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Não foi possível ler a imagem selecionada: $e')),
      );
    }
  }

  Future<void> _avaliar(BuildContext context) async {
    final salvo =
        await context.push<bool>('/pessoas/${widget.pessoaId}/avaliar');
    if (salvo == true) await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da pessoa'),
        actions: [
          Watch((context) {
            _viewModel.pessoa.value;
            if (!_viewModel.ehCriador) return const SizedBox.shrink();
            return IconButton(
              tooltip: 'Editar pessoa',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/pessoas/${widget.pessoaId}/edit');
                await _carregar();
              },
            );
          }),
        ],
      ),
      body: Watch((context) {
        final carregando = _viewModel.carregarPessoaCommand.running.value;
        final erro = _viewModel.carregarPessoaCommand.error.value;
        final pessoa = _viewModel.pessoa.value;

        if (carregando && pessoa == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (erro != null && pessoa == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(erro.message, textAlign: TextAlign.center),
            ),
          );
        }

        if (pessoa == null) {
          return const Center(child: Text('Pessoa não encontrada.'));
        }

        final minhaAvaliacao = _viewModel.minhaAvaliacao.value;
        final global = _viewModel.nivelLendaGlobal.value;
        final autoavaliacao = _viewModel.ehAutoavaliacao.value;
        final enviandoFoto = _viewModel.atualizarFotoCommand.running.value;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            PessoaAvatar(pessoa: pessoa, radius: 56),
                            if (_viewModel.ehCriador)
                              Material(
                                color: theme.colorScheme.primary,
                                shape: const CircleBorder(),
                                child: IconButton(
                                  tooltip: 'Alterar foto',
                                  onPressed: enviandoFoto
                                      ? null
                                      : () => _selecionarFoto(context),
                                  color: theme.colorScheme.onPrimary,
                                  icon: const Icon(Icons.camera_alt_outlined),
                                ),
                              ),
                            if (enviandoFoto)
                                const Positioned.fill(
                                  child: CircleAvatar(
                                  radius: 56,
                                  backgroundColor: Colors.black54,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                    Text(pessoa.nome, style: theme.textTheme.headlineSmall),
                    if (pessoa.temApelido)
                      Text('"${pessoa.apelido}"',
                          style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text(pessoa.curso)),
                        Chip(label: Text('Turma ${pessoa.turma}')),
                        Chip(label: Text(formatDate(pessoa.dataNascimento))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.military_tech, color: Colors.amber),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            global == null
                                ? 'Nível Lenda global: ainda sem avaliações'
                                : 'Nível Lenda global: ${formatPontuacao(global.pontuacao)} pontos '
                                    '(${global.quantidadeAvaliacoes} '
                                    '${global.quantidadeAvaliacoes == 1 ? 'avaliação' : 'avaliações'})',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (autoavaliacao)
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: const ListTile(
                  leading: Icon(Icons.block),
                  title: Text('Você não pode avaliar a si próprio.'),
                ),
              )
            else
              FilledButton.icon(
                onPressed: () => _avaliar(context),
                icon: Icon(minhaAvaliacao == null
                    ? Icons.star_outline
                    : Icons.edit_outlined),
                label: Text(minhaAvaliacao == null
                    ? 'Avaliar pessoa'
                    : 'Alterar minha avaliação'),
              ),
            const SizedBox(height: 16),
            if (minhaAvaliacao != null) ...[
              Text('Minha avaliação', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Nível Lenda (minha nota): ${minhaAvaliacao.pontuacaoTotal} pontos · '
                'avaliado em ${formatDate(minhaAvaliacao.dataAvaliacao)}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              for (final criterio in AppCriteria.all)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(criterio.title),
                    subtitle: Text(criterio.description),
                    trailing: StarRatingDisplay(
                        value: minhaAvaliacao.notas[criterio.key] ?? 0),
                  ),
                ),
            ] else if (!autoavaliacao)
              Text(
                'Você ainda não avaliou esta pessoa.',
                style: theme.textTheme.bodyMedium,
              ),
          ],
        );
      }),
    );
  }
}
