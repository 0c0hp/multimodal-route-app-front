import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/route_model.dart';
import 'route_repository.dart';
import '../../../../app/config/app_constants.dart';

class RouteMockRepository implements RouteRepository {
  final Dio _dio = Dio();
  String get _apiKey => dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  // Google Directions API로 실제 경로 조회
  Future<Map<String, dynamic>?> _fetchDirections({
    required LocationModel origin,
    required LocationModel destination,
    required String mode, // driving, transit, walking
  }) async {
    try {
      final response = await _dio.get(
        'https://maps.googleapis.com/maps/api/directions/json',
        queryParameters: {
          'origin': '${origin.lat},${origin.lng}',
          'destination': '${destination.lat},${destination.lng}',
          'mode': mode,
          'language': 'ko',
          'key': _apiKey,
          if (mode == 'transit') 'transit_mode': 'subway|bus',
        },
      );

      final data = response.data;
      if (data['status'] == 'OK' && (data['routes'] as List).isNotEmpty) {
        return data['routes'][0]['legs'][0];
      }
    } catch (e) {
      // ignore: avoid_print
      print('❌ Directions API 실패 ($mode): $e');
    }
    return null;
  }

  int _parseDuration(Map<String, dynamic> leg) {
    return ((leg['duration']['value'] as int) / 60).round();
  }

  int _parseDistance(Map<String, dynamic> leg) {
    return leg['distance']['value'] as int;
  }

  // 택시 요금 계산 (서울 기준: 기본 4800원 + 131원/100m)
  int _calcTaxiFare(int distanceMeters) {
    if (distanceMeters <= 1600) return 4800;
    final raw = 4800 + ((distanceMeters - 1600) / 100 * 131);
    return (raw / 100).round() * 100;
  }

  @override
  Future<List<RouteModel>> searchRoute({
    required LocationModel origin,
    required LocationModel destination,
    required RouteMode mode,
  }) async {
    final results = await searchAllRoutes(origin: origin, destination: destination);
    final route = results[mode];
    return route != null ? [route] : [];
  }

  @override
  Future<Map<RouteMode, RouteModel>> searchAllRoutes({
    required LocationModel origin,
    required LocationModel destination,
  }) async {
    // 한국은 Google Directions API driving 모드 차단 → transit만 호출
    final transitLeg = await _fetchDirections(
      origin: origin,
      destination: destination,
      mode: 'transit',
    );

    final results = <RouteMode, RouteModel>{};

    if (transitLeg != null) {
      final transitDuration = _parseDuration(transitLeg);
      final transitDistance = _parseDistance(transitLeg);
      final steps = _parseTransitSteps(transitLeg, origin.name, destination.name);

      // 택시 소요시간: 대중교통의 60% (교통 체증 포함)
      final taxiDuration = (transitDuration * 0.6).round().clamp(10, 999);
      final taxiFare = _calcTaxiFare(transitDistance);

      // 빠르게: 지하철 + 택시 조합
      final fastDuration = (transitDuration * 0.75).round();
      results[RouteMode.fast] = RouteModel(
        id: 'fast_1',
        mode: RouteMode.fast,
        totalDuration: fastDuration,
        totalCost: 1400 + _calcTaxiFare((transitDistance * 0.3).round()),
        transfers: 1,
        arrivalTime: DateTime.now().add(Duration(minutes: fastDuration)),
        steps: [
          RouteStep(
            type: TransportType.subway,
            from: origin.name,
            to: steps.isNotEmpty ? steps.last.to : destination.name,
            duration: (fastDuration * 0.7).round(),
            cost: 1400,
            distance: (transitDistance * 0.7).round(),
          ),
          RouteStep(
            type: TransportType.taxi,
            from: steps.isNotEmpty ? steps.last.to : origin.name,
            to: destination.name,
            duration: (fastDuration * 0.3).round(),
            cost: _calcTaxiFare((transitDistance * 0.3).round()),
            distance: (transitDistance * 0.3).round(),
          ),
        ],
        recommendReason: '가장 빠른 경로입니다 (약 $fastDuration분)',
      );

      // 저렴하게: 실제 transit
      results[RouteMode.cheap] = RouteModel(
        id: 'cheap_1',
        mode: RouteMode.cheap,
        totalDuration: transitDuration,
        totalCost: 1400,
        transfers: (steps.length - 1).clamp(0, 5),
        arrivalTime: DateTime.now().add(Duration(minutes: transitDuration)),
        steps: steps,
        recommendReason: '가장 저렴한 경로입니다 (${transitLeg['duration']['text']})',
      );

      // 택시만: transit 거리 기반 요금/시간 추정
      results[RouteMode.taxi] = RouteModel(
        id: 'taxi_1',
        mode: RouteMode.taxi,
        totalDuration: taxiDuration,
        totalCost: taxiFare,
        transfers: 0,
        arrivalTime: DateTime.now().add(Duration(minutes: taxiDuration)),
        steps: [
          RouteStep(
            type: TransportType.taxi,
            from: origin.name,
            to: destination.name,
            duration: taxiDuration,
            cost: taxiFare,
            distance: transitDistance,
          ),
        ],
        recommendReason: '환승 없이 편안하게 (약 $taxiDuration분, ${_formatFare(taxiFare)})',
      );

      // 맞춤형: transit 기반 AI 추천
      results[RouteMode.custom] = RouteModel(
        id: 'custom_1',
        mode: RouteMode.custom,
        totalDuration: transitDuration,
        totalCost: 1400,
        transfers: (steps.length - 1).clamp(0, 5),
        arrivalTime: DateTime.now().add(Duration(minutes: transitDuration)),
        steps: steps,
        recommendReason: 'AI가 추천하는 최적 경로 (${transitLeg['duration']['text']})',
      );
    }

    // API 실패 시 폴백
    if (results.isEmpty) {
      return _getFallbackRoutes(origin, destination);
    }

    return results;
  }

