import '../models/favorite_route_model.dart';
import '../api/favorite_api.dart';
import 'favorite_repository.dart';

class FavoriteApiRepository implements FavoriteRepository {
  final FavoriteApi api;

  FavoriteApiRepository(this.api);

  @override
  Future<List<FavoriteRoute>> getFavorites() async {
    try {
      return await api.getFavorites();
    } catch (e) {
      throw Exception('즐겨찾기 목록을 불러오는데 실패했습니다: $e');
    }
  }

  @override
  Future<void> addFavorite(FavoriteRoute favorite) async {
    try {
      await api.addFavorite(favorite);
    } catch (e) {
      throw Exception('즐겨찾기 추가에 실패했습니다: $e');
    }
  }

  @override
  Future<void> removeFavorite(String favoriteId) async {
    try {
      await api.removeFavorite(favoriteId);
    } catch (e) {
      throw Exception('즐겨찾기 삭제에 실패했습니다: $e');
    }
  }
}