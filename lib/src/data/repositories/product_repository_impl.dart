import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
// models not directly used in this implementation; keep import commented for clarity
// import '../models/product_model.dart';

/// Implementation of [ProductRepository] in the data layer.
/// 
/// This class implements the repository interface by coordinating
/// between data sources and converting data models to domain entities.
/// It follows the Clean Architecture pattern by implementing the
/// domain layer abstraction.
class ProductRepositoryImpl implements ProductRepository {
  /// The remote data source for fetching product data.
  final ProductRemoteDataSource remote;

  /// Creates a new [ProductRepositoryImpl] instance.
  /// 
  /// The [remote] data source is required for fetching product data.
  ProductRepositoryImpl(this.remote);

  @override
  Future<List<Product>> getProducts() async {
    // Fetch product models from the remote data source
    final models = await remote.fetchProducts();
    
    // Convert data models to domain entities
    return models.map((model) => Product(
          id: model.id,
          title: model.title,
          price: model.price,
          description: model.description,
          category: model.category,
          image: model.image,
          rating: model.rating,
          stock: model.stock,
        )).toList();
  }
}
