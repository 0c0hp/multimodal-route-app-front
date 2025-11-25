import 'dart:async';
import 'route_repository.dart';
import '../models/route_model.dart';
import '../../../../app/config/app_constants.dart';

class RouteMockRepository implements RouteRepository {
  // 🔥 Mock 데이터
  final List<RouteModel> _mockRoutes = [
    // 🏃 빠른 경로
    RouteModel(
      id: 'route_fast_1',
      totalCost: 15000,
      totalDuration: 35,
      transfers: 1,
      arrivalTime: DateTime.now().add(const Duration(minutes: 35)),
      mode: RouteMode.fast,
      steps: [
        RouteStep(
          type: TransportType.subway,
          line: '8호선',
          from: '잠실역',
          to: '복정역',
          duration: 15,
          cost: 1400,
          color: '#E31C79',
        ),
        RouteStep(
          type: TransportType.taxi,
          from: '복정역',
          to: '가천대',
          duration: 15,
          cost: 13600,
          distance: 5200,
        ),
      ],
      recommendReason: '가장 빠른 경로입니다. 택시를 이용하면 35분이면 도착!',
    ),
    
    // 💰 저렴한 경로
    RouteModel(
      id: 'route_cheap_1',
      totalCost: 2800,
      totalDuration: 65,
      transfers: 2,
      arrivalTime: DateTime.now().add(const Duration(minutes: 65)),
      mode: RouteMode.cheap,
      steps: [
        RouteStep(
          type: TransportType.subway,
          line: '8호선',
          from: '잠실역',
          to: '복정역',
          duration: 15,
          cost: 1400,
          color: '#E31C79',
        ),
        RouteStep(
          type: TransportType.bus,
          line: '9407',
          from: '복정역',
          to: '가천대역',
          duration: 35,
          cost: 1400,
        ),
        RouteStep(
          type: TransportType.walk,
          from: '가천대역',
          to: '가천대',
          duration: 10,
          distance: 600,
        ),
      ],
      recommendReason: '가장 저렴한 경로입니다. 대중교통만 이용해 2,800원!',
    ),
    
    // 🚕 택시만
    RouteModel(
      id: 'route_taxi_1',
      totalCost: 28000,
      totalDuration: 30,
      transfers: 0,
      arrivalTime: DateTime.now().add(const Duration(minutes: 30)),
      mode: RouteMode.taxi,
      steps: [
        RouteStep(
          type: TransportType.taxi,
          from: '잠실역',
          to: '가천대',
          duration: 30,
          cost: 28000,
          distance: 15000,
        ),
      ],
      recommendReason: '환승 없이 편하게! 택시로 바로 이동합니다.',
    ),
    
    // ⭐ 추천 (균형)
    RouteModel(
      id: 'route_custom_1',
      totalCost: 8500,
      totalDuration: 45,
      transfers: 2,
      arrivalTime: DateTime.now().add(const Duration(minutes: 45)),
      mode: RouteMode.custom,
      steps: [
        RouteStep(
          type: TransportType.subway,
          line: '8호선',
          from: '잠실역',
          to: '복정역',
          duration: 15,
          cost: 1400,
          color: '#E31C79',
        ),
        RouteStep(
          type: TransportType.walk,
          from: '복정역',
          to: '복정역 택시승강장',
          duration: 5,
          distance: 200,
        ),
        RouteStep(
          type: TransportType.taxi,
          from: '복정역',
          to: '가천대',
          duration: 20,
          cost: 7100,
          distance: 4500,
        ),
      ],
      recommendReason: '시간과 비용의 균형! AI가 추천하는 최적 경로입니다.',
    ),
  ];

  @override
  Future<List<RouteModel>> searchRoute({
    required Location origin,
    required Location destination,
    String? arrivalTime,
    int? maxCost,
    int? maxTransfers,
    RouteMode? mode,
  }) async {
    // 🔥 API 지연 시뮬레이션
    await Future.delayed(const Duration(seconds: 2));
    
    // 필터링
    var routes = _mockRoutes;
    
    if (mode != null) {
      routes = routes.where((r) => r.mode == mode).toList();
    }
    
    if (maxCost != null) {
      routes = routes.where((r) => r.totalCost <= maxCost).toList();
    }
    
    if (maxTransfers != null) {
      routes = routes.where((r) => r.transfers <= maxTransfers).toList();
    }
    
    return routes;
  }

  @override
  Future<RouteModel> getRouteDetail(String routeId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    return _mockRoutes.firstWhere(
      (route) => route.id == routeId,
      orElse: () => _mockRoutes.first,
    );
  }
}