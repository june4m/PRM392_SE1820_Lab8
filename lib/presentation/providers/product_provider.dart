import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/search_products.dart';

/// Loading lifecycle of an async operation.
enum ProductStatus { initial, loading, success, error }

/// Owns the product catalogue plus the Home screen's search & category filter
/// state. All filtering logic lives here, never in the widgets.
class ProductProvider extends ChangeNotifier {
  final GetProducts _getProducts;
  final SearchProducts _searchProducts;

  ProductProvider({
    required GetProducts getProducts,
    required SearchProducts searchProducts,
  })  : _getProducts = getProducts,
        _searchProducts = searchProducts;

  ProductStatus _status = ProductStatus.initial;
  ProductStatus get status => _status;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<Product> _allProducts = const [];
  List<Product> get allProducts => _allProducts;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// `null` means the "All" pseudo-category.
  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  /// Recently opened product ids (most recent first). Feeds the recommender.
  final List<int> _viewedProductIds = [];
  List<int> get viewedProductIds => List.unmodifiable(_viewedProductIds);

  /// Distinct categories derived from the loaded catalogue, with "All" first.
  List<String> get categories {
    final set = <String>{};
    for (final p in _allProducts) {
      if (p.category.isNotEmpty) set.add(p.category);
    }
    final sorted = set.toList()..sort();
    return ['All', ...sorted];
  }

  /// Products after applying the current search query and category filter.
  List<Product> get filteredProducts {
    Iterable<Product> result = _allProducts;

    if (_selectedCategory != null && _selectedCategory != 'All') {
      result = result.where((p) => p.category == _selectedCategory);
    }

    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((p) =>
          p.title.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q));
    }

    return result.toList(growable: false);
  }

  Future<void> loadProducts() async {
    _status = ProductStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _allProducts = await _getProducts();
      _status = ProductStatus.success;
    } catch (e) {
      _status = ProductStatus.error;
      _errorMessage = _friendly(e);
    }
    notifyListeners();
  }

  /// Used when the local filter isn't enough — delegates to the API search.
  Future<void> searchRemote(String query) async {
    _status = ProductStatus.loading;
    notifyListeners();
    try {
      _allProducts = await _searchProducts(query);
      _status = ProductStatus.success;
    } catch (e) {
      _status = ProductStatus.error;
      _errorMessage = _friendly(e);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? category) {
    if (category == _selectedCategory) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Product? productById(int id) {
    for (final p in _allProducts) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Record that the user opened a product detail — browsing-history signal.
  void recordView(int productId) {
    _viewedProductIds.remove(productId);
    _viewedProductIds.insert(0, productId);
    if (_viewedProductIds.length > 20) {
      _viewedProductIds.removeLast();
    }
    notifyListeners();
  }

  String _friendly(Object e) =>
      'Something went wrong while loading products. Please try again.';
}
