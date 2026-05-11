import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/route_names.dart';
import '../../core/file/file_service.dart';
import '../../core/network/upload_service.dart';
import '../../core/ui/app_loading.dart';
import '../../core/ui/app_toast.dart';

class FileListPage extends ConsumerStatefulWidget {
  const FileListPage({super.key});

  @override
  ConsumerState<FileListPage> createState() => _FileListPageState();
}

class _FileListPageState extends ConsumerState<FileListPage> {
  double? _uploadProgress;
  String? _lastSavedPath;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.pickFiles(withData: kIsWeb);
    final file = result?.files.firstOrNull;
    if (file == null) return;

    setState(() => _uploadProgress = 0);
    try {
      final upload = ref.read(uploadServiceProvider);
      final url = file.path != null && !kIsWeb
          ? await upload.uploadFile(
              path: '/files',
              filePath: file.path!,
              filename: file.name,
              onProgress: (p) => setState(() => _uploadProgress = p),
            )
          : await upload.uploadBytes(
              path: '/files',
              bytes: file.bytes!,
              filename: file.name,
              onProgress: (p) => setState(() => _uploadProgress = p),
            );
      if (!mounted) return;
      AppToast.success('Uploaded: $url');
    } finally {
      if (mounted) setState(() => _uploadProgress = null);
    }
  }

  Future<void> _saveFromUrl() async {
    final ctrl = TextEditingController(text: 'https://example.com/sample.pdf');
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Download URL'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('Download'),
          ),
        ],
      ),
    );
    if (url == null || url.isEmpty) return;

    final fs = ref.read(fileServiceProvider);
    final name = Uri.tryParse(url)?.pathSegments.lastOrNull ?? 'download.bin';
    final saved = await AppLoading.runWithLoading<String>(
      () => fs.saveUrl(url, filename: name),
      message: 'Downloading…',
    );
    if (!mounted) return;
    setState(() => _lastSavedPath = saved);
    AppToast.success(kIsWeb ? 'Downloaded: $saved' : 'Saved to $saved');
  }

  Future<void> _open() async {
    if (_lastSavedPath == null) return;
    await ref.read(fileServiceProvider).openLocal(_lastSavedPath!);
  }

  Future<void> _share() async {
    if (_lastSavedPath == null) return;
    await ref.read(fileServiceProvider).shareFile(_lastSavedPath!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Files')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            FilledButton.icon(
              onPressed: _uploadProgress != null ? null : _pickAndUpload,
              icon: const Icon(Icons.upload_file),
              label: const Text('Pick & upload'),
            ),
            if (_uploadProgress != null)
              LinearProgressIndicator(value: _uploadProgress),
            FilledButton.tonal(
              onPressed: _saveFromUrl,
              child: const Text('Download URL → save'),
            ),
            if (_lastSavedPath != null) ...[
              const Divider(),
              Text('Last saved:\n$_lastSavedPath'),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: kIsWeb ? null : _open,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: kIsWeb ? null : _share,
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Open sample PDF'),
              onTap: () => context.pushNamed(
                RouteNames.pdfViewer,
                queryParameters: {
                  'url': 'https://www.africau.edu/images/default/sample.pdf',
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.view_in_ar),
              title: const Text('Open sample 3D model'),
              onTap: () => context.pushNamed(
                RouteNames.modelViewer,
                queryParameters: {
                  'src':
                      'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
