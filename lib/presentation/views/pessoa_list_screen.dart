import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../scope/app_scope.dart';
import '../viewmodels/pessoa_list_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/pessoa_list_tile.dart';

class PessoaListScreen extends StatefulWidget {
  const PessoaListScreen({super.key});

  @override
  State<PessoaListScreen> createState() => PessoaListScreenState();
}

class PessoaListScreenState extends State<PessoaListScreen> {
  late final PessoaListViewModel _viewModel;
  bool _initialized = false;

  Future<void> reload() async {
    if (!_initialized) return;
    await _viewModel.carregarPessoasCommand.execute();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = AppScope.of(context).viewModels.pessoaList();
      _initialized = true;
      reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: reload,
      child: Watch((context) {
        final loading = _viewModel.carregarPessoasCommand.running.value;
        final error = _viewModel.carregarPessoasCommand.error.value;
        final pessoas = _viewModel.pessoas.value;
        final nivelLenda = _viewModel.nivelLendaPorPessoa.value;

        if (loading && pessoas.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null && pessoas.isEmpty) {
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(error.message, textAlign: TextAlign.center),
              ),
            ],
          );
        }

        if (pessoas.isEmpty) {
          return ListView(
            children: const [
              SizedBox(height: 80),
              EmptyState(
                icon: Icons.groups_outlined,
                title: 'Nenhuma pessoa cadastrada',
                message: 'Toque em "Nova pessoa" para começar o ranking de popularidade.',
              ),
            ],
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: pessoas.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final pessoa = pessoas[index];
            return PessoaListTile(
              pessoa: pessoa,
              nivelLenda: nivelLenda[pessoa.id],
              podeGerenciar: _viewModel.podeGerenciar(pessoa),
              onTap: () async {
                await context.push('/pessoas/${pessoa.id}');
                await reload();
              },
              onEdit: () async {
                await context.push('/pessoas/${pessoa.id}/edit');
                await reload();
              },
              onDelete: () => _confirmarRemocao(context, pessoa.id!, pessoa.nome),
            );
          },
        );
      }),
    );
  }

  Future<void> _confirmarRemocao(BuildContext context, String id, String nome) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover pessoa'),
        content: Text(
          'Tem certeza que deseja remover "$nome"? As avaliações recebidas também '
          'serão apagadas e essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    final result = await _viewModel.removerPessoaCommand.execute(id);
    if (!context.mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess
              ? '"$nome" foi removida.'
              : (result.failureOrNull?.message ?? 'Erro ao remover.'),
        ),
      ),
    );
  }
}
