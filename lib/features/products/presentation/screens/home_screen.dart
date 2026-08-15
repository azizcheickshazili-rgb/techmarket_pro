import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../widgets/offline_banner.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';
import 'product_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _tabIndex = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProductListState state = ref.watch(productListProvider);
    final AsyncValue<bool> connectivity = ref.watch(connectivityStreamProvider);
    final Set<int> favoriteIds = ref.watch(favoritesProvider);

    final List<Widget> pages = [
      _buildCatalog(context, state, connectivity, favoriteIds),
      const FavoritesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor: AppColors.navy,
        indicatorColor: AppColors.cyan.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Catalogue'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favoris'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildCatalog(
    BuildContext context,
    ProductListState state,
    AsyncValue<bool> connectivity,
    Set<int> favoriteIds,
  ) {
    final bool offline = connectivity.value == false || state.isServedFromCache;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: Text('TechMarket', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
              IconButton(
                onPressed: () => ref.read(productListProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher un produit...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        ref.read(productListProvider.notifier).load();
                        setState(() {});
                      },
                    ),
            ),
            onChanged: (v) => setState(() {}),
            onSubmitted: (v) => ref.read(productListProvider.notifier).search(v),
          ),
        ),
        if (offline) const OfflineBanner(),
        if (state.errorMessage != null && state.products.isEmpty)
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.textMuted, size: 40),
                    const SizedBox(height: 12),
                    Text(state.errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => ref.read(productListProvider.notifier).load(),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (state.isLoading && state.products.isEmpty)
          const Expanded(child: ProductGridShimmer())
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(productListProvider.notifier).refresh(),
              color: AppColors.cyan,
              backgroundColor: AppColors.navySurface,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.68,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final Product product = state.products[index];
                  return ProductCard(
                    product: product,
                    isFavorite: favoriteIds.contains(product.id),
                    onFavoriteToggle: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ProductDetailScreen(productId: product.id)),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
