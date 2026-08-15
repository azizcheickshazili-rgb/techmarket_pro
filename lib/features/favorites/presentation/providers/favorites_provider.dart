import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/favorites_local_datasource.dart';

final favoritesLocalDataSourceProvider = Provider((ref) => FavoritesLocalDataSource());

class FavoritesNotifier extends StateNotifier<Set<int>> {
  FavoritesNotifier(this._dataSource) : super(_dataSource.getFavoriteIds());
  final FavoritesLocalDataSource _dataSource;

  Future<void> toggle(int productId) async {
    await _dataSource.toggle(productId);
    state = _dataSource.getFavoriteIds();
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<int>>((ref) {
  return FavoritesNotifier(ref.watch(favoritesLocalDataSourceProvider));
});
