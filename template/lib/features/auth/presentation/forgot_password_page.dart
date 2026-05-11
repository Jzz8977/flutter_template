import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_loading.dart';
import '../../../core/ui/app_toast.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../data/auth_repository.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  String _email = '';

  Future<void> _submit() async {
    if (_email.isEmpty) return;
    await AppLoading.runWithLoading(
      () => ref.read(authRepositoryProvider).forgotPassword(email: _email),
    );
    if (!mounted) return;
    AppToast.success('Reset link sent');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppForm(
              children: [
                AppEmailField(
                  label: 'Email',
                  required: true,
                  value: _email,
                  onChanged: (v) => setState(() => _email = v),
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
