import '../entities/product.dart';

/// Signals the recommender can act on, gathered from the Presentation layer
/// but interpreted entirely here in the Domain layer.
class RecommendationContext {
  /// Products currently in the cart (strongest intent signal).
  final List<Product> cartProducts;

  /// Ids of products the user has recently opened (browsing history).
  final List<int> viewedProductIds;

  const RecommendationContext({
    this.cartProducts = const [],
    this.viewedProductIds = const [],
  });

  bool get hasSignal => cartProducts.isNotEmpty || viewedProductIds.isNotEmpty;
}

/// Produces "Smart Recommendations" by scoring every candidate product against
/// the user's behaviour, rather than picking at random.
///
/// The score is a weighted blend of:
///   * category affinity   — same category as items the user cares about
///   * brand affinity      — same brand
///   * tag overlap         — shared descriptive tags (Jaccard-style)
///   * price affinity      — close to the average price the user engages with
///   * intrinsic quality   — the product's own rating
///
/// Cart items weigh more than merely-viewed items because adding to cart is a
/// stronger purchase signal. When there is no behavioural signal at all we fall
/// back to the highest-rated, in-stock products — still a data-driven choice,
/// not randomness.
class GetRecommendations {
  const GetRecommendations();

  // Relative importance of each signal. Tunable in one place.
  static const double _wCategory = 4.0;
  static const double _wBrand = 2.5;
  static const double _wTag = 1.5;
  static const double _wPrice = 2.0;
  static const double _wRating = 1.0;

  // A viewed product counts, but less than a cart product.
  static const double _cartWeight = 1.0;
  static const double _viewWeight = 0.5;

  List<Product> call({
    required List<Product> allProducts,
    required RecommendationContext context,
    int limit = 6,
  }) {
    if (allProducts.isEmpty) return const [];

    // Build the set of "seed" products the user has engaged with, each paired
    // with how heavily it should influence the result.
    final viewed = context.viewedProductIds.toSet();
    final seeds = <_WeightedSeed>[
      for (final p in context.cartProducts) _WeightedSeed(p, _cartWeight),
      for (final p in allProducts)
        if (viewed.contains(p.id)) _WeightedSeed(p, _viewWeight),
    ];

    // Exclude anything already in the cart from the suggestions.
    final cartIds = context.cartProducts.map((p) => p.id).toSet();

    if (seeds.isEmpty) {
      // Cold start: recommend the best-rated, in-stock products.
      final fallback = allProducts
          .where((p) => p.inStock && !cartIds.contains(p.id))
          .toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));
      return fallback.take(limit).toList();
    }

    // Aggregate seed signals.
    final seedCategories = <String, double>{};
    final seedBrands = <String, double>{};
    final seedTags = <String, double>{};
    double priceSum = 0;
    double weightSum = 0;
    for (final s in seeds) {
      seedCategories.update(s.product.category, (v) => v + s.weight,
          ifAbsent: () => s.weight);
      seedBrands.update(s.product.brand, (v) => v + s.weight,
          ifAbsent: () => s.weight);
      for (final t in s.product.tags) {
        seedTags.update(t, (v) => v + s.weight, ifAbsent: () => s.weight);
      }
      priceSum += s.product.price * s.weight;
      weightSum += s.weight;
    }
    final avgPrice = weightSum == 0 ? 0 : priceSum / weightSum;

    final seedIds = seeds.map((s) => s.product.id).toSet();

    final scored = <_ScoredProduct>[];
    for (final candidate in allProducts) {
      // Never recommend something already engaged with or in the cart.
      if (seedIds.contains(candidate.id) || cartIds.contains(candidate.id)) {
        continue;
      }
      if (!candidate.inStock) continue;

      double score = 0;

      // Category affinity.
      score += (seedCategories[candidate.category] ?? 0) * _wCategory;

      // Brand affinity.
      score += (seedBrands[candidate.brand] ?? 0) * _wBrand;

      // Tag overlap.
      for (final t in candidate.tags) {
        score += (seedTags[t] ?? 0) * _wTag;
      }

      // Price affinity: 1.0 when identical to the average, decaying to 0.
      if (avgPrice > 0) {
        final diffRatio = (candidate.price - avgPrice).abs() / avgPrice;
        final priceAffinity = (1 - diffRatio).clamp(0.0, 1.0);
        score += priceAffinity * _wPrice;
      }

      // Intrinsic quality (normalised 0..1 over a 5-star scale).
      score += (candidate.rating / 5.0) * _wRating;

      if (score > 0) {
        scored.add(_ScoredProduct(candidate, score));
      }
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.product.rating.compareTo(a.product.rating);
    });

    final result = scored.take(limit).map((s) => s.product).toList();

    // If scoring produced too few results (e.g. very niche seeds), top up with
    // high-rated products so the UI section is never sparse.
    if (result.length < limit) {
      final have = result.map((p) => p.id).toSet()..addAll(cartIds)
        ..addAll(seedIds);
      final filler = allProducts
          .where((p) => p.inStock && !have.contains(p.id))
          .toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));
      result.addAll(filler.take(limit - result.length));
    }

    return result;
  }
}

class _WeightedSeed {
  final Product product;
  final double weight;
  const _WeightedSeed(this.product, this.weight);
}

class _ScoredProduct {
  final Product product;
  final double score;
  const _ScoredProduct(this.product, this.score);
}
