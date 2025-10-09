import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../home/home_page.dart';
import '../cart/cart_page.dart';
import '../orders/orders_page.dart';
import '../settings/settings_page.dart';
import '../../blocs/orders/orders_bloc.dart';
import '../../blocs/orders/orders_event.dart';
import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_event.dart';

/// Main layout widget that provides bottom navigation.
/// 
/// This widget serves as the root layout for the application,
/// providing bottom navigation between the main sections:
/// Home, Cart, and Orders.
class MainLayoutPage extends StatefulWidget {
  /// Creates a new [MainLayoutPage] instance.
  const MainLayoutPage({super.key});

  @override
  State<MainLayoutPage> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayoutPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuickCart'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'reset') {
                // Dispatch reset stock and clear orders
                context.read<ProductBloc>().add(ResetStock());
                context.read<OrdersBloc>().add(ClearOrders());
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Orders cleared and stock reset')));
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reset', child: Text('Reset stock & clear orders')),
            ],
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomePage(),
          CartPage(),
          OrdersPage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Builds the bottom navigation bar with navigation items.
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
}
