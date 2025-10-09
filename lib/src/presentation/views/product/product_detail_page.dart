import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/product.dart';
import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_state.dart';
import '../../../data/models/cart_item_model.dart';
import '../../blocs/cart/cart_bloc.dart';
import '../../blocs/cart/cart_event.dart';
import '../../blocs/cart/cart_state.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// ProductDetailPage shows product information, quantity selector,
/// and an Add to Cart action. The product image participates in
/// a Hero transition with the product grid.
class ProductDetailPage extends StatefulWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});
  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int qty = 1;
  bool _awaitingAdd = false;

  @override
  Widget build(BuildContext context) {
    // Prefer the live product from ProductBloc (keeps stock in sync when cart is modified elsewhere).
    final p = (() {
      final state = context.watch<ProductBloc>().state;
      if (state is ProductLoaded) {
        final matches = state.products.where((x) => x.id == widget.product.id);
        if (matches.isNotEmpty) return matches.first;
      }
      return widget.product;
    })();

    // Ensure the selected quantity does not exceed the current stock.
    // Use a post-frame callback to avoid calling setState synchronously during build.
    final maxStock = p.stock;
    if (maxStock == 0 && qty != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => qty = 0);
      });
    } else if (maxStock > 0 && qty > maxStock) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => qty = maxStock);
      });
    }

    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (!_awaitingAdd) return;
        if (state is CartLoaded) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added $qty ${p.title} to cart'), backgroundColor: Colors.green));
          setState(() => _awaitingAdd = false);
        } else if (state is CartError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent));
          setState(() => _awaitingAdd = false);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(p.title)),
        body: LayoutBuilder(builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          if (isLandscape) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Hero(
                        tag: 'product_image_${p.id}',
                        child: CachedNetworkImage(imageUrl: p.image, height: 320, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 1,
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text(p.description),
                        const SizedBox(height: 12),
                        Text('Price: \$${p.price}'),
                        Text('Rating: ${p.rating}'),
                        Text('Stock: ${p.stock}'),
                        const SizedBox(height: 12),
                        Row(children: [
                          IconButton(onPressed: () { if (qty>1) setState(()=>qty--); }, icon: const Icon(Icons.remove_circle_outline)),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.04), borderRadius: BorderRadius.circular(8)), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold))),
                          IconButton(onPressed: () { if (qty < p.stock) setState(()=>qty++); }, icon: const Icon(Icons.add_circle_outline)),
                          const Spacer(),
                          ElevatedButton.icon(onPressed: p.stock>0? () {
                            final cartItem = CartItemModel(
                              productId: p.id,
                              title: p.title,
                              image: p.image,
                              price: p.price,
                              quantity: qty,
                            );
                            setState(() => _awaitingAdd = true);
                            context.read<CartBloc>().add(AddToCart(cartItem));
                          } : null, icon: const Icon(Icons.shopping_cart_checkout), label: const Text('Add to cart'))
                        ])
                      ]),
                    ),
                  )
                ],
              ),
            );
          }

          // Portrait fallback (existing layout)
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(
                child: Hero(
                  tag: 'product_image_${p.id}',
                  child: CachedNetworkImage(imageUrl: p.image, height: 220, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 8),
              Text(p.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(p.description),
              const SizedBox(height: 8),
              Text('Price: \$${p.price}'),
              Text('Rating: ${p.rating}'),
              Text('Stock: ${p.stock}'),
              const SizedBox(height: 12),
              Row(children: [
                IconButton(onPressed: () { if (qty>1) setState(()=>qty--); }, icon: const Icon(Icons.remove_circle_outline)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.04), borderRadius: BorderRadius.circular(8)), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold))),
                IconButton(onPressed: () { if (qty < p.stock) setState(()=>qty++); }, icon: const Icon(Icons.add_circle_outline)),
                const Spacer(),
                ElevatedButton.icon(onPressed: p.stock>0? () {
                  final cartItem = CartItemModel(
                    productId: p.id,
                    title: p.title,
                    image: p.image,
                    price: p.price,
                    quantity: qty,
                  );
                  // mark that we're awaiting a cart update so the listener can show success/error
                  setState(() => _awaitingAdd = true);
                  context.read<CartBloc>().add(AddToCart(cartItem));
                } : null, icon: const Icon(Icons.shopping_cart_checkout), label: const Text('Add to cart'))
              ])
            ]),
          );
        }),
      ),
    );
  }
}
