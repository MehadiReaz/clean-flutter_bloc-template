import 'package:equatable/equatable.dart';

class BaseProductEntity extends Equatable {
  final int id;
  final String title;
  final double price;
  final String thumbnail;

  const BaseProductEntity({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
  });

  @override
  List<Object?> get props => [id, title, price, thumbnail];
}