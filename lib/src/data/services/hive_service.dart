import 'package:hive_flutter/hive_flutter.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

/// Simple wrapper around Hive box operations used by the app.
///
/// Provides convenience methods for clearing cart and orders.
class HiveService {
  /// Clears all app boxes (cart and orders).
  static Future<void> clearAllData() async {
    final cartBox = await Hive.openBox<CartItemModel>('cartBox');
    final orderBox = await Hive.openBox<OrderModel>('orderBox');
    
    await cartBox.clear();
    await orderBox.clear();
  }
  
  /// Clears only the cart box.
  static Future<void> clearCart() async {
    final cartBox = await Hive.openBox<CartItemModel>('cartBox');
    await cartBox.clear();
  }
  
  /// Clears only the orders box.
  static Future<void> clearOrders() async {
    final orderBox = await Hive.openBox<OrderModel>('orderBox');
    await orderBox.clear();
  }
}
