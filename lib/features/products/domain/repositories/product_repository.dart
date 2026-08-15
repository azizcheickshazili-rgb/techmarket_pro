import '../../../../core/utils/result.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  /// [forceRemote] permet un pull-to-refresh explicite.
  Future<Result<List<Product>>> getProducts({bool forceRemote = false});
  Future<Result<Product>> getProductById(int id);
  Future<Result<List<Product>>> searchProducts(String query);
}
