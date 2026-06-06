import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../cart/cart_item.dart';

/// Owns the shopping cart: which products, how many of each, and all derived
/// totals. Every pricing/quantity rule lives here so widgets stay dumb.
class CartProvider extends ChangeNotifier {
  /// Keyed by product id to keep add/update O(1) and order stable.
  final Map<int, CartItem> _items = <int, CartItem>{};

  List<CartItem> get items => _items.values.toList(growable: false);

  bool get isEmpty => _items.isEmpty;

  /// Total number of physical units (sum of quantities) — used for the badge.
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// Number of distinct line items.
  int get lineCount => _items.length;

  /// Grand total using each product's discounted price.
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.lineTotal);

  /// Sum before discounts — lets the UI show "you saved X".
  double get subtotalBeforeDiscount => _items.values
      .fold(0.0, (sum, item) => sum + item.product.price * item.quantity);

  double get totalSavings => subtotalBeforeDiscount - totalPrice;

  bool contains(int productId) => _items.containsKey(productId);

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  List<Product> get products =>
      _items.values.map((e) => e.product).toList(growable: false);

  void add(Product product, {int quantity = 1}) {
    final existing = _items[product.id];
    if (existing != null) {
      _items[product.id] =
          existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void increment(int productId) {
    final existing = _items[productId];
    if (existing == null) return;
    _items[productId] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  /// Decrement by one; removes the line entirely when it would hit zero.
  void decrement(int productId) {
    final existing = _items[productId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  void remove(int productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
