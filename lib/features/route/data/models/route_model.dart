import '../../../../app/config/app_constants.dart';

class RouteModel {
  final String id;
  final int totalCost;
  final int totalDuration; // 분
  final int transfers;
  final DateTime arrivalTime;
  final List<RouteStep> steps;
  final String? recommendReason;
  final RouteMode mode;

  RouteModel({
    required this.id,
    required this.totalCost,
    required this.totalDuration,
    required this.transfers,
    required this.arrivalTime,
    required this.steps,
    this.recommendReason,
    this.mode = RouteMode.custom,
  });
}

class RouteStep {
  final TransportType type;
  final String? line; // 지하철/버스 노선
  final String from;
  final String to;
  final int duration; // 분
  final int? cost;
  final int? distance; // 미터
  final String? color; // 노선 색상

  RouteStep({
    required this.type,
    this.line,
    required this.from,
    required this.to,
    required this.duration,
    this.cost,
    this.distance,
    this.color,
  });
  
  // 🚇 교통수단 아이콘
  String get icon {
    switch (type) {
      case TransportType.subway:
        return '🚇';
      case TransportType.bus:
        return '🚌';
      case TransportType.taxi:
        return '🚕';
      case TransportType.walk:
        return '🚶';
    }
  }
  
  // 📝 교통수단 이름
  String get typeName {
    switch (type) {
      case TransportType.subway:
        return '지하철';
      case TransportType.bus:
        return '버스';
      case TransportType.taxi:
        return '택시';
      case TransportType.walk:
        return '도보';
    }
  }
}

class Location {
  final double lat;
  final double lng;
  final String name;
  final String address;

  Location({
    required this.lat,
    required this.lng,
    required this.name,
    required this.address,
  });
}