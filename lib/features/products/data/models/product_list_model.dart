import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/product_list_entity.dart';

part 'product_list_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ProductListModel extends ProductListEntity {
  const ProductListModel({
    required super.id,
    required super.title,
    required super.price,
    required super.thumbnail,
    required super.category,
    required super.brand, required super.discountPercentage, required super.rating,
  });

  factory ProductListModel.fromJson(Map<String, dynamic> json) =>
      _$ProductListModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListModelToJson(this);
}
