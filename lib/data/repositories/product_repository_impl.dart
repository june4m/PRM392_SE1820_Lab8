import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

/// Concrete [ProductRepository] backed by the remote API.
///
/// It depends on the [ProductRemoteDataSource] abstraction, so the data source
/// could be swapped (mock, cache-first, etc.) without the Domain layer noticing.
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  const ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Product>> getProducts() => remoteDataSource.getProducts();

  @override
  Future<Product> getProductById(int id) =>
      remoteDataSource.getProductById(id);

  @override
  Future<List<Product>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return remoteDataSource.getProducts();
    }
    return remoteDataSource.searchProducts(trimmed);
  }
}
