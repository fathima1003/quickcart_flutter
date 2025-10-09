import 'package:equatable/equatable.dart';
import '../../../data/models/cart_item_model.dart';

/// Base state for cart BLoC.
abstract class CartState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Loading state while cart is being read from storage.
class CartLoading extends CartState {}

/// Loaded state containing the persisted cart items.
class CartLoaded extends CartState {
  final List<CartItemModel> items;
  CartLoaded(this.items);

  /// Computes the total value of items in the cart.
  double get total => items.fold(0, (s, i) => s + i.price * i.quantity);

  @override
  List<Object?> get props => [items];
}

/// Error state with a descriptive message.
class CartError extends CartState {
  final String message;
  CartError(this.message);
  @override
  List<Object?> get props => [message];
}

/// State emitted after an order has been placed (used to show feedback).
class CartOrderPlaced extends CartState {
  final String message;
  CartOrderPlaced(this.message);
  @override
  List<Object?> get props => [message];
}
