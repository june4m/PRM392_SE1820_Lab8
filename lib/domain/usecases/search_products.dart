import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Search the catalogue by free-text query.
class SearchProducts {
  final ProductRepository repository;
  const SearchProducts(this.repository);

  Future<List<Product>> call(String query) =>
      repository.searchProducts(query);
}
