import 'base_product_entity.dart';

class ProductListEntity extends BaseProductEntity {
  final String category;
  final double discountPercentage;
  final double rating;
  final String brand;

  const ProductListEntity({
    required super.id,
    required super.title,
    required super.price,
    required super.thumbnail,
    required this.category,
    required this.discountPercentage,
    required this.rating,
    required this.brand,
  });

  @override
  List<Object?> get props =>
      super.props + [category, discountPercentage, rating, brand];
}