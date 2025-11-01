import 'package:equatable/equatable.dart';

import '../../domain/entities/entities.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductLoaded extends ProductState {
  final List<ProductListEntity> products;
  final bool hasReachedMax;
  final int currentOffset;

  const ProductLoaded({
    required this.products,
    this.hasReachedMax = false,
    this.currentOffset = 0,
  });

  ProductLoaded copyWith({
    List<ProductListEntity>? products,
    bool? hasReachedMax,
    int? currentOffset,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentOffset: currentOffset ?? this.currentOffset,
    );
  }

  @override
  List<Object?> get props => [products, hasReachedMax, currentOffset];
}

class ProductError extends ProductState {
  final String message;
  final int? statusCode;

  const ProductError({
    required this.message,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, statusCode];
}