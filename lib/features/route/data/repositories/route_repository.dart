import '../models/route_model.dart';

/// Repository 인터페이스
abstract class RouteRepository {
  /// 경로 검색
  Future<List<RouteModel>> searchRoute({
    required Location origin,
    required Location destination,
    String? arrivalTime,
    int? maxCost,
    int? maxTransfers,
    RouteMode? mode,
  });
  
  /// 경로 상세 조회
  Future<RouteModel> getRouteDetail(String routeId);
}