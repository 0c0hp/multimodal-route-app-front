import '../models/favorite_route_model.dart';

abstract class FavoriteRepository {
  Future<List<FavoriteRoute>> getFavorites();
  Future<void> addFavorite(FavoriteRoute favorite);
  Future<void> removeFavorite(String favoriteId);
}