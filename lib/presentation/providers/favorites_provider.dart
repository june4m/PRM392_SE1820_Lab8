import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/favorites_repository.dart';

/// Manages the set of favourite product ids and persists them through the
/// [FavoritesRepository]. The UI toggles favourites through this provider and
/// never touches storage directly.
class FavoritesProvider extends ChangeNotifier {
  final FavoritesRepository _repository;

  FavoritesProvider({required FavoritesRepository repository})
      : _repository = repository;

  final Set<int> _favoriteIds = <int>{};

  /// Ids only — cheap membership checks for product cards.
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  int get count => _favoriteIds.length;

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  /// The favourite products, resolved against a catalogue. Resolving here keeps
  /// the provider storing only ids (single source of truth) while the UI gets
  /// full [Product]s to render.
  List<Product> resolve(List<Product> catalogue) =>
      catalogue.where((p) => _favoriteIds.contains(p.id)).toList();

  Future<void> load() async {
    final ids = await _repository.getFavoriteIds();
    _favoriteIds
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  Future<void> toggle(int productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> remove(int productId) async {
    if (_favoriteIds.remove(productId)) {
      notifyListeners();
      await _persist();
    }
  }

  Future<void> _persist() =>
      _repository.saveFavoriteIds(_favoriteIds.toList(growable: false));
}
