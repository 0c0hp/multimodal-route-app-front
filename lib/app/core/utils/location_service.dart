import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

class LocationService {
  // Logger 인스턴스 생성
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 50,
      colors: true,
      printEmojis: true,
      printTime: false,
    ),
  );

  /// 기본 위치 (홍대입구역)
  static const LatLng defaultLocation = LatLng(37.5563, 126.9233);

  /// 위치 권한 확인 및 요청
  static Future<bool> handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 위치 서비스 활성화 확인
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _logger.w('위치 서비스가 비활성화되어 있습니다.');
      return false;
    }

    // 권한 확인
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _logger.w('위치 권한이 거부되었습니다.');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _logger.w('위치 권한이 영구적으로 거부되었습니다.');
      return false;
    }

    _logger.i('위치 권한이 허용되었습니다.');
    return true;
  }

  /// 현재 위치 가져오기
  static Future<Position?> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _logger.i('현재 위치: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      _logger.e('위치 가져오기 실패', error: e);
      return null;
    }
  }

  /// Position을 LatLng으로 변환
  static LatLng positionToLatLng(Position position) {
    return LatLng(position.latitude, position.longitude);
  }
}