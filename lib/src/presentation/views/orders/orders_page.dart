import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../blocs/orders/orders_bloc.dart';
import '../../blocs/orders/orders_event.dart';
import '../../blocs/orders/orders_state.dart';
import 'order_detail_page.dart';

/// Orders page widget displaying the user's order history.
/// 
/// This page shows a list of all placed orders with basic information
/// and allows users to navigate to detailed order views.
class OrdersPage extends StatefulWidget {
  /// Creates a new [OrdersPage] instance.
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(LoadOrders());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: BlocBuilder<OrdersBloc, OrdersState>(builder: (context, state) {
        if (state is OrdersLoading) return const Center(child: CircularProgressIndicator());
        if (state is OrdersLoaded) {
          if (state.orders.isEmpty) return const Center(child: Text('No orders yet'));
          return ListView.builder(
            itemCount: state.orders.length,
            itemBuilder: (context, idx) {
              final o = state.orders[idx];
              return ListTile(
                title: Text('Order ${o.id}'),
                subtitle: Text('Items: ${o.items.length} - Total: \$${o.total.toStringAsFixed(2)}'),
                trailing: Text(DateFormat('dd MMM yyyy hh.mm a').format(o.placedAt.toLocal())),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => OrderDetailPage(order: o),
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }
}
