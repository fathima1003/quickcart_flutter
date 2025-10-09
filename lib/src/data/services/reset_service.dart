import 'package:hive_flutter/hive_flutter.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

/// Utilities used during development to clear persisted data.
class ResetService {
  /// Clears all stored boxes used by the app (cart and orders).
  ///
  /// This is primarily intended for development and testing.
  static Future<void> clearAllData() async {
    final cartBox = await Hive.openBox<CartItemModel>('cartBox');
    final orderBox = await Hive.openBox<OrderModel>('orderBox');
    
    await cartBox.clear();
    await orderBox.clear();
  }
}
