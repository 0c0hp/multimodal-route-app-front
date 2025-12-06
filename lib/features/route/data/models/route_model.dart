import '../../../../app/config/app_constants.dart';

// ✅ LocationModel
class LocationModel {
  final String name;
  final String address;
  final double lat;
  final double lng;

  LocationModel({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'lat': lat,
      'lng': lng,
    };
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name'],
      address: json['address'],
      lat: json['lat'],
      lng: json['lng'],
    );
  }
}

// RouteModel
class RouteModel {
  final String id;
  final RouteMode mode;
  final int totalDuration;
  final int totalCost;
  final int transfers;
  final DateTime arrivalTime;
  final List<RouteStep> steps;
  final String? recommendReason;

  RouteModel({
    required this.id,
    required this.mode,
    required this.totalDuration,
    required this.totalCost,
    required this.transfers,
    required this.arrivalTime,
    required this.steps,
    this.recommendReason,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.name, // 👈 수정!
      'totalDuration': totalDuration,
      'totalCost': totalCost,
      'transfers': transfers,
      'arrivalTime': arrivalTime.toIso8601String(),
      'steps': steps.map((s) => s.toJson()).toList(),
      'recommendReason': recommendReason,
    };
  }

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      id: json['id'],
      mode: RouteMode.values.byName(json['mode']), // 👈 수정!
      totalDuration: json['totalDuration'],
      totalCost: json['totalCost'],
      transfers: json['transfers'],
      arrivalTime: DateTime.parse(json['arrivalTime']),
      steps: (json['steps'] as List).map((s) => RouteStep.fromJson(s)).toList(),
      recommendReason: json['recommendReason'],
    );
  }
}

// RouteStep
class RouteStep {
  final TransportType type;
  final String from;
  final String to;
  final int duration;
  final int? cost;
  final int? distance;
  final String? line;

  RouteStep({
    required this.type,
    required this.from,
    required this.to,
    required this.duration,
    this.cost,
    this.distance,
    this.line,
  });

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

  Map<String, dynamic> toJson() {
    return {
      'type': type.name, // 👈 수정!
      'from': from,
      'to': to,
      'duration': duration,
      'cost': cost,
      'distance': distance,
      'line': line,
    };
  }

  factory RouteStep.fromJson(Map<String, dynamic> json) {
    return RouteStep(
      type: TransportType.values.byName(json['type']), // 👈 수정!
      from: json['from'],
      to: json['to'],
      duration: json['duration'],
      cost: json['cost'],
      distance: json['distance'],
      line: json['line'],
    );
  }
}