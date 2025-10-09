import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import '../../domain/entities/product.dart';
import '../../data/models/order_model.dart';
import '../views/layout/main_layout.dart';
import '../views/home/home_page.dart';
import '../views/cart/cart_page.dart';
import '../views/orders/orders_page.dart';
import '../views/orders/order_detail_page.dart';
import '../views/product/product_detail_page.dart';

part 'app_router.gr.dart';

/// Application router configuration using auto_route.
/// 
/// This router defines all the navigation routes for the application,
/// including the main layout with bottom navigation and individual pages.
@MaterialAutoRouter(
  replaceInRouteName: 'Page,Route',
  routes: [
    AutoRoute(
      page: MainLayoutPage,
      initial: true,
      children: [
        AutoRoute(page: HomePage, path: 'home'),
        AutoRoute(page: CartPage, path: 'cart'),
        AutoRoute(page: OrdersPage, path: 'orders'),
      ],
    ),
    AutoRoute(page: ProductDetailPage, path: '/product/:id'),
    AutoRoute(page: OrderDetailPage, path: '/order/:id'),
  ],
)
class AppRouter extends _$AppRouter {}
