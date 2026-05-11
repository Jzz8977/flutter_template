import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_loading.dart';
import '../../../core/ui/app_toast.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../data/user_repository.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  String _old = '';
  String _new = '';
  String _confirm = '';

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_old.isEmpty || _new.isEmpty) return;
    if (_new != _confirm) {
      AppToast.warning(l10n.validationPasswordMismatch);
      return;
    }
    await AppLoading.runWithLoading(
      () => ref.read(userRepositoryProvider).changePassword(
            oldPassword: _old,
            newPassword: _new,
          ),
    );
    if (!mounted) return;
    AppToast.success('Password changed');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppForm(
            children: [
              AppPasswordField(
                label: 'Current password',
                required: true,
                value: _old,
                onChanged: (v) => setState(() => _old = v),
              ),
              AppPasswordField(
                label: 'New password',
                required: true,
                value: _new,
                onChanged: (v) => setState(() => _new = v),
              ),
              AppPasswordField(
                label: 'Confirm new password',
                required: true,
                value: _confirm,
                onChanged: (v) => setState(() => _confirm = v),
                errorText: _confirm.isNotEmpty && _confirm != _new
                    ? l10n.validationPasswordMismatch
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: Text(l10n.btnSubmit)),
        ],
      ),
    );
  }
}
