import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../../domain/validators/credenciais_validator.dart';
import '../scope/app_scope.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/error_banner.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();
  late final AuthViewModel _auth;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _auth = AppScope.of(context).authViewModel;
      _auth.cadastrarUsuarioCommand.clearError();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final result = await _auth.cadastrarUsuarioCommand.execute(
      (email: _emailController.text.trim(), senha: _senhaController.text),
    );
    if (result != null && result.isSuccess && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta criada com sucesso!')),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar conta'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Watch((context) {
                final salvando = _auth.cadastrarUsuarioCommand.running.value;
                final erro = _auth.cadastrarUsuarioCommand.error.value;

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Cadastre-se com e-mail e senha para participar do ranking.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      if (erro != null) ...[
                        ErrorBanner(message: erro.message),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'E-mail'),
                        validator: (v) => CredenciaisValidator.validarEmail(v ?? '')?.message,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _senhaController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Senha'),
                        validator: (v) => CredenciaisValidator.validarSenha(v ?? '')?.message,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmarController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Confirmar senha'),
                        validator: (v) =>
                            v != _senhaController.text ? 'As senhas não conferem.' : null,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: salvando ? null : _cadastrar,
                        child: salvando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Criar conta'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: salvando ? null : () => context.go('/login'),
                        child: const Text('Já tenho conta'),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
