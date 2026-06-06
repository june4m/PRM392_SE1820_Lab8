/// Abstraction over favourite persistence.
///
/// The Presentation layer must never touch local storage (SharedPreferences,
/// files, DB) directly. It talks to this interface; the Data layer implements
/// it on top of the chosen storage mechanism.
abstract class FavoritesRepository {
  Future<List<int>> getFavoriteIds();

  Future<void> saveFavoriteIds(List<int> ids);
}
