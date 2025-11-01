
import '../../../../core/network/api_result.dart';
import '../entities/entities.dart';

abstract class ProductRepository {
  // Define your method signatures for product data operations here

  Future<ApiResult<List<ProductListEntity>>> getProducts();
  // Future<ApiResult<ProductDetailEntity>> getProductById(int id);
}