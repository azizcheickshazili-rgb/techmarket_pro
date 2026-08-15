import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(int id);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final Response<dynamic> response =
          await _dio.get<dynamic>(ApiConstants.products, queryParameters: {'limit': 30});
      final List<dynamic> list = (response.data as Map<String, dynamic>)['products'] as List<dynamic>;
      return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Impossible de charger les produits', statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>('${ApiConstants.productDetail}$id');
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Produit introuvable', statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final Response<dynamic> response =
          await _dio.get<dynamic>(ApiConstants.searchProducts, queryParameters: {'q': query});
      final List<dynamic> list = (response.data as Map<String, dynamic>)['products'] as List<dynamic>;
      return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Recherche impossible', statusCode: e.response?.statusCode);
    }
  }
}
