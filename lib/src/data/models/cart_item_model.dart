import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cart_item_model.g.dart';

/// Data model representing a cart item.
/// 
/// This model is used for both Hive local storage and JSON serialization.
/// It represents a product that has been added to the user's shopping cart
/// with a specific quantity.
@HiveType(typeId: 1)
@JsonSerializable()
class CartItemModel extends HiveObject {
  @HiveField(0)
  final int productId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final double price;

  @HiveField(4)
  int quantity;

  /// Creates a new [CartItemModel] instance.
  /// 
  /// All parameters are required.
  CartItemModel({
    required this.productId,
    required this.title,
    required this.image,
    required this.price,
    required this.quantity,
  });

  /// Creates a [CartItemModel] from a JSON map.
  factory CartItemModel.fromJson(Map<String, dynamic> json) =>
      _$CartItemModelFromJson(json);

  /// Converts this [CartItemModel] to a JSON map.
  Map<String, dynamic> toJson() => _$CartItemModelToJson(this);

  /// Creates a copy of this [CartItemModel] with the same values.
  /// 
  /// This is used by the BLoC pattern to ensure immutability
  /// when emitting state changes.
  CartItemModel copy() {
    return CartItemModel(
      productId: productId,
      title: title,
      image: image,
      price: price,
      quantity: quantity,
    );
  }
}

