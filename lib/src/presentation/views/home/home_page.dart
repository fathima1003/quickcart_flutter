import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';

import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_event.dart';
import '../../blocs/product/product_state.dart';
import '../product/product_detail_page.dart';

/// Home page widget displaying the product catalog.
///
/// Provides search, filter and sort controls and shows products in a grid.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  double? _minRating;
  SortBy _sortBy = SortBy.price;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<ProductBloc>().add(FilterProducts(category: _selectedCategory, minRating: _minRating));
  }

  void _applySort() {
    context.read<ProductBloc>().add(SortProducts(_sortBy, asc: _sortAscending));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Cart')),
      body: LayoutBuilder(builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final filterColumnWidth = math.min(420.0, constraints.maxWidth * 0.35);

        Widget filtersContent() {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search products...'),
                    onChanged: (v) => context.read<ProductBloc>().add(SearchProducts(v)),
                  ),
                ),

                // Filters / sorting
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: "men's clothing", child: Text("Men's")),
                        DropdownMenuItem(value: "women's clothing", child: Text("Women's")),
                        DropdownMenuItem(value: "electronics", child: Text("Electronics")),
                        DropdownMenuItem(value: "jewelery", child: Text("Jewelry")),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedCategory = v);
                        _applyFilters();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<double>(
                      value: _minRating,
                      decoration: const InputDecoration(labelText: 'Rating', border: OutlineInputBorder(), isDense: true),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Any')),
                        DropdownMenuItem(value: 3.0, child: Text('3.0+')),
                        DropdownMenuItem(value: 3.5, child: Text('3.5+')),
                        DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                        DropdownMenuItem(value: 4.5, child: Text('4.5+')),
                      ],
                      onChanged: (v) {
                        setState(() => _minRating = v);
                        _applyFilters();
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<SortBy>(
                        value: _sortBy,
                        decoration: const InputDecoration(labelText: 'Sort By', border: OutlineInputBorder(), isDense: true),
                        items: const [
                          DropdownMenuItem(value: SortBy.price, child: Text('Price')),
                          DropdownMenuItem(value: SortBy.rating, child: Text('Rating')),
                        ],
                        onChanged: (v) {
                          setState(() => _sortBy = v!);
                          _applySort();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<bool>(
                        value: _sortAscending,
                        decoration: const InputDecoration(labelText: 'Order', border: OutlineInputBorder(), isDense: true),
                        items: const [
                          DropdownMenuItem(value: true, child: Text('↑ Asc')),
                          DropdownMenuItem(value: false, child: Text('↓ Desc')),
                        ],
                        onChanged: (v) {
                          setState(() => _sortAscending = v!);
                          _applySort();
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        }

        return isLandscape
            ? Row(children: [
                SizedBox(width: filterColumnWidth, child: filtersContent()),
                const VerticalDivider(width: 1),
                Expanded(
                  child: BlocBuilder<ProductBloc, ProductState>(
                    builder: (context, state) {
                      if (state is ProductLoading) return const Center(child: CircularProgressIndicator());
                      if (state is ProductError) return Center(child: Text(state.message));
                      if (state is ProductLoaded) {
                        // Responsive grid: increase columns in landscape / wide screens
                        final mq = MediaQuery.of(context);
                        final width = mq.size.width - filterColumnWidth - 24; // leave room
                        final computed = math.max(2, (width / 300).floor());
                        final crossAxisCount = math.max(3, computed);
                        const childAspect = 1.1;

                        return GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, childAspectRatio: childAspect),
                          itemCount: state.products.length,
                          itemBuilder: (context, idx) {
                            final p = state.products[idx];
                            return Card(
                              clipBehavior: Clip.hardEdge,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 4,
                              child: InkWell(
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailPage(product: p))),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Hero(
                                        tag: 'product_image_${p.id}',
                                        child: CachedNetworkImage(
                                          imageUrl: p.image,
                                          fit: BoxFit.contain,
                                          placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Price and stock icon share the same row (prevents overflow)
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Flexible(
                                                child: Text('\$${p.price.toStringAsFixed(2)}',
                                                    style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                              ),
                                              Icon(p.stock > 0 ? Icons.inventory_2 : Icons.remove_shopping_cart, size: 18, color: p.stock > 0 ? Colors.green : Colors.red),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          // Rating on its own row
                                          _buildRatingDisplay(p.rating),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                )
              ])
            : Column(
                children: [
                  // Portrait: search + filters on top, grid below (original behavior)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search products...'),
                      onChanged: (v) => context.read<ProductBloc>().add(SearchProducts(v)),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                value: _selectedCategory,
                                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: null, child: Text('All')),
                                  DropdownMenuItem(value: "men's clothing", child: Text("Men's")),
                                  DropdownMenuItem(value: "women's clothing", child: Text("Women's")),
                                  DropdownMenuItem(value: "electronics", child: Text("Electronics")),
                                  DropdownMenuItem(value: "jewelery", child: Text("Jewelry")),
                                ],
                                onChanged: (v) {
                                  setState(() => _selectedCategory = v);
                                  _applyFilters();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<double>(
                                value: _minRating,
                                decoration: const InputDecoration(labelText: 'Rating', border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: null, child: Text('Any')),
                                  DropdownMenuItem(value: 3.0, child: Text('3.0+')),
                                  DropdownMenuItem(value: 3.5, child: Text('3.5+')),
                                  DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                                  DropdownMenuItem(value: 4.5, child: Text('4.5+')),
                                ],
                                onChanged: (v) {
                                  setState(() => _minRating = v);
                                  _applyFilters();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<SortBy>(
                                value: _sortBy,
                                decoration: const InputDecoration(labelText: 'Sort By', border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: SortBy.price, child: Text('Price')),
                                  DropdownMenuItem(value: SortBy.rating, child: Text('Rating')),
                                ],
                                onChanged: (v) {
                                  setState(() => _sortBy = v!);
                                  _applySort();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<bool>(
                                value: _sortAscending,
                                decoration: const InputDecoration(labelText: 'Order', border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: true, child: Text('↑ Asc')),
                                  DropdownMenuItem(value: false, child: Text('↓ Desc')),
                                ],
                                onChanged: (v) {
                                  setState(() => _sortAscending = v!);
                                  _applySort();
                                },
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  Expanded(
                    child: BlocBuilder<ProductBloc, ProductState>(
                      builder: (context, state) {
                        if (state is ProductLoading) return const Center(child: CircularProgressIndicator());
                        if (state is ProductError) return Center(child: Text(state.message));
                        if (state is ProductLoaded) {
                          return GridView.builder(
                            padding: const EdgeInsets.all(8),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7),
                            itemCount: state.products.length,
                            itemBuilder: (context, idx) {
                              final p = state.products[idx];
                              return Card(
                                clipBehavior: Clip.hardEdge,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 4,
                                child: InkWell(
                                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailPage(product: p))),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Hero(
                                          tag: 'product_image_${p.id}',
                                          child: CachedNetworkImage(
                                            imageUrl: p.image,
                                            fit: BoxFit.contain,
                                            placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Price and stock icon share the same row (prevents overflow)
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: Text('\$${p.price.toStringAsFixed(2)}',
                                                      style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                                ),
                                                Icon(p.stock > 0 ? Icons.inventory_2 : Icons.remove_shopping_cart, size: 18, color: p.stock > 0 ? Colors.green : Colors.red),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            // Rating on its own row
                                            _buildRatingDisplay(p.rating),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  )
                ],
              );
      }),
    );
  }

  Widget _buildRatingDisplay(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(width: 6),
        ...List.generate(5, (index) {
          if (index < rating.floor()) return const Icon(Icons.star, size: 12, color: Colors.amber);
          if (index < rating.ceil() && rating % 1 != 0) return const Icon(Icons.star_half, size: 12, color: Colors.amber);
          return const Icon(Icons.star_border, size: 12, color: Colors.grey);
        }),
      ],
    );
  }
}

