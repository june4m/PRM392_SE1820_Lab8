import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_data_source.dart';

/// Concrete [FavoritesRepository] backed by on-device storage.
class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource localDataSource;

  const FavoritesRepositoryImpl({required this.localDataSource});

  @override
  Future<List<int>> getFavoriteIds() => localDataSource.getFavoriteIds();

  @override
  Future<void> saveFavoriteIds(List<int> ids) =>
      localDataSource.saveFavoriteIds(ids);
}
