import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

/// Gère la persistance locale : profil utilisateur en cache (Hive) et
/// tokens JWT (secure storage). Permet de savoir si une session existe
/// déjà au démarrage, sans appel réseau.
abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> saveTokens({required String accessToken, required String refreshToken});
  Future<bool> hasValidSession();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._secureStorage);
  final SecureStorageService _secureStorage;

  Box<dynamic> get _metaBox => Hive.box<dynamic>(HiveService.metaBox);

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await _metaBox.put('current_user', user.toCacheJson());
    } catch (e) {
      throw CacheException('Impossible de sauvegarder le profil: $e');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final dynamic raw = _metaBox.get('current_user');
    if (raw == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) {
    return _secureStorage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  @override
  Future<bool> hasValidSession() async {
    final String? token = await _secureStorage.accessToken;
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> clearSession() async {
    await _secureStorage.clear();
    await _metaBox.delete('current_user');
  }
}
