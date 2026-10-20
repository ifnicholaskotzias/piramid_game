import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/constants/app_criteria.dart';
import '../scope/app_scope.dart';
import '../viewmodels/avaliar_viewmodel.dart';
import '../widgets/error_banner.dart';
import '../widgets/star_rating_input.dart';

class AvaliarScreen extends StatefulWidget {
  const AvaliarScreen({super.key, required this.pessoaId});

  final String pessoaId;

  @override
  State<AvaliarScreen> createState() => _AvaliarScreenState();
}

class _AvaliarScreenState extends State<AvaliarScreen> {
  late final AvaliarViewModel _viewModel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = AppScope.of(context).viewModels.avaliar();
      _viewModel.carregarCommand.execute(widget.pessoaId);
      _initialized = true;
    }
  }

  Future<void> _salvar(BuildContext context) async {
    if (!_viewModel.todosCriteriosAvaliados) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avalie todos os 15 critérios antes de salvar.')),
      );
      return;
    }

    final alterando = _viewModel.jaAvaliou.value;
    final result = await _viewModel.avaliarPessoaCommand.execute();
    if (result != null && result.isSuccess && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(alterando ? 'Avaliação atualizada!' : 'Avaliação registrada!')),
      );
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Watch((context) =>
            Text(_viewModel.jaAvaliou.value ? 'Alterar avaliação' : 'Avaliar pessoa')),
      ),
      body: Watch((context) {
        final carregando = _viewModel.carregarCommand.running.value;
        final erroCarga = _viewModel.carregarCommand.error.value;
        final pessoa = _viewModel.pessoa.value;

        if (carregando && pessoa == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (erroCarga != null && pessoa == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(erroCarga.message, textAlign: TextAlign.center),
            ),
          );
        }

        if (pessoa == null) {
          return const Center(child: Text('Pessoa não encontrada.'));
        }

        if (_viewModel.ehAutoavaliacao.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Você não pode avaliar a si próprio.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final salvando = _viewModel.avaliarPessoaCommand.running.value;
        final erroSalvar = _viewModel.avaliarPessoaCommand.error.value;
        final notas = _viewModel.notas.value;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(pessoa.nome, style: theme.textTheme.headlineSmall),
            if (pessoa.temApelido) Text('"${pessoa.apelido}"'),
            const SizedBox(height: 4),
            Text(
              'Dê de 1 a 5 estrelas em cada um dos 15 critérios.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (erroSalvar != null) ...[
              ErrorBanner(message: erroSalvar.message),
              const SizedBox(height: 12),
            ],
            for (final criterio in AppCriteria.all)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(criterio.title, style: theme.textTheme.titleSmall),
                      Text(criterio.description, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      StarRatingInput(
                        value: notas[criterio.key] ?? 0,
                        onChanged: (v) => _viewModel.definirNota(criterio.key, v),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Nível Lenda: ${_viewModel.pontuacaoTotal} pontos '
              '(mín. ${AppCriteria.minTotalScore} · máx. ${AppCriteria.maxTotalScore})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: salvando ? null : () => _salvar(context),
              child: salvando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_viewModel.jaAvaliou.value ? 'Salvar alterações' : 'Registrar avaliação'),
            ),
          ],
        );
      }),
    );
  }
}
