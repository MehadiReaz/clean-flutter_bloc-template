import 'package:json_annotation/json_annotation.dart';

import 'product_list_model.dart';

part 'product_list_response_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ProductListResponseModel {
  @JsonKey(defaultValue: [])
  final List<ProductListModel> products;
  final int total;
  final int skip;
  final int limit;

  const ProductListResponseModel({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ProductListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListResponseModelToJson(this);
}
