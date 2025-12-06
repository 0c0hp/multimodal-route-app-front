import '../models/route_model.dart';
import '../api/route_api.dart';
import 'route_repository.dart';
import '../../../../app/config/app_constants.dart';

class RouteApiRepository implements RouteRepository {
  final RouteApi api;

  RouteApiRepository(this.api);

  @override
  Future<List<RouteModel>> searchRoute({
    required LocationModel origin,
    required LocationModel destination,
    required RouteMode mode,
  }) async {
    try {
      return await api.searchRoute(
        origin: origin,
        destination: destination,
        mode: mode,
      );
    } catch (e) {
      throw Exception('경로 검색에 실패했습니다: $e');
    }
  }

  // ✅ 새로 추가: API 버전
  @override
  Future<Map<RouteMode, RouteModel>> searchAllRoutes({
    required LocationModel origin,
    required LocationModel destination,
  }) async {
    try {
      // TODO: 실제 API는 한 번의 호출로 4가지 모드 전부 반환할 수도 있음
      // 지금은 4번 호출하는 방식
      final results = <RouteMode, RouteModel>{};
      
      for (final mode in RouteMode.values) {
        final routes = await api.searchRoute(
          origin: origin,
          destination: destination,
          mode: mode,
        );
        if (routes.isNotEmpty) {
          results[mode] = routes.first;
        }
      }
      
      return results;
    } catch (e) {
      throw Exception('경로 검색에 실패했습니다: $e');
    }
  }

  @override
  Future<RouteModel> getRouteDetail(String routeId) async {
    try {
      return await api.getRouteDetail(routeId);
    } catch (e) {
      throw Exception('경로 상세 정보를 불러오는데 실패했습니다: $e');
    }
  }
}