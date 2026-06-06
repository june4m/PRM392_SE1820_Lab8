/// Core business object representing a single product.
///
/// This entity lives in the Domain layer and is intentionally free of any
/// framework, JSON, or persistence concerns. The Data layer maps raw JSON onto
/// this shape; the Presentation layer renders it.
class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    this.tags = const [],
  });

  /// Final price after applying [discountPercentage]. Business rule lives here
  /// in the Domain layer so the UI never recomputes pricing logic.
  double get discountedPrice {
    final value = price * (1 - discountPercentage / 100);
    return double.parse(value.toStringAsFixed(2));
  }

  bool get isOnSale => discountPercentage >= 0.01;

  bool get inStock => stock > 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
