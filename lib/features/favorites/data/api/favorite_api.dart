import 'package:dio/dio.dart';
import '../models/favorite_route_model.dart';

class FavoriteApi {
  final Dio dio;

  FavoriteApi(this.dio);

  // 즐겨찾기 목록 조회
  Future<List<FavoriteRoute>> getFavorites() async {
    final response = await dio.get('/favorites');
    
    final List<dynamic> data = response.data['data'];
    return data.map((json) => FavoriteRoute.fromJson(json)).toList();
  }

  // 즐겨찾기 추가
  Future<void> addFavorite(FavoriteRoute favorite) async {
    await dio.post(
      '/favorites',
      data: favorite.toJson(),
    );
  }

  // 즐겨찾기 삭제
  Future<void> removeFavorite(String favoriteId) async {
    await dio.delete('/favorites/$favoriteId');
  }
}