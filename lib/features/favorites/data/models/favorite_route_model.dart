import '../../../route/data/models/route_model.dart';

class FavoriteRoute {
  final String id;
  final String name; // 사용자 지정 이름 (예: "출근길")
  final RouteModel route; // 전체 경로 정보
  final DateTime createdAt;

  FavoriteRoute({
    required this.id,
    required this.name,
    required this.route,
    required this.createdAt,
  });

  // 출발지 → 도착지 표시용
  String get routeDisplay {
    if (route.steps.isEmpty) return '';
    return '${route.steps.first.from} → ${route.steps.last.to}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'route': route.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FavoriteRoute.fromJson(Map<String, dynamic> json) {
    return FavoriteRoute(
      id: json['id'],
      name: json['name'],
      route: RouteModel.fromJson(json['route']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  FavoriteRoute copyWith({
    String? id,
    String? name,
    RouteModel? route,
    DateTime? createdAt,
  }) {
    return FavoriteRoute(
      id: id ?? this.id,
      name: name ?? this.name,
      route: route ?? this.route,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}