import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case for retrieving all products.
/// 
/// This use case encapsulates the business logic for fetching products.
/// It follows the Clean Architecture pattern by depending only on
/// domain layer abstractions.
class GetProducts {
  /// The repository used to fetch product data.
  final ProductRepository repository;

  /// Creates a new [GetProducts] use case.
  /// 
  /// The [repository] parameter is required and should be injected
  /// from the presentation layer.
  GetProducts(this.repository);

  /// Executes the use case to retrieve all products.
  /// 
  /// Returns a [Future] that completes with a list of [Product] entities.
  /// 
  /// Throws an exception if the operation fails.
  Future<List<Product>> call() async {
    return repository.getProducts();
  }
}
