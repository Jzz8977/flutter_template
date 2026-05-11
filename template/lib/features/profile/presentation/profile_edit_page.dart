import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_loading.dart';
import '../../../core/ui/app_toast.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/forms/forms.dart';
import '../data/user_model.dart';
import '../state/profile_provider.dart';

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  String? _nickname;
  String? _bio;
  Gender? _gender;
  DateTime? _birthday;
  String? _email;
  String? _phone;
  bool _initialized = false;

  void _initFrom(User user) {
    if (_initialized) return;
    _nickname = user.nickname;
    _bio = user.bio;
    _gender = user.gender;
    _birthday = user.birthday;
    _email = user.email;
    _phone = user.phone;
    _initialized = true;
  }

  Future<void> _submit() async {
    await AppLoading.runWithLoading(
      () => ref.read(profileProvider.notifier).updateProfile(
            nickname: _nickname,
            bio: _bio,
            gender: _gender,
            birthday: _birthday,
            email: _email,
            phone: _phone,
          ),
    );
    if (!mounted) return;
    AppToast.success('Saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asyncUser = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.btnEdit)),
      body: asyncUser.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (user) {
          _initFrom(user);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppFormSection(
                title: 'Basic info',
                children: [
                  AppTextField(
                    label: 'Nickname',
                    value: _nickname,
                    onChanged: (v) => setState(() => _nickname = v),
                  ),
                  AppTextArea(
                    label: 'Bio',
                    value: _bio,
                    maxLength: 200,
                    onChanged: (v) => setState(() => _bio = v),
                  ),
                  AppDropdown<Gender>(
                    label: 'Gender',
                    value: _gender,
                    items: Gender.values,
                    itemLabel: (g) => g.name,
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                  AppDatePicker(
                    label: 'Birthday',
                    value: _birthday,
                    onChanged: (v) => setState(() => _birthday = v),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppFormSection(
                title: 'Contact',
                children: [
                  AppEmailField(
                    label: 'Email',
                    value: _email,
                    onChanged: (v) => setState(() => _email = v),
                  ),
                  AppPhoneField(
                    label: 'Phone',
                    value: _phone,
                    onChanged: (v) => setState(() => _phone = v),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: Text(l10n.btnSave),
              ),
            ],
          );
        },
      ),
    );
  }
}
