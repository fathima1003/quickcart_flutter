import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';

part 'product_model.g.dart';

/// Data model representing a product in the store.
/// 
/// This model is used for both Hive local storage and JSON serialization.
/// It represents a product with all its details including pricing,
/// description, category, and stock information.
@HiveType(typeId: 0)
@JsonSerializable()
class ProductModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final String image;

  @HiveField(6)
  final double rating;

  @HiveField(7)
  int stock;

  /// Creates a new [ProductModel] instance.
  /// 
  /// All parameters are required except for [stock] which can be modified
  /// after creation to reflect inventory changes.
  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.stock,
  });

  /// Creates a [ProductModel] from a JSON map.
  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  /// Converts this [ProductModel] to a JSON map.
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  /// Creates a copy of this [ProductModel] with the same values.
  /// 
  /// This is used by the BLoC pattern to ensure immutability
  /// when emitting state changes.
  ProductModel copyWith({
    int? id,
    String? title,
    double? price,
    String? description,
    String? category,
    String? image,
    double? rating,
    int? stock,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      description: description ?? this.description,
      category: category ?? this.category,
      image: image ?? this.image,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
    );
  }
}
