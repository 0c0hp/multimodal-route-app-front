import 'package:flutter/foundation.dart';
import '../data/models/favorite_route_model.dart';
import '../data/repositories/favorite_repository.dart';
import '../../route/data/models/route_model.dart';

class FavoritesProvider with ChangeNotifier {
  final FavoriteRepository repository;
  
  List<FavoriteRoute> _favorites = [];
  bool _isLoading = false;
  String? _error;

  FavoritesProvider(this.repository) {
    loadFavorites();
  }

  List<FavoriteRoute> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadFavorites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await repository.getFavorites();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 즐겨찾기 추가
  Future<void> addFavorite(RouteModel route, String? customName) async {
    final favorite = FavoriteRoute(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: customName ?? '${route.steps.first.from} → ${route.steps.last.to}',
      route: route,
      createdAt: DateTime.now(),
    );

    try {
      await repository.addFavorite(favorite);
      _favorites.add(favorite);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // 즐겨찾기 제거
  Future<void> removeFavorite(String favoriteId) async {
    try {
      await repository.removeFavorite(favoriteId);
      _favorites.removeWhere((f) => f.id == favoriteId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // 특정 경로가 즐겨찾기인지 확인
  bool isFavorite(RouteModel route) {
    return _favorites.any((f) => f.route.id == route.id);
  }

  // 특정 경로의 즐겨찾기 ID 가져오기
  String? getFavoriteId(RouteModel route) {
    try {
      return _favorites.firstWhere((f) => f.route.id == route.id).id;
    } catch (e) {
      return null;
    }
  }

  // 즐겨찾기 토글
  Future<void> toggleFavorite(RouteModel route, {String? customName}) async {
    if (isFavorite(route)) {
      final favoriteId = getFavoriteId(route);
      if (favoriteId != null) {
        await removeFavorite(favoriteId);
      }
    } else {
      await addFavorite(route, customName);
    }
  }
}