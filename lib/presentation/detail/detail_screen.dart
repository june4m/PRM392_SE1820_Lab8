import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/product.dart';
import '../cart/cart_screen.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

/// Product Detail: large image, title, price, rating, description, and an
/// add-to-cart action. Receives only an [productId] and resolves the product
/// from [ProductProvider] (it never calls the API itself).
class DetailScreen extends StatefulWidget {
  final int productId;

  const DetailScreen({super.key, required this.productId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    // Record the view once for the recommendation engine (browsing history).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().recordView(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product =
        context.select<ProductProvider, Product?>(
      (p) => p.productById(widget.productId),
    );

    if (product == null) {
      return const Scaffold(
        body: Center(child: Text('Product not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context, product),
          SliverToBoxAdapter(child: _buildContent(context, product)),
        ],
      ),
      bottomNavigationBar: _BuyBar(product: product),
    );
  }

  Widget _buildAppBar(BuildContext context, Product product) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 340,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: _CircleIcon(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Selector<FavoritesProvider, bool>(
            selector: (_, fav) => fav.isFavorite(product.id),
            builder: (context, isFav, _) => _CircleIcon(
              icon: isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? AppColors.danger : AppColors.textPrimary,
              onTap: () =>
                  context.read<FavoritesProvider>().toggle(product.id),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'product-${product.id}',
          child: ProductImage(
            url: product.images.isNotEmpty
                ? product.images.first
                : product.thumbnail,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.star.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: RatingStars(rating: product.rating, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_pretty(product.category)} · ${product.brand}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${product.discountedPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              if (product.isOnSale)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              const Spacer(),
              _StockChip(stock: product.stock),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (product.tags.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in product.tags)
                  Chip(
                    label: Text(tag),
                    backgroundColor: AppColors.surface,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _pretty(String slug) => slug.isEmpty
      ? slug
      : slug
          .split('-')
          .map((w) =>
              w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
}

class _BuyBar extends StatelessWidget {
  final Product product;
  const _BuyBar({required this.product});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: product.inStock
                    ? () {
                        context.read<CartProvider>().add(product);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content:
                                  Text('${product.title} added to cart'),
                              action: SnackBarAction(
                                label: 'VIEW CART',
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CartScreen(),
                                  ),
                                ),
                              ),
                            ),
                          );
                      }
                    : null,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  product.inStock ? 'Add to Cart' : 'Out of Stock',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockChip extends StatelessWidget {
  final int stock;
  const _StockChip({required this.stock});

  @override
  Widget build(BuildContext context) {
    final inStock = stock > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: (inStock ? AppColors.success : AppColors.danger)
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        inStock ? 'In stock ($stock)' : 'Out of stock',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: inStock ? AppColors.success : AppColors.danger,
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const _CircleIcon({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 18, color: color ?? AppColors.textPrimary),
        ),
      ),
    );
  }
}
