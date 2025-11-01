import 'package:injectable/injectable.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception_handler.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repository/product_repository.dart';
import '../datasources/remote/product_remote_datasource.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl(this._remoteDataSource);

  @override
  Future<ApiResult<List<ProductListEntity>>> getProducts() async {
    try {
      final response = await _remoteDataSource.getProducts(
        1, // You can modify limit as needed
        15,  // You can modify skip as needed
      );
      return Success(response.products);
    } catch (e) {
      return NetworkExceptionHandler.handleException(e);
    }
  }
}