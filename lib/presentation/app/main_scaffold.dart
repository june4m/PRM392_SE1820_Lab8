import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../cart/cart_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';

/// Root shell hosting the three primary tabs. The Detail screen is pushed on
/// top of this navigator, never a tab.
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _index = 0;

  // Kept alive so switching tabs preserves scroll position & state.
  static const List<Widget> _pages = [
    HomeScreen(),
    FavoritesScreen(),
    CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: _FavBadge(child: const Icon(Icons.favorite_border)),
              selectedIcon: _FavBadge(
                child: const Icon(Icons.favorite, color: AppColors.primary),
              ),
              label: 'Favorites',
            ),
            NavigationDestination(
              icon: _CartBadge(child: const Icon(Icons.shopping_cart_outlined)),
              selectedIcon: _CartBadge(
                child: const Icon(Icons.shopping_cart, color: AppColors.primary),
              ),
              label: 'Cart',
            ),
          ],
        ),
      ),
    );
  }
}

class _CartBadge extends StatelessWidget {
  final Widget child;
  const _CartBadge({required this.child});

  @override
  Widget build(BuildContext context) {
    // Only this badge rebuilds when the cart count changes.
    return Selector<CartProvider, int>(
      selector: (_, cart) => cart.totalQuantity,
      builder: (context, count, icon) => Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: icon,
      ),
      child: child,
    );
  }
}

class _FavBadge extends StatelessWidget {
  final Widget child;
  const _FavBadge({required this.child});

  @override
  Widget build(BuildContext context) {
    return Selector<FavoritesProvider, int>(
      selector: (_, fav) => fav.count,
      builder: (context, count, icon) => Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: icon,
      ),
      child: child,
    );
  }
}
