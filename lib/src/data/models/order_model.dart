import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'cart_item_model.dart';

part 'order_model.g.dart';

/// Data model representing a customer order.
/// 
/// This model contains all the necessary information about an order
/// including the items purchased, total amount, and order timestamp.
/// It's used for both Hive local storage and JSON serialization.
@HiveType(typeId: 2)
@JsonSerializable()
class OrderModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final List<CartItemModel> items;

  @HiveField(2)
  final double total;

  @HiveField(3)
  final DateTime placedAt;

  /// Creates a new [OrderModel] instance.
  /// 
  /// All parameters are required.
  OrderModel({
    required this.id,
    required this.items,
    required this.total,
    required this.placedAt,
  });

  /// Creates an [OrderModel] from a JSON map.
  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  /// Converts this [OrderModel] to a JSON map.
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  /// Creates a copy of this [OrderModel] with the same values.
  OrderModel copyWith({
    int? id,
    List<CartItemModel>? items,
    double? total,
    DateTime? placedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      total: total ?? this.total,
      placedAt: placedAt ?? this.placedAt,
    );
  }
}
