import 'package:flutter/material.dart';
import '../data/repositories/route_repository.dart';
import '../data/models/route_model.dart';
import '../../../app/config/app_constants.dart';

class RouteProvider with ChangeNotifier {
  final RouteRepository _repository;

  RouteProvider(this._repository);

  // 🔥 상태
  List<RouteModel> _routes = [];
  bool _isLoading = false;
  String? _error;
  RouteMode _selectedMode = RouteMode.custom;

  // 🔥 Getters
  List<RouteModel> get routes => _routes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  RouteMode get selectedMode => _selectedMode;
  
  // 모드별 경로 필터링
  List<RouteModel> getRoutesByMode(RouteMode mode) {
    return _routes.where((r) => r.mode == mode).toList();
  }

  // 모드 변경
  void setMode(RouteMode mode) {
    _selectedMode = mode;
    notifyListeners();
  }

  // 🔥 경로 검색
  Future<void> searchRoute({
    required Location origin,
    required Location destination,
    String? arrivalTime,
    int? maxCost,
    int? maxTransfers,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _routes = await _repository.searchRoute(
        origin: origin,
        destination: destination,
        arrivalTime: arrivalTime,
        maxCost: maxCost,
        maxTransfers: maxTransfers,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // 경로 상세
  Future<RouteModel?> getRouteDetail(String routeId) async {
    try {
      return await _repository.getRouteDetail(routeId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}