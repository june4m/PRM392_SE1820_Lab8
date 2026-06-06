import 'package:flutter_test/flutter_test.dart';
import 'package:shop/presentation/detail/detail_screen.dart';
import 'package:shop/presentation/home/home_screen.dart';
import 'package:shop/presentation/home/widgets/product_card.dart';

import 'helpers/test_helpers.dart';

/// Phase 7 — Navigation Test:
/// Ensure tapping a product correctly navigates to the Detail Screen.
void main() {
  testWidgets('Tapping a product opens the Detail screen', (tester) async {
    await pumpWithProviders(tester, const HomeScreen());
    await tester.pumpAndSettle();

    // Sanity: we start on Home, not Detail.
    expect(find.byType(DetailScreen), findsNothing);

    // Tap the first product card (scoped: the title also appears in the
    // recommendations carousel).
    await tester.tap(find.widgetWithText(ProductCard, 'iPhone 15 Pro'));
    await tester.pumpAndSettle();

    // We should now be on the Detail screen for that product.
    expect(find.byType(DetailScreen), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    // Title appears on the detail screen.
    expect(find.text('iPhone 15 Pro'), findsWidgets);
  });
}
