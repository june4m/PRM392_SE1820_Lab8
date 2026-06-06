import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shop/domain/entities/product.dart';
import 'package:shop/domain/repositories/favorites_repository.dart';
import 'package:shop/domain/repositories/product_repository.dart';
import 'package:shop/domain/usecases/get_products.dart';
import 'package:shop/domain/usecases/get_recommendations.dart';
import 'package:shop/domain/usecases/search_products.dart';
import 'package:shop/presentation/providers/cart_provider.dart';
import 'package:shop/presentation/providers/favorites_provider.dart';
import 'package:shop/presentation/providers/product_provider.dart';
import 'package:shop/presentation/providers/recommendation_provider.dart';

/// A handful of deterministic products used across tests.
final List<Product> kTestProducts = <Product>[
  const Product(
    id: 1,
    title: 'iPhone 15 Pro',
    description: 'A great phone.',
    category: 'smartphones',
    price: 999,
    discountPercentage: 10,
    rating: 4.8,
    stock: 25,
    brand: 'Apple',
    thumbnail: '',
    images: [],
    tags: ['phone', 'premium'],
  ),
  const Product(
    id: 2,
    title: 'Galaxy S24',
    description: 'Another great phone.',
    category: 'smartphones',
    price: 899,
    discountPercentage: 0,
    rating: 4.6,
    stock: 30,
    brand: 'Samsung',
    thumbnail: '',
    images: [],
    tags: ['phone'],
  ),
  const Product(
    id: 3,
    title: 'Running Shoes',
    description: 'Comfortable shoes.',
    category: 'footwear',
    price: 120,
    discountPercentage: 5,
    rating: 4.2,
    stock: 50,
    brand: 'Nike',
    thumbnail: '',
    images: [],
    tags: ['sport'],
  ),
];

/// In-memory [ProductRepository] so tests never touch the network.
class FakeProductRepository implements ProductRepository {
  final List<Product> products;
  FakeProductRepository(this.products);

  @override
  Future<List<Product>> getProducts() async => products;

  @override
  Future<Product> getProductById(int id) async =>
      products.firstWhere((p) => p.id == id);

  @override
  Future<List<Product>> searchProducts(String query) async {
    final q = query.toLowerCase();
    return products
        .where((p) => p.title.toLowerCase().contains(q))
        .toList();
  }
}

/// In-memory [FavoritesRepository].
class FakeFavoritesRepository implements FavoritesRepository {
  List<int> _ids = [];

  @override
  Future<List<int>> getFavoriteIds() async => _ids;

  @override
  Future<void> saveFavoriteIds(List<int> ids) async => _ids = List.of(ids);
}

/// Builds the same provider graph as production but backed by fakes, and pumps
/// [child] inside a [MaterialApp].
Future<void> pumpWithProviders(
  WidgetTester tester,
  Widget child, {
  List<Product>? products,
}) async {
  // Use a tall surface so list/grid items are laid out (not off-stage) and
  // therefore findable/tappable in tests.
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repo = FakeProductRepository(products ?? kTestProducts);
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
          create: (_) =>
              FavoritesProvider(repository: favRepo)..load(),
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
      child: MaterialApp(home: child),
    ),
  );
}
