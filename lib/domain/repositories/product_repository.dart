import '../entities/product.dart';

/// Abstraction over product data access.
///
/// The Domain layer defines *what* operations exist; the Data layer decides
/// *how* (HTTP, cache, mock...). Presentation depends only on this interface,
/// which is how the "Presentation never touches API services directly" rule is
/// enforced.
abstract class ProductRepository {
  Future<List<Product>> getProducts();

  Future<Product> getProductById(int id);

  Future<List<Product>> searchProducts(String query);
}
