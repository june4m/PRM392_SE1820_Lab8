import '../../domain/entities/product.dart';

/// A line item in the shopping cart: a product plus how many of it the user
/// wants. Kept immutable; quantity changes produce a new instance via [copyWith].
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, this.quantity = 1});

  /// Line total using the discounted (final) price.
  double get lineTotal => product.discountedPrice * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}
