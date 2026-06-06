import 'package:shared_preferences/shared_preferences.dart';

import '../../core/error/exceptions.dart';

/// Persists favourite product ids on the device. This is the ONLY type that
/// touches local storage for favourites.
abstract class FavoritesLocalDataSource {
  Future<List<int>> getFavoriteIds();
  Future<void> saveFavoriteIds(List<int> ids);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  static const String _key = 'favorite_product_ids';

  final SharedPreferences prefs;

  const FavoritesLocalDataSourceImpl({required this.prefs});

  @override
  Future<List<int>> getFavoriteIds() async {
    try {
      final raw = prefs.getStringList(_key) ?? const [];
      return raw
          .map(int.tryParse)
          .whereType<int>()
          .toList(growable: false);
    } catch (e) {
      throw CacheException('Failed to read favourites: $e');
    }
  }

  @override
  Future<void> saveFavoriteIds(List<int> ids) async {
    try {
      await prefs.setStringList(
        _key,
        ids.map((e) => e.toString()).toList(growable: false),
      );
    } catch (e) {
      throw CacheException('Failed to save favourites: $e');
    }
  }
}
