import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.category,
    required this.brand,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String category;
  final String brand;
  final String thumbnail;
  final List<String> images;

  double get discountedPrice => price - (price * discountPercentage / 100);

  @override
  List<Object?> get props => [id, title, description, price, category, brand, thumbnail];
}
