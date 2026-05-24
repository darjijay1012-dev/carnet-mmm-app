import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the backend JWT access + refresh tokens in the platform secure
/// keystore. The app authenticates against the backend's own JWT auth — there
/// is no Firebase token involved (see the API binding decision).
class TokenStorage {
  static const _kAccess = 'hh_access_token';
  static const _kRefresh = 'hh_refresh_token';

  final FlutterSecureStorage _storage;

  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _kAccess, value: accessToken);
    await _storage.write(key: _kRefresh, value: refreshToken);
  }

  Future<String?> readAccessToken() => _storage.read(key: _kAccess);

  Future<String?> readRefreshToken() => _storage.read(key: _kRefresh);

  Future<bool> hasSession() async =>
      (await readAccessToken())?.isNotEmpty ?? false;

  Future<void> clear() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
  }
}
