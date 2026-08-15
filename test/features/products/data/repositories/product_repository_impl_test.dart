import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:techmarket_pro/core/error/exceptions.dart';
import 'package:techmarket_pro/core/error/failures.dart';
import 'package:techmarket_pro/core/network/network_info.dart';
import 'package:techmarket_pro/features/products/data/datasources/product_local_datasource.dart';
import 'package:techmarket_pro/features/products/data/datasources/product_remote_datasource.dart';
import 'package:techmarket_pro/features/products/data/models/product_model.dart';
import 'package:techmarket_pro/features/products/data/repositories/product_repository_impl.dart';

class MockProductRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockProductLocalDataSource extends Mock implements ProductLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late ProductRepositoryImpl repository;
  late MockProductRemoteDataSource remote;
  late MockProductLocalDataSource local;
  late MockNetworkInfo networkInfo;

  final ProductModel tProduct = const ProductModel(
    id: 1,
    title: 'RTX Laptop',
    description: 'A powerful gaming laptop',
    price: 1200,
    discountPercentage: 10,
    rating: 4.5,
    stock: 5,
    category: 'laptops',
    brand: 'TechCo',
    thumbnail: 'https://example.com/thumb.jpg',
    images: ['https://example.com/1.jpg'],
  );
  final List<ProductModel> tProductList = [tProduct];

  setUp(() {
    remote = MockProductRemoteDataSource();
    local = MockProductLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = ProductRepositoryImpl(remote: remote, local: local, networkInfo: networkInfo);
  });

  group('getProducts', () {
    test(
      'quand le réseau est disponible, va chercher les données distantes, '
      'les met en cache et les retourne (Right)',
      () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => true);
        when(() => remote.getProducts()).thenAnswer((_) async => tProductList);
        when(() => local.cacheProducts(any())).thenAnswer((_) async {});

        final result = await repository.getProducts();

        expect(result, Right<Failure, List<ProductModel>>(tProductList));
        verify(() => remote.getProducts()).called(1);
        verify(() => local.cacheProducts(tProductList)).called(1);
      },
    );

    test(
      'quand le réseau est indisponible mais un cache existe, retourne '
      'les données en cache (Right) sans appeler le réseau',
      () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);
        when(() => local.getCachedProducts()).thenAnswer((_) async => tProductList);

        final result = await repository.getProducts();

        expect(result, Right<Failure, List<ProductModel>>(tProductList));
        verifyNever(() => remote.getProducts());
        verify(() => local.getCachedProducts()).called(1);
      },
    );

    test(
      'quand le réseau est indisponible et le cache est vide, retourne '
      'un NetworkFailure (Left)',
      () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);
        when(() => local.getCachedProducts()).thenAnswer((_) async => []);

        final result = await repository.getProducts();

        expect(result, isA<Left<Failure, List<ProductModel>>>());
        result.match(
          (failure) => expect(failure, isA<NetworkFailure>()),
          (_) => fail('devait retourner un Left(NetworkFailure)'),
        );
      },
    );

    test(
      'quand l\'appel distant échoue (ServerException) mais un cache existe, '
      'se replie sur le cache (Right) plutôt que de propager l\'erreur',
      () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => true);
        when(() => remote.getProducts()).thenThrow(const ServerException('Erreur 500'));
        when(() => local.getCachedProducts()).thenAnswer((_) async => tProductList);

        final result = await repository.getProducts();

        expect(result, Right<Failure, List<ProductModel>>(tProductList));
      },
    );
  });

  group('getProductById', () {
    test('retourne le produit distant quand le réseau est disponible', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.getProductById(1)).thenAnswer((_) async => tProduct);

      final result = await repository.getProductById(1);

      expect(result, Right<Failure, ProductModel>(tProduct));
    });

    test('se replie sur le cache quand le réseau est indisponible', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => local.getCachedProductById(1)).thenAnswer((_) async => tProduct);

      final result = await repository.getProductById(1);

      expect(result, Right<Failure, ProductModel>(tProduct));
      verifyNever(() => remote.getProductById(any()));
    });
  });
}
