import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/injection.dart';
import '../../core/theme/app_theme.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../providers/recommendation_provider.dart';
import 'main_scaffold.dart';

/// Root application widget.
///
/// Wires the provider graph (Presentation -> Domain use cases) once. The
/// dependency direction is enforced here: providers only ever receive use cases
/// and repository interfaces from [Dependencies], never data sources.
class EcommerceApp extends StatelessWidget {
  final Dependencies dependencies;

  const EcommerceApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    final deps = dependencies;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(
            getProducts: deps.getProducts,
            searchProducts: deps.searchProducts,
          )..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(
            repository: deps.favoritesRepository,
          )..load(),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),

        // Recommendations recompute when the catalogue or cart change.
        ChangeNotifierProxyProvider2<ProductProvider, CartProvider,
            RecommendationProvider>(
          create: (_) => RecommendationProvider(
            getRecommendations: deps.getRecommendations,
          ),
          update: (_, products, cart, recommendation) {
            recommendation!.update(
              catalogue: products.allProducts,
              cartProducts: cart.products,
              viewedProductIds: products.viewedProductIds,
            );
            return recommendation;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Shop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MainScaffold(),
      ),
    );
  }
}
