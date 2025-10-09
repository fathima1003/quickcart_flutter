import 'package:equatable/equatable.dart';

/// Domain entity representing a product.
/// 
/// This is the core business entity that represents a product
/// in the domain layer. It contains all the essential product
/// information and business logic.
class Product extends Equatable {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int stock;

  /// Creates a new [Product] entity.
  /// 
  /// All parameters are required to create a valid product entity.
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.stock,
  });

  /// Creates a copy of this [Product] with updated values.
  /// 
  /// Only the [stock] parameter can be updated to reflect
  /// inventory changes while maintaining immutability.
  Product copyWith({int? stock}) {
    return Product(
      id: id,
      title: title,
      price: price,
      description: description,
      category: category,
      image: image,
      rating: rating,
      stock: stock ?? this.stock,
    );
  }

  @override
  List<Object?> get props => [id, title, price, description, category, image, rating, stock];
}
