import 'product_list_entity.dart';

class ProductListResponseEntity {
  final List<ProductListEntity> products;
  final int total;
  final int skip;
  final int limit;

  const ProductListResponseEntity({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });
}