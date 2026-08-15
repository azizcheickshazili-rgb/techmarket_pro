import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({required this.productId, super.key});
  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Product> productAsync = ref.watch(productDetailProvider(productId));
    final Set<int> favoriteIds = ref.watch(favoritesProvider);
    final bool isFavorite = favoriteIds.contains(productId);

    return Scaffold(
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.cyan)),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, color: AppColors.textMuted, size: 40),
                const SizedBox(height: 12),
                Text('$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(productDetailProvider(productId)),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
        data: (product) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 320,
              pinned: true,
              backgroundColor: AppColors.navyDark,
              actions: [
                IconButton(
                  onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                  icon: Icon(
                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFavorite ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: CachedNetworkImage(imageUrl: product.thumbnail, fit: BoxFit.cover),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.brand.toUpperCase(),
                        style: const TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1.1)),
                    const SizedBox(height: 6),
                    Text(product.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('\$${product.discountedPrice.toStringAsFixed(2)}',
                            style: const TextStyle(color: AppColors.cyan, fontSize: 22, fontWeight: FontWeight.w800)),
                        if (product.discountPercentage > 0) ...[
                          const SizedBox(width: 10),
                          Text('\$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(color: AppColors.textMuted, decoration: TextDecoration.lineThrough)),
                        ],
                        const Spacer(),
                        const Icon(Icons.star_rounded, color: AppColors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(product.rating.toStringAsFixed(1), style: const TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.stock > 0 ? '${product.stock} en stock' : 'Rupture de stock',
                      style: TextStyle(color: product.stock > 0 ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const Divider(height: 32),
                    Text('Description', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(product.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: product.stock > 0
                            ? () => ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ajouté au panier ✓')),
                                )
                            : null,
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: const Text('Ajouter au panier'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
