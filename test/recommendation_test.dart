import 'package:flutter_test/flutter_test.dart';
import 'package:shop/domain/usecases/get_recommendations.dart';

import 'helpers/test_helpers.dart';

/// Phase 5 — verify the AI Smart Recommendations make a *data-driven* decision
/// rather than returning random items.
void main() {
  const recommend = GetRecommendations();

  test('prioritises same-category products over unrelated ones', () {
    // User has an iPhone (smartphones) in their cart.
    final iphone = kTestProducts.firstWhere((p) => p.id == 1);

    final result = recommend(
      allProducts: kTestProducts,
      context: RecommendationContext(cartProducts: [iphone]),
      limit: 2,
    );

    // The same-category Galaxy S24 should be the top suggestion, ahead of the
    // unrelated Running Shoes.
    expect(result.first.id, 2, reason: 'Galaxy (smartphones) should rank first');
    // The seed item itself must never be recommended back.
    expect(result.any((p) => p.id == 1), isFalse);
  });

  test('cold start falls back to highest-rated products', () {
    final result = recommend(
      allProducts: kTestProducts,
      context: const RecommendationContext(),
      limit: 3,
    );

    // No signal -> sorted by rating descending.
    expect(result.first.rating, 4.8);
  });
}
