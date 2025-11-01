
import '../../domain/entities/entities.dart';

class ProductDetailsModel extends ProductDetailEntity {
  const ProductDetailsModel({
    required super.id,
    required super.title,
    required super.price,
    required super.thumbnail,
    required super.description,
    required super.category,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.tags,
    required super.brand,
    required super.sku,
    required super.weight,
    required super.dimensions,
    required super.warrantyInformation,
    required super.shippingInformation,
    required super.availabilityStatus,
    required super.reviews,
    required super.returnPolicy,
    required super.minimumOrderQuantity,
    required super.meta,
    required super.images,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      thumbnail: json['thumbnail'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      brand: json['brand'] ?? '',
      sku: json['sku'] ?? '',
      weight: (json['weight'] as num?)?.toInt() ?? 0,
      dimensions: DimensionsEntity(
        width: (json['dimensions']?['width'] as num?)?.toDouble() ?? 0.0,
        height: (json['dimensions']?['height'] as num?)?.toDouble() ?? 0.0,
        depth: (json['dimensions']?['depth'] as num?)?.toDouble() ?? 0.0,
      ),
      warrantyInformation: json['warrantyInformation'] ?? '',
      shippingInformation: json['shippingInformation'] ?? '',
      availabilityStatus: json['availabilityStatus'] ?? '',
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((r) => ReviewEntity(
                rating: r['rating'] ?? 0,
                comment: r['comment'] ?? '',
                date: DateTime.tryParse(r['date'] ?? '') ?? DateTime.now(),
                reviewerName: r['reviewerName'] ?? '',
                reviewerEmail: r['reviewerEmail'] ?? '',
              ))
          .toList(),
      returnPolicy: json['returnPolicy'] ?? '',
      minimumOrderQuantity: json['minimumOrderQuantity'] ?? 0,
      meta: MetaEntity(
        createdAt:
            DateTime.tryParse(json['meta']?['createdAt'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['meta']?['updatedAt'] ?? '') ?? DateTime.now(),
        barcode: json['meta']?['barcode'] ?? '',
        qrCode: json['meta']?['qrCode'] ?? '',
      ),
      images: List<String>.from(json['images'] ?? []),
    );
  }
}
