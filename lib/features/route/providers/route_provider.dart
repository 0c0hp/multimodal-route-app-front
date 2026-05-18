import 'package:flutter/foundation.dart';
import '../data/models/route_model.dart';
import '../data/repositories/route_repository.dart';
import '../../../../app/config/app_constants.dart';

class RouteProvider with ChangeNotifier {
  final RouteRepository repository;
  
  LocationModel? _origin;
  LocationModel? _destination;
  RouteMode _selectedMode = RouteMode.custom;
  String? _customNaturalLanguage;
  DateTime? _desiredArrivalTime;
  
  // ✅ 각 모드별로 경로 저장
  RouteModel? _fastRoute;
  RouteModel? _cheapRoute;
  RouteModel? _taxiRoute;
  RouteModel? _customRoute;
  
  List<RouteModel> _routes = [];
  bool _isLoading = false;
  String? _error;

  RouteProvider(this.repository);

  // Getters
  LocationModel? get origin => _origin;
  LocationModel? get destination => _destination;
  RouteMode get selectedMode => _selectedMode;
  String? get customNaturalLanguage => _customNaturalLanguage;
  DateTime? get desiredArrivalTime => _desiredArrivalTime;

  // 시간 내 도달 불가능 여부
  bool get noRouteInTime {
    if (_desiredArrivalTime == null) return false;
    final routes = [_fastRoute, _cheapRoute, _taxiRoute, _customRoute].whereType<RouteModel>();
    if (routes.isEmpty) return false;
    return routes.every((r) => r.arrivalTime.isAfter(_desiredArrivalTime!));
  }
  List<RouteModel> get routes => _routes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // ✅ 각 모드별 경로 getter
  RouteModel? get fastRoute => _fastRoute;
  RouteModel? get cheapRoute => _cheapRoute;
  RouteModel? get taxiRoute => _taxiRoute;
  RouteModel? get customRoute => _customRoute;

  void setOrigin(LocationModel location) {
    _origin = location;
    notifyListeners();
  }

  void setDestination(LocationModel location) {
    _destination = location;
    notifyListeners();
  }

  void setDesiredArrivalTime(DateTime? time) {
    _desiredArrivalTime = time;
    notifyListeners();
  }

  void setMode(RouteMode mode) {
    _selectedMode = mode;
    notifyListeners();
  }
  
  void setCustomNaturalLanguage(String? text) {
    _customNaturalLanguage = text;
    notifyListeners();
  }

  // ✅ 새로 추가: 전체 검색 (4가지 모드 한번에)
  Future<void> searchAllRoutes() async {
    if (_origin == null || _destination == null) {
      _error = '출발지와 도착지를 입력해주세요';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await repository.searchAllRoutes(
        origin: _origin!,
        destination: _destination!,
      );
      
      // ✅ 각 모드별로 저장
      _fastRoute = results[RouteMode.fast];
      _cheapRoute = results[RouteMode.cheap];
      _taxiRoute = results[RouteMode.taxi];
      _customRoute = results[RouteMode.custom];
      
      // ✅ routes 리스트도 업데이트
      _routes = results.values.toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _routes = [];
      _fastRoute = null;
      _cheapRoute = null;
      _taxiRoute = null;
      _customRoute = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ 기존: 단일 모드 검색 (API 연동 시 사용 가능)
  Future<void> searchRoute() async {
    if (_origin == null || _destination == null) {
      _error = '출발지와 도착지를 입력해주세요';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _routes = await repository.searchRoute(
        origin: _origin!,
        destination: _destination!,
        mode: _selectedMode,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      _routes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearRoutes() {
    _routes = [];
    _fastRoute = null;
    _cheapRoute = null;
    _taxiRoute = null;
    _customRoute = null;
    _error = null;
    notifyListeners();
  }

  void reset() {
    _origin = null;
    _destination = null;
    _selectedMode = RouteMode.custom;
    _customNaturalLanguage = null;
    _routes = [];
    _fastRoute = null;
    _cheapRoute = null;
    _taxiRoute = null;
    _customRoute = null;
    _error = null;
    notifyListeners();
  }
}