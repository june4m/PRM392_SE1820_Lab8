import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../../domain/usecases/get_recommendations.dart';

/// Bridges the catalogue + cart + browsing history into the [GetRecommendations]
/// domain use case and exposes the result to the UI.
///
/// It is wired with a [ChangeNotifierProxyProvider2] so it automatically
/// recomputes whenever the catalogue or the cart changes — the UI just reads
/// [recommendations]; all the decision-making stays in the Domain layer.
class RecommendationProvider extends ChangeNotifier {
  final GetRecommendations _getRecommendations;

  RecommendationProvider({required GetRecommendations getRecommendations})
      : _getRecommendations = getRecommendations;

  List<Product> _recommendations = const [];
  List<Product> get recommendations => _recommendations;

  bool get hasRecommendations => _recommendations.isNotEmpty;

  List<Product> _lastCatalogue = const [];
  List<Product> _lastCart = const [];
  List<int> _lastViewed = const [];

  /// Called by the proxy provider when its dependencies update.
  void update({
    required List<Product> catalogue,
    required List<Product> cartProducts,
    required List<int> viewedProductIds,
    int limit = 6,
  }) {
    // Skip recompute when nothing relevant changed (rebuild prevention).
    if (identical(catalogue, _lastCatalogue) &&
        listEquals(cartProducts, _lastCart) &&
        listEquals(viewedProductIds, _lastViewed)) {
      return;
    }
    _lastCatalogue = catalogue;
    _lastCart = cartProducts;
    _lastViewed = viewedProductIds;

    _recommendations = _getRecommendations(
      allProducts: catalogue,
      context: RecommendationContext(
        cartProducts: cartProducts,
        viewedProductIds: viewedProductIds,
      ),
      limit: limit,
    );
    notifyListeners();
  }

  /// Headline shown above the section, reflecting *why* these were chosen.
  String get headline {
    if (_lastCart.isNotEmpty) return 'Because of items in your cart';
    if (_lastViewed.isNotEmpty) return 'Based on what you viewed';
    return 'Top rated for you';
  }
}
