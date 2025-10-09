import 'package:equatable/equatable.dart';

/// Base class for events used by [OrdersBloc].
abstract class OrdersEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Load persisted orders from storage.
class LoadOrders extends OrdersEvent {}

/// Clear all stored orders (developer action / debug).
class ClearOrders extends OrdersEvent {}
