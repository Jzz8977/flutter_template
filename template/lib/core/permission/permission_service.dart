import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../ui/app_dialog.dart';

part 'permission_service.g.dart';

class PermissionService {
  const PermissionService();

  /// 请求权限。被拒绝且永久拒绝时弹引导对话框，用户同意后跳系统设置。
  /// Web 端始终返回 true（permission_handler 不支持）。
  Future<bool> ensure(
    Permission permission, {
    String? rationaleTitle,
    String? rationaleMessage,
  }) async {
    if (kIsWeb) return true;

    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    if (status.isDenied) {
      status = await permission.request();
      if (status.isGranted || status.isLimited) return true;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      final ok = await AppDialog.confirm(
        title: rationaleTitle ?? 'Permission required',
        message: rationaleMessage ??
            'You denied this permission. Open settings to grant it manually?',
      );
      if (ok) {
        await openAppSettings();
      }
    }
    return false;
  }
}

@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) {
  return const PermissionService();
}
