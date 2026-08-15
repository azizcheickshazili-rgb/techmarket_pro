import 'package:hive/hive.dart';
import '../../../../core/storage/hive_service.dart';

/// Bonus : favoris persistés localement (survivent au redémarrage de
/// l'app), indépendamment de toute connexion réseau.
class FavoritesLocalDataSource {
  Box<String> get _box => Hive.box<String>(HiveService.favoritesBox);

  Set<int> getFavoriteIds() => _box.values.map(int.parse).toSet();

  Future<void> toggle(int productId) async {
    final String key = productId.toString();
    if (_box.containsKey(key)) {
      await _box.delete(key);
    } else {
      await _box.put(key, key);
    }
  }
}
