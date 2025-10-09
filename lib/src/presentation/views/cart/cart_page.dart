import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/cart/cart_bloc.dart';
import '../../blocs/cart/cart_event.dart';
import '../../blocs/cart/cart_state.dart';
import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_state.dart';
import '../../blocs/orders/orders_bloc.dart';
import '../../blocs/orders/orders_event.dart';
import '../layout/main_layout.dart';

/// Cart page widget displaying the user's shopping cart.
/// 
/// This page allows users to view cart items, modify quantities,
/// remove items, and place orders. It also displays the total cost
/// and provides order placement functionality.
class CartPage extends StatelessWidget {
  /// Creates a new [CartPage] instance.
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartOrderPlaced) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Show errors from CartBloc (for example: when increment is blocked by stock)
        if (state is CartError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cart'),
        ),
        body: LayoutBuilder(builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          if (isLandscape) {
            // Two-column layout: list (2/3) and summary (1/3)
            return Row(children: [
              Expanded(
                flex: 2,
                child: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
                  if (state is CartLoading) return const Center(child: CircularProgressIndicator());
                  if (state is CartLoaded) {
                    if (state.items.isEmpty) return const Center(child: Text('Your cart is empty'));
                    return ListView.builder(
                      itemCount: state.items.length,
                      itemBuilder: (context, idx) {
                        final it = state.items[idx];
                        return ListTile(
                          key: ValueKey(it.productId),
                          leading: Image.network(it.image, width: 50, height: 50, fit: BoxFit.cover),
                          title: Text(it.title),
                          subtitle: Text('\$${it.price}'),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(onPressed: () => context.read<CartBloc>().add(DecrementItem(it.productId)), icon: const Icon(Icons.remove)),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)), child: Text('${it.quantity}', style: const TextStyle(fontWeight: FontWeight.bold))),
                            BlocBuilder<ProductBloc, ProductState>(builder: (context, pState) {
                              int available = 9999;
                              if (pState is ProductLoaded) {
                                final matches = pState.products.where((p) => p.id == it.productId);
                                if (matches.isNotEmpty) available = matches.first.stock;
                              }
                              final atMax = it.quantity >= available;
                              return IconButton(onPressed: atMax ? null : () => context.read<CartBloc>().add(IncrementItem(it.productId)), icon: const Icon(Icons.add), color: atMax ? Colors.grey : null);
                            }),
                            IconButton(onPressed: () => context.read<CartBloc>().add(RemoveFromCart(it.productId)), icon: const Icon(Icons.delete)),
                          ]),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ),
              Expanded(
                flex: 1,
                child: Padding(padding: const EdgeInsets.all(16.0), child: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
                  if (state is CartLoaded) {
                    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Total: \$${state.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: () {
                        context.read<CartBloc>().add(PlaceOrder());
                        context.read<OrdersBloc>().add(LoadOrders());
                      }, child: const Text('Place Order'))
                    ]);
                  }
                  return const SizedBox.shrink();
                })),
              )
            ]);
          }

          // Portrait (original) layout
          return Column(children: [
            Expanded(child: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
              if (state is CartLoading) return const Center(child: CircularProgressIndicator());
              if (state is CartLoaded) {
                if (state.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 64),
                        const SizedBox(height: 12),
                        Text('Your cart is empty', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('Add products to your cart to get started.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            // Navigate back to main layout / home tab to browse products
                            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainLayoutPage()));
                          },
                          child: const Text('Browse products'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: state.items.length,
                  itemBuilder: (context, idx) {
                    final it = state.items[idx];
                    return ListTile(
                      key: ValueKey(it.productId),
                      leading: Image.network(it.image, width: 50, height: 50, fit: BoxFit.cover),
                      title: Text(it.title),
                      subtitle: Text('\$${it.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => context.read<CartBloc>().add(DecrementItem(it.productId)),
                            icon: const Icon(Icons.remove),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${it.quantity}', // Quantity displayed correctly
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          // Check product stock from ProductBloc to prevent exceeding available stock
                          BlocBuilder<ProductBloc, ProductState>(builder: (context, pState) {
                            int available = 9999;
                            if (pState is ProductLoaded) {
                              final matches = pState.products.where((p) => p.id == it.productId);
                              if (matches.isNotEmpty) available = matches.first.stock;
                            }
                            final atMax = it.quantity >= available;
                            return IconButton(
                              onPressed: atMax
                                  ? () {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot add more than available stock')));
                                    }
                                  : () => context.read<CartBloc>().add(IncrementItem(it.productId)),
                              icon: const Icon(Icons.add),
                              color: atMax ? Colors.grey : null,
                            );
                          }),
                          IconButton(
                            onPressed: () => context.read<CartBloc>().add(RemoveFromCart(it.productId)),
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            })),
            Padding(padding: const EdgeInsets.all(16.0), child: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
              if (state is CartLoaded) {
                return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Total: \$${state.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18)),
                  ElevatedButton(onPressed: () {
                    context.read<CartBloc>().add(PlaceOrder());
                    context.read<OrdersBloc>().add(LoadOrders());
                  }, child: const Text('Place Order'))
                ]);
              }
              return const SizedBox.shrink();
            }))
          ]);
        }),
      ),
    );
  }
}
