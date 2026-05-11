import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class ModelViewerPage extends StatelessWidget {
  const ModelViewerPage({super.key, required this.src, this.title});

  /// glb / gltf 资源路径（网络 URL 或 asset）。
  final String src;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title ?? '3D Model')),
      body: src.isEmpty
          ? const Center(child: Text('Missing model source'))
          : ModelViewer(
              src: src,
              ar: true,
              autoRotate: true,
              cameraControls: true,
              disableZoom: false,
            ),
    );
  }
}
