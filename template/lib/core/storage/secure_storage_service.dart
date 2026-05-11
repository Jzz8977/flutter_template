import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage_service.g.dart';

class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kUserId = 'user_id';

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);

  Future<void> setAccessToken(String? token) async {
    if (token == null) {
      await _storage.delete(key: _kAccessToken);
    } else {
      await _storage.write(key: _kAccessToken, value: token);
    }
  }

  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<void> setRefreshToken(String? token) async {
    if (token == null) {
      await _storage.delete(key: _kRefreshToken);
    } else {
      await _storage.write(key: _kRefreshToken, value: token);
    }
  }

  Future<String?> getUserId() => _storage.read(key: _kUserId);

  Future<void> setUserId(String? id) async {
    if (id == null) {
      await _storage.delete(key: _kUserId);
    } else {
      await _storage.write(key: _kUserId, value: id);
    }
  }

  Future<void> clear() => _storage.deleteAll();
}

@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(Ref ref) {
  return SecureStorageService(const FlutterSecureStorage());
}
