import '../../../../core/utils/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetailUseCase {
  const GetProductDetailUseCase(this._repository);
  final ProductRepository _repository;

  Future<Result<Product>> call(int id) => _repository.getProductById(id);
}
