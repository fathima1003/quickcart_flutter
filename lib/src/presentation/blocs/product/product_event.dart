import 'package:equatable/equatable.dart';

/// Base class for all product-related events used by [ProductBloc].
abstract class ProductEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Trigger fetching products from the repository.
class LoadProducts extends ProductEvent {}

/// Search products by a query string (title, description, category).
class SearchProducts extends ProductEvent {
  final String query;
  SearchProducts(this.query);
  @override
  List<Object?> get props => [query];
}

/// Filter products by optional category and minimum rating.
class FilterProducts extends ProductEvent {
  final String? category;
  final double? minRating;
  FilterProducts({this.category, this.minRating});
  @override
  List<Object?> get props => [category, minRating];
}

/// Sorting options for the product list.
enum SortBy { price, rating }

/// Request sorting of the product list.
class SortProducts extends ProductEvent {
  final SortBy sortBy;
  final bool asc;
  SortProducts(this.sortBy, {this.asc = true});
  @override
  List<Object?> get props => [sortBy, asc];
}

/// Reset product stock to default values (developer action).
class ResetStock extends ProductEvent {}

/// Internal event to update stock for a specific product id.
class UpdateStock extends ProductEvent {
  final int productId;
  final int delta;
  UpdateStock(this.productId, this.delta);
  @override
  List<Object?> get props => [productId, delta];
}
