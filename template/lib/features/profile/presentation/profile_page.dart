import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router/route_names.dart';
import '../../../core/ui/app_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_retry_widget.dart';
import '../../../shared/widgets/profile_skeleton.dart';
import '../../auth/state/auth_notifier.dart';
import '../data/user_model.dart';
import '../state/profile_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.pushNamed(RouteNames.settings),
          ),
        ],
      ),
      body: profile.when(
        loading: () => const ProfileSkeleton(),
        error: (e, _) => ErrorRetryWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(profileProvider),
        ),
        data: (user) => _ProfileContent(user: user),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.user});

  final User user;

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await AppDialog.confirm(
      title: l10n.btnLogout,
      message: 'Sign out from this device?',
      confirmText: l10n.btnLogout,
      isDangerous: true,
    );
    if (ok) await ref.read(authProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final df = DateFormat('yyyy-MM-dd');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: GestureDetector(
            onTap: () => context.pushNamed(RouteNames.profileAvatar),
            child: CircleAvatar(
              radius: 48,
              backgroundImage:
                  user.avatar != null ? NetworkImage(user.avatar!) : null,
              child: user.avatar == null
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            user.nickname?.isNotEmpty == true ? user.nickname! : user.username,
            style: theme.textTheme.titleLarge,
          ),
        ),
        if (user.bio != null && user.bio!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Center(
            child: Text(
              user.bio!,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
        const SizedBox(height: 24),
        _InfoRow(icon: Icons.alternate_email, label: 'Email', value: user.email),
        _InfoRow(icon: Icons.phone, label: 'Phone', value: user.phone),
        _InfoRow(
          icon: Icons.wc,
          label: 'Gender',
          value: user.gender?.name,
        ),
        _InfoRow(
          icon: Icons.cake,
          label: 'Birthday',
          value: user.birthday == null ? null : df.format(user.birthday!),
        ),
        _InfoRow(
          icon: Icons.event,
          label: 'Joined',
          value: user.createdAt == null ? null : df.format(user.createdAt!),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => context.pushNamed(RouteNames.profileEdit),
          icon: const Icon(Icons.edit),
          label: Text(l10n.btnEdit),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.pushNamed(RouteNames.profileChangePassword),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Change password'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context, ref),
          icon: const Icon(Icons.logout),
          label: Text(l10n.btnLogout),
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, this.value});

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value?.isNotEmpty == true ? value! : '—'),
    );
  }
}
