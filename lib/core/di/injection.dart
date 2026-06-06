import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/favorites_local_data_source.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_product_by_id.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/get_recommendations.dart';
import '../../domain/usecases/search_products.dart';

/// Composition root. Builds the whole object graph once and exposes the
/// use cases / repositories the Presentation layer is allowed to depend on.
///
/// Wiring everything here keeps construction logic out of widgets and makes the
/// dependency direction explicit: Presentation -> Domain (use cases) -> Data.
class Dependencies {
  final GetProducts getProducts;
  final GetProductById getProductById;
  final SearchProducts searchProducts;
  final GetRecommendations getRecommendations;
  final FavoritesRepository favoritesRepository;

  Dependencies._({
    required this.getProducts,
    required this.getProductById,
    required this.searchProducts,
    required this.getRecommendations,
    required this.favoritesRepository,
  });

  /// Build the graph. [client] and [prefs] are injectable so tests can pass
  /// fakes.
  factory Dependencies.create({
    required http.Client client,
    required SharedPreferences prefs,
  }) {
    // Data sources.
    final productRemote = ProductRemoteDataSourceImpl(client: client);
    final favoritesLocal = FavoritesLocalDataSourceImpl(prefs: prefs);

    // Repositories (Domain interfaces, Data implementations).
    final ProductRepository productRepository =
        ProductRepositoryImpl(remoteDataSource: productRemote);
    final FavoritesRepository favoritesRepository =
        FavoritesRepositoryImpl(localDataSource: favoritesLocal);

    // Use cases.
    return Dependencies._(
      getProducts: GetProducts(productRepository),
      getProductById: GetProductById(productRepository),
      searchProducts: SearchProducts(productRepository),
      getRecommendations: const GetRecommendations(),
      favoritesRepository: favoritesRepository,
    );
  }
}
