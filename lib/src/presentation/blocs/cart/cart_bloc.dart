import 'package:bloc/bloc.dart';
import 'package:hive/hive.dart';
import 'cart_event.dart';
import 'cart_state.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/order_model.dart';
import '../../../core/notification_service.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final Box<CartItemModel> cartBox;
  final Box<OrderModel> orderBox;
  final void Function(int productId, int delta)? onStockChange;
  // Optional callback to query current available stock for a product.
  // Return null if unknown.
  final int? Function(int productId)? getStock;

  CartBloc({required this.cartBox, required this.orderBox, this.onStockChange, this.getStock}) : super(CartLoading()) {
    on<LoadCart>(_onLoad);
    on<AddToCart>(_onAdd);
    on<RemoveFromCart>(_onRemove);
    on<IncrementItem>(_onIncrement);
    on<DecrementItem>(_onDecrement);
    on<PlaceOrder>(_onPlaceOrder);
    on<ClearCart>(_onClearCart);
  }

  Future<void> _onLoad(LoadCart event, Emitter<CartState> emit) async {
    final items = cartBox.values
        .map((e) => e.copy()) // emit new instances
        .toList();
    emit(CartLoaded(List.from(items)));
  }

  Future<void> _onAdd(AddToCart event, Emitter<CartState> emit) async {
    final pid = event.item.productId;
    final existing = cartBox.get(pid.toString());
    final available = getStock?.call(pid);

    // If we know available stock, ensure we don't exceed it when adding
    if (available != null) {
      final currentInCart = existing?.quantity ?? 0;
      if (currentInCart + event.item.quantity > available) {
        emit(CartError('Only $available item(s) available'));
        return;
      }
    }

    if (existing != null) {
      existing.quantity += event.item.quantity;
      await existing.save();
    } else {
      await cartBox.put(pid.toString(), event.item);
    }

    final items = cartBox.values.map((e) => e.copy()).toList();
    emit(CartLoaded(List.from(items)));
  }

  Future<void> _onRemove(RemoveFromCart event, Emitter<CartState> emit) async {
    final item = cartBox.get(event.productId.toString());
    if (item != null) {
      await cartBox.delete(event.productId.toString());
      final items = cartBox.values.map((e) => e.copy()).toList();
      emit(CartLoaded(List.from(items)));
    }
  }

  Future<void> _onIncrement(IncrementItem event, Emitter<CartState> emit) async {
    final item = cartBox.get(event.productId.toString());
    if (item != null) {
      // Check available stock (if callback provided)
      final available = getStock?.call(item.productId);
      if (available != null && item.quantity + 1 > available) {
        emit(CartError('Only $available item(s) available'));
        return;
      }

      item.quantity += 1;
      await item.save();
      final items = cartBox.values.map((e) => e.copy()).toList();
      emit(CartLoaded(List.from(items)));
    }
  }

  Future<void> _onDecrement(DecrementItem event, Emitter<CartState> emit) async {
    final item = cartBox.get(event.productId.toString());
    if (item != null) {
      if (item.quantity > 1) {
        item.quantity -= 1;
        await item.save();
      } else {
        await cartBox.delete(event.productId.toString());
      }
      final items = cartBox.values.map((e) => e.copy()).toList();
      emit(CartLoaded(items));
    }
  }

  Future<void> _onPlaceOrder(PlaceOrder event, Emitter<CartState> emit) async {
    final items = cartBox.values.toList();
    if (items.isEmpty) return;
    final total = items.fold(0.0, (s, i) => s + i.price * i.quantity);
    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch,
      items: items,
      total: total,
      placedAt: DateTime.now(),
    );
    await orderBox.put(order.id.toString(), order);
    // Reduce product stock only when order is placed
    for (final it in items) {
      onStockChange?.call(it.productId, -it.quantity);
    }

    await cartBox.clear();
    // Show a local notification to inform the user
    await NotificationService.instance.showOrderPlacedNotification(order.id, order.total);
    emit(CartOrderPlaced('Order placed successfully'));
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    await cartBox.clear();
    await orderBox.clear();
    emit(CartLoaded(const []));
  }
}

