import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop/presentation/app/main_scaffold.dart';

import 'helpers/test_helpers.dart';

/// Phase 7 — Integration Test:
/// Simulate a user adding an item to the cart and verify that the Total Price in
/// the Cart screen updates correctly (including quantity changes).
void main() {
  testWidgets('Adding an item updates the cart total reactively',
      (tester) async {
    await pumpWithProviders(tester, const MainScaffold());
    await tester.pumpAndSettle();

    // Add the first product (iPhone 15 Pro: $999, 10% off => $899.10) to cart.
    await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
    await tester.pumpAndSettle();

    // Go to the Cart tab.
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    // Total should reflect a single discounted unit.
    final totalFinder = find.byKey(const Key('cart-total'));
    expect(totalFinder, findsOneWidget);
    expect(
      (tester.widget<Text>(totalFinder)).data,
      '\$899.10',
    );

    // Increase quantity to 2 and verify the total doubles, reactively.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quantity-text')), findsOneWidget);
    expect((tester.widget<Text>(find.byKey(const Key('quantity-text')))).data,
        '2');
    expect(
      (tester.widget<Text>(totalFinder)).data,
      '\$1798.20',
    );
  });
}
