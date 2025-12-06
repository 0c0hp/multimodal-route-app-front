import '../models/route_model.dart';
import '../../../../app/config/app_constants.dart';

abstract class RouteRepository {
  // ✅ 기존: 단일 모드 검색
  Future<List<RouteModel>> searchRoute({
    required LocationModel origin,
    required LocationModel destination,
    required RouteMode mode,
  });
  
  // ✅ 새로 추가: 전체 모드 검색 (4가지 한번에)
  Future<Map<RouteMode, RouteModel>> searchAllRoutes({
    required LocationModel origin,
    required LocationModel destination,
  });
  
  Future<RouteModel> getRouteDetail(String routeId);
}