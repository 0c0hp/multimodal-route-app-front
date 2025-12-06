import '../models/route_model.dart';
import 'route_repository.dart';
import '../../../../app/config/app_constants.dart';

class RouteMockRepository implements RouteRepository {
  final List<RouteModel> _allRoutes = [];

  @override
  Future<List<RouteModel>> searchRoute({
    required LocationModel origin,
    required LocationModel destination,
    required RouteMode mode,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    List<RouteModel> routes;
    
    switch (mode) {
      case RouteMode.fast:
        routes = _getFastRoutes(origin, destination);
        break;
      case RouteMode.cheap:
        routes = _getCheapRoutes(origin, destination);
        break;
      case RouteMode.taxi:
        routes = _getTaxiOnlyRoutes(origin, destination);
        break;
      case RouteMode.custom:
        routes = _getCustomRoutes(origin, destination);
        break;
    }
    
    _allRoutes.clear();
    _allRoutes.addAll(routes);
    
    return routes;
  }

  // ✅ 새로 추가: 4가지 모드 전부 검색
  @override
  Future<Map<RouteMode, RouteModel>> searchAllRoutes({
    required LocationModel origin,
    required LocationModel destination,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final results = <RouteMode, RouteModel>{
      RouteMode.fast: _getFastRoutes(origin, destination).first,
      RouteMode.cheap: _getCheapRoutes(origin, destination).first,
      RouteMode.taxi: _getTaxiOnlyRoutes(origin, destination).first,
      RouteMode.custom: _getCustomRoutes(origin, destination).first,
    };
    
    // 모든 경로를 _allRoutes에 저장
    _allRoutes.clear();
    _allRoutes.addAll(results.values);
    
    return results;
  }

  @override
  Future<RouteModel> getRouteDetail(String routeId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    try {
      return _allRoutes.firstWhere((route) => route.id == routeId);
    } catch (e) {
      return _allRoutes.first;
    }
  }

  // 빠르게 모드
  List<RouteModel> _getFastRoutes(LocationModel origin, LocationModel destination) {
    return [
      RouteModel(
        id: 'fast_1',
        mode: RouteMode.fast,
        totalDuration: 35,
        totalCost: 15000,
        transfers: 1,
        arrivalTime: DateTime.now().add(const Duration(minutes: 35)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: origin.name,
            to: '복정역',
            duration: 15,
            cost: 1400,
            distance: 8500,
            line: '8호선',
          ),
          RouteStep(
            type: TransportType.taxi,
            from: '복정역',
            to: destination.name,
            duration: 15,
            cost: 7500,
            distance: 5200,
          ),
        ],
        recommendReason: '가장 빠른 경로입니다',
      ),
    ];
  }

  // 저렴하게 모드
  List<RouteModel> _getCheapRoutes(LocationModel origin, LocationModel destination) {
    return [
      RouteModel(
        id: 'cheap_1',
        mode: RouteMode.cheap,
        totalDuration: 50,
        totalCost: 2800,
        transfers: 2,
        arrivalTime: DateTime.now().add(const Duration(minutes: 50)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: origin.name,
            to: '잠실역',
            duration: 10,
            cost: 1400,
            distance: 3000,
            line: '2호선',
          ),
          RouteStep(
            type: TransportType.subway,
            from: '잠실역',
            to: '강남역',
            duration: 15,
            cost: 1400,
            distance: 8000,
            line: '2호선',
          ),
          RouteStep(
            type: TransportType.walk,
            from: '강남역',
            to: destination.name,
            duration: 10,
            distance: 800,
          ),
        ],
        recommendReason: '가장 저렴한 경로입니다',
      ),
    ];
  }

  // 택시만 모드
  List<RouteModel> _getTaxiOnlyRoutes(LocationModel origin, LocationModel destination) {
    return [
      RouteModel(
        id: 'taxi_1',
        mode: RouteMode.taxi,
        totalDuration: 25,
        totalCost: 18000,
        transfers: 0,
        arrivalTime: DateTime.now().add(const Duration(minutes: 25)),
        steps: [
          RouteStep(
            type: TransportType.taxi,
            from: origin.name,
            to: destination.name,
            duration: 25,
            cost: 18000,
            distance: 12000,
          ),
        ],
        recommendReason: '환승 없이 편안하게 이동',
      ),
    ];
  }

  // 맞춤형 모드
  List<RouteModel> _getCustomRoutes(LocationModel origin, LocationModel destination) {
    return [
      RouteModel(
        id: 'custom_1',
        mode: RouteMode.custom,
        totalDuration: 40,
        totalCost: 12000,
        transfers: 1,
        arrivalTime: DateTime.now().add(const Duration(minutes: 40)),
        steps: [
          RouteStep(
            type: TransportType.bus,
            from: origin.name,
            to: '수서역',
            duration: 20,
            cost: 1400,
            distance: 6000,
            line: '4412번',
          ),
          RouteStep(
            type: TransportType.taxi,
            from: '수서역',
            to: destination.name,
            duration: 15,
            cost: 9500,
            distance: 4500,
          ),
        ],
        recommendReason: 'AI가 추천하는 최적 경로',
      ),
    ];
  }
}