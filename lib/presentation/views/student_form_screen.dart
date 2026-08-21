import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../core/constants/app_courses.dart';
import '../../core/constants/app_criteria.dart';
import '../../core/constants/app_years.dart';
import '../scope/app_scope.dart';
import '../viewmodels/student_form_viewmodel.dart';
import '../widgets/star_rating_input.dart';

class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({super.key, this.studentId});

  final int? studentId;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  late final StudentFormViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;

  bool get _isEditing => widget.studentId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _viewModel = StudentFormViewModel(AppScope.of(context).facade);
      if (widget.studentId != null) {
        _viewModel.loadStudentCommand.execute(widget.studentId!);
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(_isEditing ? 'Editar aluno' : 'Cadastrar aluno')),
      body: Watch((context) {
        final loadingStudent = _viewModel.loadStudentCommand.running.value;
        if (_isEditing && loadingStudent && _viewModel.name.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final saveError = _viewModel.saveCommand.error.value;
        final saving = _viewModel.saveCommand.running.value;

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (saveError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: MaterialBanner(
                    backgroundColor:
                        Theme.of(context).colorScheme.errorContainer,
                    content: Text(saveError.message),
                    actions: [
                      TextButton(
                        onPressed: _viewModel.saveCommand.clearError,
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                ),
              TextFormField(
                initialValue: _viewModel.name.value,
                decoration: const InputDecoration(labelText: 'Nome *'),
                onChanged: (v) => _viewModel.name.value = v,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe o nome do aluno.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _viewModel.nickname.value,
                decoration: const InputDecoration(labelText: 'Apelido'),
                onChanged: (v) => _viewModel.nickname.value = v,
              ),
              const SizedBox(height: 12),
              Watch((context) => DropdownButtonFormField<String>(
                    value: _viewModel.course.value,
                    decoration: const InputDecoration(labelText: 'Curso *'),
                    items: AppCourses.all
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        _viewModel.course.value = v ?? _viewModel.course.value,
                  )),
              const SizedBox(height: 12),
              Watch((context) => DropdownButtonFormField<int>(
                    value: _viewModel.classYear.value,
                    decoration: const InputDecoration(labelText: 'Turma/Ano *'),
                    items: AppYears.all
                        .map((y) =>
                            DropdownMenuItem(value: y, child: Text('$y')))
                        .toList(),
                    validator: (v) =>
                        v == null ? 'Selecione a turma/ano.' : null,
                    onChanged: (v) => _viewModel.classYear.value = v,
                  )),
              const SizedBox(height: 12),
              Watch((context) => InkWell(
                    onTap: () => _pickBirthDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                          labelText: 'Data de nascimento *'),
                      child: Text(
                        _viewModel.birthDate.value == null
                            ? 'Selecionar data'
                            : _formatDate(_viewModel.birthDate.value!),
                      ),
                    ),
                  )),
              const SizedBox(height: 24),
              Text(
                'Critérios de popularidade',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Avalie os 15 critérios de 1 a 5 estrelas.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final criterion in AppCriteria.all)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(criterion.title,
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          criterion.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Watch((context) => StarRatingInput(
                              value:
                                  _viewModel.scores.value[criterion.key] ?? 0,
                              onChanged: (v) =>
                                  _viewModel.setScore(criterion.key, v),
                            )),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Watch((context) => Text(
                    'Nível Lenda: ${_viewModel.totalScore} pontos',
                    style: Theme.of(context).textTheme.titleMedium,
                  )),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: saving ? null : () => _onSave(context),
                child: saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _isEditing ? 'Salvar alterações' : 'Cadastrar aluno'),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _viewModel.birthDate.value ?? DateTime(now.year - 15),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      _viewModel.birthDate.value = picked;
    }
  }

  Future<void> _onSave(BuildContext context) async {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return;

    if (_viewModel.birthDate.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de nascimento.')),
      );
      return;
    }

    if (!_viewModel.allCriteriaRated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Avalie todos os 15 critérios antes de salvar.')),
      );
      return;
    }

    final result = await _viewModel.saveCommand.execute();
    if (result != null && result.isSuccess && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(_isEditing ? 'Aluno atualizado!' : 'Aluno cadastrado!')),
      );
      context.pop(true);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
