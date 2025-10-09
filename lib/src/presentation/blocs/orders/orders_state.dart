import 'package:equatable/equatable.dart';
import '../../../data/models/order_model.dart';

/// Base state for orders BLoC.
abstract class OrdersState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Loading state while orders are being fetched from storage.
class OrdersLoading extends OrdersState {}

/// Loaded state containing persisted orders.
class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;
  OrdersLoaded(this.orders);
  @override
  List<Object?> get props => [orders];
}

/// Error state with descriptive message.
class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
  @override
  List<Object?> get props => [message];
}
