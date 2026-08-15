import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Implémente la stratégie "cache-first avec fallback réseau" :
///  - en ligne : va chercher les données fraîches, les met en cache, les
///    renvoie ;
///  - hors-ligne (ou erreur réseau) : sert le cache s'il existe, sinon
///    renvoie un [NetworkFailure] explicite.
/// C'est cette classe qui est couverte par les tests unitaires ci-dessous.
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required ProductRemoteDataSource remote,
    required ProductLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;
  final NetworkInfo _networkInfo;

  @override
  Future<Result<List<Product>>> getProducts({bool forceRemote = false}) async {
    final bool online = await _networkInfo.isConnected;

    if (online) {
      try {
        final List<ProductModel> products = await _remote.getProducts();
        await _local.cacheProducts(products);
        return Right(products);
      } on ServerException catch (e) {
        return _fallbackToCache(ServerFailure(e.message));
      } catch (e) {
        return _fallbackToCache(UnknownFailure('$e'));
      }
    }

    return _fallbackToCache(const NetworkFailure());
  }

  Future<Result<List<Product>>> _fallbackToCache(Failure originalFailure) async {
    try {
      final List<ProductModel> cached = await _local.getCachedProducts();
      if (cached.isNotEmpty) {
        return Right(cached);
      }
      return Left(originalFailure);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Result<Product>> getProductById(int id) async {
    if (await _networkInfo.isConnected) {
      try {
        final ProductModel product = await _remote.getProductById(id);
        return Right(product);
      } on ServerException catch (e) {
        return _fallbackDetail(id, ServerFailure(e.message));
      } catch (e) {
        return _fallbackDetail(id, UnknownFailure('$e'));
      }
    }
    return _fallbackDetail(id, const NetworkFailure());
  }

  Future<Result<Product>> _fallbackDetail(int id, Failure originalFailure) async {
    final ProductModel? cached = await _local.getCachedProductById(id);
    if (cached != null) return Right(cached);
    return Left(originalFailure);
  }

  @override
  Future<Result<List<Product>>> searchProducts(String query) async {
    if (!await _networkInfo.isConnected) {
      // La recherche nécessite le réseau ; on filtre tout de même le cache
      // localement pour offrir une expérience dégradée mais utile.
      final List<ProductModel> cached = await _local.getCachedProducts();
      final List<ProductModel> filtered = cached
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
      if (filtered.isNotEmpty) return Right(filtered);
      return const Left(NetworkFailure('Recherche indisponible hors-ligne (aucun résultat en cache).'));
    }
    try {
      final List<ProductModel> results = await _remote.searchProducts(query);
      return Right(results);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('$e'));
    }
  }
}
