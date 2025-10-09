import '../entities/product.dart';

/// Abstract repository interface for product data operations.
/// 
/// This interface defines the contract for product data access
/// in the domain layer, following the Repository pattern.
/// Implementations should be provided in the data layer.
abstract class ProductRepository {
  /// Retrieves all available products.
  /// 
  /// Returns a [Future] that completes with a list of [Product] entities.
  /// 
  /// Throws an exception if the operation fails.
  Future<List<Product>> getProducts();
}
