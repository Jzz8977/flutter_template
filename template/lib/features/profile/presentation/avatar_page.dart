import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/router/route_names.dart';
import '../../../core/media/media_picker_service.dart';
import '../../../core/network/upload_service.dart';
import '../../../core/ui/app_toast.dart';
import '../../../shared/widgets/app_image.dart';
import '../state/profile_provider.dart';

class AvatarPage extends ConsumerStatefulWidget {
  const AvatarPage({super.key});

  @override
  ConsumerState<AvatarPage> createState() => _AvatarPageState();
}

class _AvatarPageState extends ConsumerState<AvatarPage> {
  XFile? _pending;
  double? _progress;
  bool _uploading = false;

  Future<void> _pick(Future<XFile?> Function() picker) async {
    final file = await picker();
    if (file != null) setState(() => _pending = file);
  }

  Future<void> _takeViaRoute() async {
    final path = await context.pushNamed<String>(RouteNames.camera);
    if (path != null && mounted) {
      setState(() => _pending = XFile(path));
    }
  }

  Future<void> _upload() async {
    final file = _pending;
    if (file == null) return;
    setState(() {
      _uploading = true;
      _progress = 0;
    });
    try {
      final upload = ref.read(uploadServiceProvider);
      final url = kIsWeb
          ? await upload.uploadBytes(
              path: '/profile/avatar',
              bytes: await file.readAsBytes(),
              filename: file.name,
              onProgress: (p) => setState(() => _progress = p),
            )
          : await upload.uploadFile(
              path: '/profile/avatar',
              filePath: file.path,
              filename: file.name,
              onProgress: (p) => setState(() => _progress = p),
            );
      await ref.read(profileProvider.notifier).setAvatar(url);
      if (!mounted) return;
      AppToast.success('Avatar updated');
      context.pop();
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncUser = ref.watch(profileProvider);
    final picker = ref.read(mediaPickerServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Avatar')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 8),
            ClipOval(
              child: _pending != null
                  ? AppImage(
                      url: _pending!.path,
                      width: 128,
                      height: 128,
                    )
                  : asyncUser.when(
                      loading: () => const SizedBox(
                        width: 128,
                        height: 128,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => const Icon(Icons.error, size: 96),
                      data: (user) => AppImage(
                        url: user.avatar,
                        width: 128,
                        height: 128,
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            if (_progress != null && _uploading)
              LinearProgressIndicator(value: _progress),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _uploading
                  ? null
                  : () => _pick(() => picker.pickImage(imageQuality: 90)),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from gallery'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _uploading || kIsWeb ? null : _takeViaRoute,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Take photo'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _pending == null || _uploading ? null : _upload,
                child: Text(_uploading ? 'Uploading…' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
