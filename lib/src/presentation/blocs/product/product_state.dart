import 'package:equatable/equatable.dart';
import '../../../domain/entities/product.dart';

/// Base state for product listing BLoC.
abstract class ProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Initial (idle) state.
class ProductInitial extends ProductState {}

/// Loading state while fetching products.
class ProductLoading extends ProductState {}

/// Loaded state containing the list of products.
class ProductLoaded extends ProductState {
  final List<Product> products;
  ProductLoaded(this.products);
  @override
  List<Object?> get props => [products];
}

/// Error state with message describing the failure.
class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
  @override
  List<Object?> get props => [message];
}
