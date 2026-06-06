import 'package:flutter_test/flutter_test.dart';
import 'package:shop/presentation/home/home_screen.dart';
import 'package:shop/presentation/home/widgets/product_card.dart';

import 'helpers/test_helpers.dart';

/// Phase 7 — Widget Test:
/// Verify that the Product List renders correctly on the Home Screen.
void main() {
  testWidgets('Home screen renders the product list', (tester) async {
    await pumpWithProviders(tester, const HomeScreen());

    // Let the (fake) product fetch resolve.
    await tester.pumpAndSettle();

    // Every product from the catalogue should be visible as a card in the grid.
    expect(find.byType(ProductCard), findsNWidgets(kTestProducts.length));

    // Scope title lookups to product cards (titles also appear in the
    // "Recommended for You" carousel).
    expect(
      find.widgetWithText(ProductCard, 'iPhone 15 Pro'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ProductCard, 'Galaxy S24'), findsOneWidget);
    expect(find.widgetWithText(ProductCard, 'Running Shoes'), findsOneWidget);
  });

  testWidgets('Category filter narrows the product list', (tester) async {
    await pumpWithProviders(tester, const HomeScreen());
    await tester.pumpAndSettle();

    // Tap the "Footwear" category chip (slug "footwear" -> pretty "Footwear").
    await tester.tap(find.text('Footwear'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ProductCard, 'Running Shoes'), findsOneWidget);
    expect(find.widgetWithText(ProductCard, 'iPhone 15 Pro'), findsNothing);
  });
}
