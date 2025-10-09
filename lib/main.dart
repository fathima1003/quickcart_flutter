import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
// auto_route is available but not required in this file; avoid unused import
// import 'package:auto_route/auto_route.dart';

import 'src/data/models/product_model.dart';
import 'src/data/models/cart_item_model.dart';
import 'src/data/models/order_model.dart';
import 'src/data/datasources/product_remote_data_source.dart';
import 'src/data/repositories/product_repository_impl.dart';
import 'src/domain/usecases/get_products.dart';
import 'src/presentation/blocs/product/product_bloc.dart';
import 'src/presentation/blocs/product/product_event.dart';
import 'src/presentation/blocs/product/product_state.dart';
import 'src/presentation/blocs/theme/theme_cubit.dart';
import 'src/presentation/blocs/cart/cart_bloc.dart';
import 'src/presentation/blocs/cart/cart_event.dart';
import 'src/presentation/blocs/orders/orders_bloc.dart';
import 'src/presentation/views/layout/main_layout.dart';
import 'src/core/notification_service.dart';

/// Main entry point of the application.
/// 
/// Initializes Hive database, sets up dependency injection,
/// and starts the Flutter application with auto_route navigation.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());
  Hive.registerAdapter(CartItemModelAdapter());
  Hive.registerAdapter(OrderModelAdapter());
  final cartBox = await Hive.openBox<CartItemModel>('cartBox');
  final orderBox = await Hive.openBox<OrderModel>('orderBox');

  // Set up dependency injection
  final dio = Dio();
  final remote = ProductRemoteDataSourceImpl(dio);
  final repo = ProductRepositoryImpl(remote);
  final getProducts = GetProducts(repo);

  // Initialize notifications
  await NotificationService.instance.init();

  runApp(MyApp(
    getProducts: getProducts, 
    cartBox: cartBox, 
    orderBox: orderBox,
  ));
}

/// Main application widget.
/// 
/// Sets up the app with BLoC providers and auto_route navigation.
/// This widget is responsible for dependency injection and global
/// state management setup.
class MyApp extends StatelessWidget {
  /// Use case for fetching products.
  final GetProducts getProducts;
  
  /// Hive box for storing cart items locally.
  final Box<CartItemModel> cartBox;
  
  /// Hive box for storing orders locally.
  final Box<OrderModel> orderBox;

  /// Creates a new [MyApp] instance.
  /// 
  /// All parameters are required for dependency injection.
  const MyApp({
    super.key, 
    required this.getProducts, 
    required this.cartBox, 
    required this.orderBox,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize BLoCs
    final productBloc = ProductBloc(getProducts);
    final cartBloc = CartBloc(
      cartBox: cartBox,
      orderBox: orderBox,
      onStockChange: (id, delta) {
        productBloc.updateStock(id, delta);
      },
      // Query current stock from productBloc's state when available.
      getStock: (productId) {
        final state = productBloc.state;
        if (state is ProductLoaded) {
          final match = state.products.where((p) => p.id == productId);
          if (match.isNotEmpty) return match.first.stock;
        }
        return null;
      },
    );
    final ordersBloc = OrdersBloc(orderBox);

  const seed = Colors.teal;
  final colorScheme = ColorScheme.fromSeed(seedColor: seed);

    final theme = ThemeData.light(useMaterial3: true).copyWith(
      colorScheme: colorScheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        centerTitle: true,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colorScheme.onPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
        showUnselectedLabels: true,
        elevation: 8,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.06),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Colors.grey[900],
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogTheme(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.onSecondary,
      ),
      cardColor: colorScheme.surface,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(create: (_) => productBloc..add(LoadProducts())),
        BlocProvider<CartBloc>(create: (_) => cartBloc..add(LoadCart())),
        BlocProvider<OrdersBloc>(create: (_) => ordersBloc),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(builder: (context, mode) {
        return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'QuickCart',
        theme: theme,
  darkTheme: ThemeData.dark(useMaterial3: true),
        themeMode: mode,
        home: const MainLayoutPage(),
        );
      }),
    );
  }
}
