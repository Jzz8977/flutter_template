import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_loading.dart';
import '../../../core/ui/app_toast.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../state/auth_notifier.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  String _username = '';
  String _password = '';
  String _confirm = '';
  String _email = '';

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_username.isEmpty || _password.isEmpty) return;
    if (_password != _confirm) {
      AppToast.warning(l10n.validationPasswordMismatch);
      return;
    }
    await AppLoading.runWithLoading(
      () => ref.read(authProvider.notifier).register(
            username: _username,
            password: _password,
            email: _email.isEmpty ? null : _email,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppForm(
              children: [
                AppTextField(
                  label: 'Username',
                  required: true,
                  value: _username,
                  onChanged: (v) => setState(() => _username = v),
                ),
                AppEmailField(
                  label: 'Email',
                  value: _email,
                  onChanged: (v) => setState(() => _email = v),
                ),
                AppPasswordField(
                  label: 'Password',
                  required: true,
                  value: _password,
                  onChanged: (v) => setState(() => _password = v),
                ),
                AppPasswordField(
                  label: 'Confirm password',
                  required: true,
                  value: _confirm,
                  onChanged: (v) => setState(() => _confirm = v),
                  errorText: _confirm.isNotEmpty && _confirm != _password
                      ? l10n.validationPasswordMismatch
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(l10n.btnSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
