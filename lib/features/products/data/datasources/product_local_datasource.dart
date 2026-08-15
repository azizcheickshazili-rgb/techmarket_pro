import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/product_model.dart';

/// Cache local (Hive) des produits — c'est ce qui permet le mode
/// hors-ligne : si le réseau est indisponible, on sert la dernière
/// liste connue plutôt qu'un écran vide.
abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
  Future<ProductModel?> getCachedProductById(int id);
  Future<DateTime?> getLastSyncTime();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  Box<Map<dynamic, dynamic>> get _box => Hive.box<Map<dynamic, dynamic>>(HiveService.productsBox);
  Box<dynamic> get _metaBox => Hive.box<dynamic>(HiveService.metaBox);

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      await _box.clear();
      final Map<String, Map<String, dynamic>> entries = {
        for (final p in products) p.id.toString(): p.toCacheJson(),
      };
      await _box.putAll(entries);
      await _metaBox.put('products_last_sync', DateTime.now().toIso8601String());
    } catch (e) {
      throw CacheException('Impossible de mettre en cache les produits: $e');
    }
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      return _box.values.map((e) => ProductModel.fromCacheJson(e)).toList();
    } catch (e) {
      throw CacheException('Cache produits corrompu: $e');
    }
  }

  @override
  Future<ProductModel?> getCachedProductById(int id) async {
    final Map<dynamic, dynamic>? raw = _box.get(id.toString());
    if (raw == null) return null;
    return ProductModel.fromCacheJson(raw);
  }

  @override
  Future<DateTime?> getLastSyncTime() async {
    final String? iso = _metaBox.get('products_last_sync') as String?;
    return iso == null ? null : DateTime.tryParse(iso);
  }
}
