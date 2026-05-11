import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../core/ui/app_loading.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../state/auth_notifier.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  String _username = '';
  String _password = '';

  Future<void> _submit() async {
    if (_username.isEmpty || _password.isEmpty) return;
    await AppLoading.runWithLoading(
      () => ref
          .read(authProvider.notifier)
          .login(username: _username, password: _password),
      message: AppLocalizations.of(context).btnConfirm,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            AppForm(
              children: [
                AppTextField(
                  label: 'Username',
                  required: true,
                  value: _username,
                  onChanged: (v) => setState(() => _username = v),
                ),
                AppPasswordField(
                  label: 'Password',
                  required: true,
                  value: _password,
                  onChanged: (v) => setState(() => _password = v),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () =>
                      context.pushNamed(RouteNames.forgotPassword),
                  child: const Text('Forgot password?'),
                ),
                TextButton(
                  onPressed: () => context.pushNamed(RouteNames.register),
                  child: const Text('Create account'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(l10n.btnConfirm),
            ),
          ],
        ),
      ),
    );
  }
}
