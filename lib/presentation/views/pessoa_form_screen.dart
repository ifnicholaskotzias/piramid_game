import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/constants/app_courses.dart';
import '../../core/constants/app_years.dart';
import '../../core/utils/formatters.dart';
import '../scope/app_scope.dart';
import '../viewmodels/pessoa_form_viewmodel.dart';
import '../widgets/error_banner.dart';

class PessoaFormScreen extends StatefulWidget {
  const PessoaFormScreen({super.key, this.pessoaId});

  final String? pessoaId;

  @override
  State<PessoaFormScreen> createState() => _PessoaFormScreenState();
}

class _PessoaFormScreenState extends State<PessoaFormScreen> {
  late final PessoaFormViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;

  bool get _isEditing => widget.pessoaId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = AppScope.of(context).viewModels.pessoaForm();
      if (widget.pessoaId != null) {
        _viewModel.carregarPessoaCommand.execute(widget.pessoaId!);
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar pessoa' : 'Cadastrar pessoa')),
      body: Watch((context) {
        final carregando = _viewModel.carregarPessoaCommand.running.value;
        final erroCarga = _viewModel.carregarPessoaCommand.error.value;

        if (_isEditing && carregando && _viewModel.nome.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_isEditing && erroCarga != null && _viewModel.nome.value.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(erroCarga.message, textAlign: TextAlign.center),
            ),
          );
        }

        final command =
            _isEditing ? _viewModel.alterarPessoaCommand : _viewModel.cadastrarPessoaCommand;
        final erroSalvar = command.error.value;
        final salvando = command.running.value;

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (erroSalvar != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ErrorBanner(message: erroSalvar.message),
                ),
              TextFormField(
                initialValue: _viewModel.nome.peek(),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nome *'),
                onChanged: (v) => _viewModel.nome.value = v,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o nome da pessoa.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _viewModel.apelido.peek(),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Apelido'),
                onChanged: (v) => _viewModel.apelido.value = v,
              ),
              const SizedBox(height: 12),
              Watch((context) => DropdownButtonFormField<String>(
                    value: _viewModel.curso.value,
                    decoration: const InputDecoration(labelText: 'Curso *'),
                    items: AppCourses.all
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => _viewModel.curso.value = v ?? _viewModel.curso.value,
                  )),
              const SizedBox(height: 12),
              Watch((context) => DropdownButtonFormField<int>(
                    value: _viewModel.turma.value,
                    decoration: const InputDecoration(labelText: 'Turma/Ano *'),
                    items: AppYears.all
                        .reversed
                        .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                        .toList(),
                    validator: (v) => v == null ? 'Selecione a turma/ano.' : null,
                    onChanged: (v) => _viewModel.turma.value = v,
                  )),
              const SizedBox(height: 12),
              Watch((context) => InkWell(
                    onTap: () => _escolherDataNascimento(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Data de nascimento *',
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        _viewModel.dataNascimento.value == null
                            ? 'Selecionar data'
                            : formatDate(_viewModel.dataNascimento.value!),
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
              Watch((context) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Esta pessoa sou eu'),
                    subtitle: const Text(
                      'Vincula a pessoa à sua conta para impedir a autoavaliação.',
                    ),
                    value: _viewModel.souEu.value,
                    onChanged: (v) => _viewModel.souEu.value = v,
                  )),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: salvando ? null : () => _salvar(context),
                child: salvando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Salvar alterações' : 'Cadastrar pessoa'),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _escolherDataNascimento(BuildContext context) async {
    final agora = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _viewModel.dataNascimento.value ?? DateTime(agora.year - 15),
      firstDate: DateTime(1900),
      lastDate: agora,
      helpText: 'Data de nascimento',
    );
    if (escolhida != null) _viewModel.dataNascimento.value = escolhida;
  }

  Future<void> _salvar(BuildContext context) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_viewModel.dataNascimento.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de nascimento.')),
      );
      return;
    }

    final command =
        _isEditing ? _viewModel.alterarPessoaCommand : _viewModel.cadastrarPessoaCommand;
    final result = await command.execute();

    if (result != null && result.isSuccess && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Pessoa atualizada!' : 'Pessoa cadastrada!')),
      );
      context.pop(true);
    }
  }
}
