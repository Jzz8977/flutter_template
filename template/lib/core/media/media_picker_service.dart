import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../permission/permission_service.dart';
import '../ui/app_toast.dart';

part 'media_picker_service.g.dart';

class MediaPickerService {
  MediaPickerService({
    required this.picker,
    required this.permission,
  });

  final ImagePicker picker;
  final PermissionService permission;

  /// 从图库选一张图。
  Future<XFile?> pickImage({
    int? imageQuality,
    double? maxWidth,
    double? maxHeight,
  }) async {
    return picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  /// 从图库选多张图。
  Future<List<XFile>> pickMultiImage({
    int? imageQuality,
    double? maxWidth,
    double? maxHeight,
  }) async {
    final result = await picker.pickMultiImage(
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
    return result;
  }

  /// 拍照（Web 不支持，会 Toast 提示并返回 null）。
  Future<XFile?> takePhoto({
    int? imageQuality,
    double? maxWidth,
    double? maxHeight,
  }) async {
    if (kIsWeb) {
      AppToast.warning('Camera capture is not available on web');
      return null;
    }
    final granted = await permission.ensure(
      ph.Permission.camera,
      rationaleMessage:
          'Camera permission is required to take a photo. Grant it in Settings.',
    );
    if (!granted) return null;
    return picker.pickImage(
      source: ImageSource.camera,
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  /// 选视频。
  Future<XFile?> pickVideo({Duration? maxDuration}) async {
    return picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: maxDuration,
    );
  }
}

@Riverpod(keepAlive: true)
MediaPickerService mediaPickerService(Ref ref) {
  return MediaPickerService(
    picker: ImagePicker(),
    permission: ref.watch(permissionServiceProvider),
  );
}
