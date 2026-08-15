import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage chiffré (Android Keystore / iOS Keychain) réservé aux données
/// sensibles : access token, refresh token. On évite volontairement de
/// stocker les tokens dans Hive en clair — bonne pratique de sécurité.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'tm_access_token';
  static const String _refreshTokenKey = 'tm_refresh_token';

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> get accessToken => _storage.read(key: _accessTokenKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
