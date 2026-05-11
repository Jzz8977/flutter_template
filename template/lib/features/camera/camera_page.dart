import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/media/media_picker_service.dart';
import '../../shared/widgets/app_image.dart';

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  XFile? _picked;
  bool _busy = false;

  Future<void> _fromGallery() async {
    setState(() => _busy = true);
    final picker = ref.read(mediaPickerServiceProvider);
    final file = await picker.pickImage(imageQuality: 90);
    setState(() {
      _picked = file;
      _busy = false;
    });
  }

  Future<void> _fromCamera() async {
    setState(() => _busy = true);
    final picker = ref.read(mediaPickerServiceProvider);
    final file = await picker.takePhoto(imageQuality: 90);
    setState(() {
      _picked = file;
      _busy = false;
    });
  }

  void _useThis() {
    if (_picked != null) context.pop<String>(_picked!.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera / Gallery')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _busy
                    ? const CircularProgressIndicator()
                    : (_picked == null
                        ? const Text('Pick an image to preview')
                        : AppImage(
                            url: _picked!.path,
                            width: 320,
                            height: 320,
                            borderRadius: BorderRadius.circular(12),
                          )),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _fromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy || kIsWeb ? null : _fromCamera,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: _picked == null ? null : _useThis,
                child: const Text('Use this photo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
