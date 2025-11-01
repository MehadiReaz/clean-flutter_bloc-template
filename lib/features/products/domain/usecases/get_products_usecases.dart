import 'package:injectable/injectable.dart';

import '../../../../core/network/api_result.dart';
import '../entities/entities.dart';
import '../repository/product_repository.dart';

@injectable
class GetProductsUseCase {
  final ProductRepository _repository;

  GetProductsUseCase(this._repository);

  Future<ApiResult<List<ProductListEntity>>> call() async {
    return await _repository.getProducts();
  }
}