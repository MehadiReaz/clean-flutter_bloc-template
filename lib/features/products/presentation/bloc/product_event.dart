import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  final int limit;
  final int offset;

  const LoadProducts({
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [limit, offset];
}

class RefreshProducts extends ProductEvent {
  final int limit;

  const RefreshProducts({this.limit = 20});

  @override
  List<Object?> get props => [limit];
}

class LoadMoreProducts extends ProductEvent {
  final int limit;
  final int offset;

  const LoadMoreProducts({
    required this.limit,
    required this.offset,
  });

  @override
  List<Object?> get props => [limit, offset];
}