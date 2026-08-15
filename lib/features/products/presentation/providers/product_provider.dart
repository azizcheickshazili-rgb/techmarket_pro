import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_product_detail_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((ref) {
  return ProductRemoteDataSourceImpl(ref.watch(dioClientProvider).dio);
});

final productLocalDataSourceProvider = Provider<ProductLocalDataSource>((ref) {
  return ProductLocalDataSourceImpl();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    remote: ref.watch(productRemoteDataSourceProvider),
    local: ref.watch(productLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getProductsUseCaseProvider = Provider((ref) => GetProductsUseCase(ref.watch(productRepositoryProvider)));
final getProductDetailUseCaseProvider =
    Provider((ref) => GetProductDetailUseCase(ref.watch(productRepositoryProvider)));
final searchProductsUseCaseProvider =
    Provider((ref) => SearchProductsUseCase(ref.watch(productRepositoryProvider)));

/// État de la liste produits : données + info "servi depuis le cache".
class ProductListState {
  const ProductListState({
    this.products = const [],
    this.isLoading = false,
    this.errorMessage,
    this.isServedFromCache = false,
  });

  final List<Product> products;
  final bool isLoading;
  final String? errorMessage;
  final bool isServedFromCache;

  ProductListState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? errorMessage,
    bool? isServedFromCache,
  }) {
    return ProductListState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isServedFromCache: isServedFromCache ?? this.isServedFromCache,
    );
  }
}

class ProductListNotifier extends StateNotifier<ProductListState> {
  ProductListNotifier(this._ref) : super(const ProductListState(isLoading: true)) {
    load();
  }

  final Ref _ref;

  Future<void> load({bool forceRemote = false}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final bool online = await _ref.read(networkInfoProvider).isConnected;
    final Result<List<Product>> result =
        await _ref.read(getProductsUseCaseProvider).call(forceRemote: forceRemote);

    result.match(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message),
      (products) => state = ProductListState(
        products: products,
        isLoading: false,
        isServedFromCache: !online,
      ),
    );
  }

  Future<void> refresh() => load(forceRemote: true);

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      return load();
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    final Result<List<Product>> result = await _ref.read(searchProductsUseCaseProvider).call(query.trim());
    result.match(
      (failure) => state = state.copyWith(isLoading: false, errorMessage: failure.message, products: []),
      (products) => state = state.copyWith(isLoading: false, products: products),
    );
  }
}

final productListProvider = StateNotifierProvider<ProductListNotifier, ProductListState>(
  (ref) => ProductListNotifier(ref),
);

final productDetailProvider = FutureProvider.family<Product, int>((ref, id) async {
  final Result<Product> result = await ref.watch(getProductDetailUseCaseProvider).call(id);
  return result.match((failure) => throw failure, (product) => product);
});

final connectivityStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(networkInfoProvider).onConnectivityChanged;
});
