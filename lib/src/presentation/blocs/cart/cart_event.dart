import 'package:equatable/equatable.dart';
import '../../../data/models/cart_item_model.dart';

/// Base class for cart events used by [CartBloc].
abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Load persisted cart items from storage.
class LoadCart extends CartEvent {}

/// Add an item to the cart (or increase its quantity).
class AddToCart extends CartEvent {
  final CartItemModel item;
  AddToCart(this.item);
  @override
  List<Object?> get props => [item];
}

/// Remove an item completely from the cart by product id.
class RemoveFromCart extends CartEvent {
  final int productId;
  RemoveFromCart(this.productId);
  @override
  List<Object?> get props => [productId];
}

/// Increase the quantity of a cart item.
class IncrementItem extends CartEvent {
  final int productId;
  IncrementItem(this.productId);
  @override
  List<Object?> get props => [productId];
}

/// Decrease the quantity of a cart item.
class DecrementItem extends CartEvent {
  final int productId;
  DecrementItem(this.productId);
  @override
  List<Object?> get props => [productId];
}

/// Place the current order (clears the cart and creates an OrderModel).
class PlaceOrder extends CartEvent {}

/// Clear the current cart without placing an order.
class ClearCart extends CartEvent {}
