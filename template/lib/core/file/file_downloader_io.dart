import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// 把字节写到应用文档目录下，返回完整路径。Web 端有专门实现。
Future<String> downloadBytes(
  Uint8List bytes,
  String filename, {
  String? mimeType,
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes);
  return file.path;
}
