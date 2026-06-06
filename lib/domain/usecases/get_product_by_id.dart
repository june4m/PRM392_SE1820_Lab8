import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Fetch a single product by its id.
class GetProductById {
  final ProductRepository repository;
  const GetProductById(this.repository);

  Future<Product> call(int id) => repository.getProductById(id);
}
