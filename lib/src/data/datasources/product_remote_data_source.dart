import 'package:dio/dio.dart';
import '../models/product_model.dart';
import '../../core/constants.dart';

/// Abstract interface for product remote data source.
/// 
/// This interface defines the contract for fetching product data
/// from remote APIs, following the Clean Architecture pattern.
abstract class ProductRemoteDataSource {
  /// Fetches all products from the remote data source.
  /// 
  /// Returns a [Future] that completes with a list of [ProductModel] instances.
  /// 
  /// Throws an exception if the operation fails.
  Future<List<ProductModel>> fetchProducts();
}

/// Implementation of [ProductRemoteDataSource] using Dio HTTP client.
/// 
/// This class handles the actual HTTP requests to fetch product data
/// from external APIs and converts the response to domain models.
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  /// The Dio HTTP client used for making network requests.
  final Dio dio;

  /// Creates a new [ProductRemoteDataSourceImpl] instance.
  /// 
  /// The [dio] HTTP client is required for making network requests.
  ProductRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final resp = await dio.get(AppConstants.productsUrl);
      if (resp.statusCode == 200) {
        final data = resp.data as List<dynamic>;
        return data.map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          final rating = map['rating'] ?? {};
          return ProductModel(
            id: map['id'] as int,
            title: map['title'] as String,
            price: (map['price'] as num).toDouble(),
            description: map['description'] as String,
            category: map['category'] as String,
            image: map['image'] as String,
            rating: (rating['rate'] as num?)?.toDouble() ?? 0.0,
            stock: 50,
          );
        }).toList();
      }
      throw Exception('Failed to load products: ${resp.statusCode}');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
