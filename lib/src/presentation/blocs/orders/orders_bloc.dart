import 'package:bloc/bloc.dart';
import 'package:hive/hive.dart';
import 'orders_event.dart';
import 'orders_state.dart';
import '../../../data/models/order_model.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final Box<OrderModel> orderBox;
  OrdersBloc(this.orderBox) : super(OrdersLoading()) {
    on<LoadOrders>(_onLoad);
    on<ClearOrders>(_onClearOrders);
  }

  Future<void> _onLoad(LoadOrders event, Emitter<OrdersState> emit) async {
    final items = orderBox.values.toList();
    emit(OrdersLoaded(items));
  }

  Future<void> _onClearOrders(ClearOrders event, Emitter<OrdersState> emit) async {
    await orderBox.clear();
    emit(OrdersLoaded(const []));
  }
}
