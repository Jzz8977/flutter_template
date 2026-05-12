import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_loading.dart';
import '../../../core/ui/app_toast.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../state/auth_notifier.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  static const _resendSeconds = 60;
  static final _phoneRegex = RegExp(r'^1[3-9]\d{9}$');

  String _phone = '';
  String _code = '';
  int _countdown = 0;
  bool _sending = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _phoneValid => _phoneRegex.hasMatch(_phone);

  void _startCountdown() {
    setState(() => _countdown = _resendSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _countdown -= 1;
        if (_countdown <= 0) t.cancel();
      });
    });
  }

  Future<void> _sendCode() async {
    final l10n = AppLocalizations.of(context);
    if (!_phoneValid || _countdown > 0 || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(authProvider.notifier).sendSmsCode(_phone);
      if (!mounted) return;
      AppToast.success(l10n.loginCodeSent);
      _startCountdown();
    } catch (_) {
      // ErrorInterceptor 已经弹过 toast，这里不重复
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _submit() async {
    if (!_phoneValid || _code.isEmpty) return;
    await AppLoading.runWithLoading(
      () => ref
          .read(authProvider.notifier)
          .smsLogin(phone: _phone, code: _code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSend = _phoneValid && _countdown == 0 && !_sending;
    final sendLabel = _countdown > 0
        ? l10n.loginResendIn(_countdown)
        : l10n.loginSendCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(
              l10n.loginWelcome,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            AppForm(
              children: [
                AppPhoneField(
                  label: l10n.loginPhoneLabel,
                  hint: l10n.loginPhoneHint,
                  required: true,
                  value: _phone,
                  onChanged: (v) => setState(() => _phone = v),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: l10n.loginCodeLabel,
                        hint: l10n.loginCodeHint,
                        required: true,
                        value: _code,
                        keyboardType: TextInputType.number,
                        maxLength: 8,
                        onChanged: (v) => setState(() => _code = v),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Padding(
                      padding: const EdgeInsets.only(top: 28),
                      child: OutlinedButton(
                        onPressed: canSend ? _sendCode : null,
                        child: Text(sendLabel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_phoneValid && _code.isNotEmpty) ? _submit : null,
              child: Text(l10n.loginSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