  List<RouteStep> _parseTransitSteps(
    Map<String, dynamic> leg,
    String originName,
    String destName,
  ) {
    final steps = <RouteStep>[];
    final rawSteps = leg['steps'] as List? ?? [];

    String? lastTransitStop; // 직전 transit 도착역명 추적

    for (final step in rawSteps) {
      final travelMode = step['travel_mode'] as String;
      final duration = ((step['duration']['value'] as int) / 60).round();
      final distance = step['distance']['value'] as int;

      if (travelMode == 'WALKING') {
        if (duration < 2) continue; // 2분 미만 도보 생략

        // 도보 from/to: 직전 transit 역명 → 다음 transit 역명으로 표시
        final nextTransitStop = _findNextTransitStop(rawSteps, rawSteps.indexOf(step));
        final walkFrom = lastTransitStop ?? originName;
        final walkTo = nextTransitStop ?? destName;

        if (walkFrom == walkTo) continue; // 같은 곳이면 생략

        steps.add(RouteStep(
          type: TransportType.walk,
          from: walkFrom,
          to: walkTo,
          duration: duration,
          distance: distance,
        ));
      } else if (travelMode == 'TRANSIT') {
        final transitDetails = step['transit_details'];
        final vehicle = transitDetails?['line']?['vehicle']?['type'] ?? 'BUS';
        final lineName = transitDetails?['line']?['short_name'] ??
            transitDetails?['line']?['name'] ?? '';
        final departStop = transitDetails?['departure_stop']?['name'] ?? originName;
        final arrivalStop = transitDetails?['arrival_stop']?['name'] ?? destName;

        lastTransitStop = arrivalStop;

        steps.add(RouteStep(
          type: vehicle == 'SUBWAY' ? TransportType.subway : TransportType.bus,
          from: departStop,
          to: arrivalStop,
          duration: duration,
          cost: 1400,
          distance: distance,
          line: lineName,
        ));
      }
    }

    return steps.isEmpty
        ? [RouteStep(type: TransportType.subway, from: originName, to: destName, duration: _parseDuration(leg), cost: 1400, distance: _parseDistance(leg))]
        : steps;
  }

  String? _findNextTransitStop(List rawSteps, int currentIndex) {
    for (int i = currentIndex + 1; i < rawSteps.length; i++) {
      if (rawSteps[i]['travel_mode'] == 'TRANSIT') {
        return rawSteps[i]['transit_details']?['departure_stop']?['name'];
      }
    }
    return null;
  }

  String _formatFare(int fare) {
    return '${(fare / 1000).toStringAsFixed(1)}천원';
  }

  @override
  Future<RouteModel> getRouteDetail(String routeId) async {
    throw UnimplementedError();
  }

  // API 실패 시 폴백 데이터
  Map<RouteMode, RouteModel> _getFallbackRoutes(LocationModel origin, LocationModel destination) {
    return {
      RouteMode.fast: RouteModel(id: 'fast_1', mode: RouteMode.fast, totalDuration: 60, totalCost: 15000, transfers: 1, arrivalTime: DateTime.now().add(const Duration(minutes: 60)), steps: [RouteStep(type: TransportType.taxi, from: origin.name, to: destination.name, duration: 60, cost: 15000, distance: 30000)], recommendReason: '빠른 경로'),
      RouteMode.cheap: RouteModel(id: 'cheap_1', mode: RouteMode.cheap, totalDuration: 90, totalCost: 1400, transfers: 2, arrivalTime: DateTime.now().add(const Duration(minutes: 90)), steps: [RouteStep(type: TransportType.subway, from: origin.name, to: destination.name, duration: 90, cost: 1400, distance: 30000)], recommendReason: '저렴한 경로'),
      RouteMode.taxi: RouteModel(id: 'taxi_1', mode: RouteMode.taxi, totalDuration: 60, totalCost: 25000, transfers: 0, arrivalTime: DateTime.now().add(const Duration(minutes: 60)), steps: [RouteStep(type: TransportType.taxi, from: origin.name, to: destination.name, duration: 60, cost: 25000, distance: 30000)], recommendReason: '택시 경로'),
      RouteMode.custom: RouteModel(id: 'custom_1', mode: RouteMode.custom, totalDuration: 85, totalCost: 1400, transfers: 1, arrivalTime: DateTime.now().add(const Duration(minutes: 85)), steps: [RouteStep(type: TransportType.subway, from: origin.name, to: destination.name, duration: 85, cost: 1400, distance: 30000)], recommendReason: 'AI 추천 경로'),
    };
  }
}
