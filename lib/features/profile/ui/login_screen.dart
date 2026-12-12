import 'package:flutter/material.dart';

import '../state/profile_scope.dart';

/// Вход по нику и паролю (POST /sessions).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nicknameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = AuthScope.of(context);
    final insideGate = AuthGateMarker.isInside(context);
    final navigator = Navigator.of(context);
    final ok = await auth.login(
      nickname: _nicknameController.text,
      password: _passwordController.text,
    );
    // Внутри AuthGate экран сменится сам. Если LoginScreen открыт отдельным
    // маршрутом (например, из Onboarding), возвращаемся к корню — AuthGate.
    if (ok && !insideGate) {
      navigator.pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final error = auth.errorMessage;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _LoginHeader(),
                    const SizedBox(height: 32),
                    ..._buildFields(),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: auth.isLoading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Войти'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    return [
      TextFormField(
        key: const Key('login-nickname'),
        controller: _nicknameController,
        decoration: const InputDecoration(
          labelText: 'Никнейм',
          prefixIcon: Icon(Icons.person_outline),
        ),
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.username],
        validator: (v) {
          final value = v?.trim() ?? '';
          if (value.isEmpty) return 'Введите никнейм';
          if (value.length < 3) return 'Минимум 3 символа';
          return null;
        },
      ),
      const SizedBox(height: 16),
      TextFormField(
        key: const Key('login-password'),
        controller: _passwordController,
        obscureText: _obscure,
        decoration: InputDecoration(
          labelText: 'Пароль',
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _obscure ? 'Показать пароль' : 'Скрыть пароль',
            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
        autofillHints: const [AutofillHints.password],
        onFieldSubmitted: (_) => _submit(),
        validator: (v) =>
            (v ?? '').length < 4 ? 'Пароль — минимум 4 символа' : null,
      ),
    ];
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(
          Icons.sports_esports,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text('Campus Game Club', style: text.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Войдите, чтобы собирать команды в кампусе',
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
      ],
    );
  }
}
