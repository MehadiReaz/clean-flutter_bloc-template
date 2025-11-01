import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../../core/constants/api_constants.dart';
import '../../models/product_list_response_model.dart';

part 'product_remote_datasource.g.dart';

@RestApi()
abstract class ProductRemoteDataSource {
  @factoryMethod
  factory ProductRemoteDataSource(Dio dio) = _ProductRemoteDataSource;

  @GET(ApiConstants.getProducts)
  Future<ProductListResponseModel> getProducts(
    @Query('limit') int limit,
    @Query('skip') int skip,
  );
}