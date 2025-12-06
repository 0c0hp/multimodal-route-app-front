import '../models/favorite_route_model.dart';
import 'favorite_repository.dart';
import '../../../route/data/models/route_model.dart';
import '../../../../app/config/app_constants.dart';

class FavoriteMockRepository implements FavoriteRepository {
  final List<FavoriteRoute> _favorites = [
    // 샘플 즐겨찾기 3개
    FavoriteRoute(
      id: 'fav_1',
      name: '잠실역 → 가천대학교',
      route: RouteModel(
        id: 'route_fav_1',
        mode: RouteMode.fast,
        totalDuration: 35,
        totalCost: 15000,
        transfers: 1,
        arrivalTime: DateTime.now().add(const Duration(minutes: 35)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: '잠실역',
            to: '복정역',
            duration: 20,
            cost: 1400,
            distance: 8500,
            line: '8호선',
          ),
          RouteStep(
            type: TransportType.taxi,
            from: '복정역',
            to: '가천대학교',
            duration: 15,
            cost: 13600,
            distance: 5200,
          ),
        ],
      ),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    FavoriteRoute(
      id: 'fav_2',
      name: '강남역 → 홍대입구역',
      route: RouteModel(
        id: 'route_fav_2',
        mode: RouteMode.cheap,
        totalDuration: 45,
        totalCost: 2800,
        transfers: 2,
        arrivalTime: DateTime.now().add(const Duration(minutes: 45)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: '강남역',
            to: '신논현역',
            duration: 5,
            cost: 1400,
            distance: 1200,
            line: '9호선',
          ),
          RouteStep(
            type: TransportType.subway,
            from: '신논현역',
            to: '홍대입구역',
            duration: 30,
            cost: 1400,
            distance: 15000,
            line: '9호선',
          ),
          RouteStep(
            type: TransportType.walk,
            from: '홍대입구역',
            to: '홍대입구역',
            duration: 10,
            distance: 800,
          ),
        ],
      ),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    FavoriteRoute(
      id: 'fav_3',
      name: '수서역 → 서울역',
      route: RouteModel(
        id: 'route_fav_3',
        mode: RouteMode.taxi,
        totalDuration: 50,
        totalCost: 3200,
        transfers: 0,
        arrivalTime: DateTime.now().add(const Duration(minutes: 50)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: '수서역',
            to: '서울역',
            duration: 50,
            cost: 3200,
            distance: 25000,
            line: 'SRT',
          ),
        ],
      ),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  Future<List<FavoriteRoute>> getFavorites() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_favorites);
  }

  @override
  Future<void> addFavorite(FavoriteRoute favorite) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _favorites.add(favorite);
  }

  @override
  Future<void> removeFavorite(String favoriteId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _favorites.removeWhere((f) => f.id == favoriteId);
  }
}