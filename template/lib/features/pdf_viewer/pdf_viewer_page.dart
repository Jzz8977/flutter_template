import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key, required this.url, this.title});

  /// 网络 URL 或本地文件路径。
  final String url;
  final String? title;

  bool get _isLocal =>
      !kIsWeb && (url.startsWith('/') || url.startsWith('file://'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? 'PDF'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Community edition shows a watermark',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Syncfusion PDF',
              children: const [
                Text(
                  'Community license. Buy a Syncfusion license to remove the watermark.',
                ),
              ],
            ),
          ),
        ],
      ),
      body: url.isEmpty
          ? const Center(child: Text('Missing PDF source'))
          : _isLocal
              ? SfPdfViewer.file(File(url))
              : SfPdfViewer.network(url),
    );
  }
}
