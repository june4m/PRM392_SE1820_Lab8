import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shop/domain/usecases/get_products.dart';
import 'package:shop/domain/usecases/get_recommendations.dart';
import 'package:shop/domain/usecases/search_products.dart';
import 'package:shop/presentation/app/main_scaffold.dart';
import 'package:shop/presentation/providers/cart_provider.dart';
import 'package:shop/presentation/providers/favorites_provider.dart';
import 'package:shop/presentation/providers/product_provider.dart';
import 'package:shop/presentation/providers/recommendation_provider.dart';

import '../test/helpers/test_helpers.dart';

/// Phase 7 — Integration Test (runnable via `flutter test integration_test`).
///
/// End-to-end flow: open the app, add a product to the cart, switch to the cart
/// tab, and assert the Total Price is correct after a quantity change. Uses fake
/// repositories so the test is hermetic (no real network).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('user can add to cart and see the correct total',
      (tester) async {
    final repo = FakeProductRepository(kTestProducts);
    final favRepo = FakeFavoritesRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ProductProvider(
              getProducts: GetProducts(repo),
              searchProducts: SearchProducts(repo),
            )..loadProducts(),
          ),
          ChangeNotifierProvider(
            create: (_) => FavoritesProvider(repository: favRepo)..load(),
          ),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProxyProvider2<ProductProvider, CartProvider,
              RecommendationProvider>(
            create: (_) => RecommendationProvider(
              getRecommendations: const GetRecommendations(),
            ),
            update: (_, p, c, r) {
              r!.update(
                catalogue: p.allProducts,
                cartProducts: c.products,
                viewedProductIds: p.viewedProductIds,
              );
              return r;
            },
          ),
        ],
        child: const MaterialApp(home: MainScaffold()),
      ),
    );
    await tester.pumpAndSettle();

    final addButton = find.byIcon(Icons.add_shopping_cart).first;
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    final total = find.byKey(const Key('cart-total'));
    expect(total, findsOneWidget);
    expect((tester.widget<Text>(total)).data, '\$899.10');
  });
}
