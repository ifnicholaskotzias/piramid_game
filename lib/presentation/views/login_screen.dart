import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

import '../scope/app_scope.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/error_banner.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  late final AuthViewModel _auth;
  bool _initialized = false;
  bool _senhaVisivel = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _auth = AppScope.of(context).authViewModel;
      _auth.loginCommand.clearError();
      _auth.loginGoogleCommand.clearError();
      _preencherUltimoEmail();
    }
  }

  Future<void> _preencherUltimoEmail() async {
    final result = await _auth.carregarUltimoEmailCommand.execute();
    final email = result?.dataOrNull;
    if (mounted && email != null && _emailController.text.isEmpty) {
      _emailController.text = email;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _auth.loginGoogleCommand.clearError();
    final result = await _auth.loginCommand.execute(
      (email: _emailController.text.trim(), senha: _senhaController.text),
    );
    if (result != null && result.isSuccess && mounted) context.go('/home');
  }

  Future<void> _entrarComGoogle() async {
    _auth.loginCommand.clearError();
    final result = await _auth.loginGoogleCommand.execute();
    if (result != null && result.isSuccess && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Watch((context) {
                final entrando = _auth.loginCommand.running.value;
                final entrandoGoogle = _auth.loginGoogleCommand.running.value;
                final ocupado = entrando || entrandoGoogle;
                final erro = _auth.loginCommand.error.value ?? _auth.loginGoogleCommand.error.value;

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.emoji_events_rounded, size: 72, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        'PiramidGame IFPR-Pgua',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Entre para avaliar a galera do campus',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      if (erro != null) ...[
                        ErrorBanner(message: erro.message),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'E-mail'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Informe o e-mail.' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _senhaController,
                        obscureText: !_senhaVisivel,
                        autofillHints: const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: 'Senha',
                          suffixIcon: IconButton(
                            tooltip: _senhaVisivel ? 'Ocultar senha' : 'Mostrar senha',
                            icon: Icon(_senhaVisivel ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Informe a senha.' : null,
                        onFieldSubmitted: (_) => ocupado ? null : _entrar(),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: ocupado ? null : _entrar,
                        child: entrando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Entrar'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: ocupado ? null : _entrarComGoogle,
                        icon: entrandoGoogle
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.login),
                        label: const Text('Entrar com Google'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: ocupado ? null : () => context.go('/register'),
                        child: const Text('Criar conta'),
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
