import 'package:flutter/material.dart';

class AppConstants {
  // 🎨 색상
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color secondaryBlue = Color(0xFF03A9F4);

  // 📏 크기
  static const double buttonHeight = 48.0;
  static const double borderRadius = 12.0;

  // 📝 텍스트
  static const String appName = 'Multimodal Route';

  // 🔢 설정 센티넬 값 (99 = 상관없음)
  static const int unlimited = 99;
}

enum RouteMode {
  fast,      // 빠르게
  cheap,     // 저렴하게
  taxi,      // 택시만
  custom,    // 맞춤형 (추천)
}

enum TransportType {
  subway,
  bus,
  taxi,
  walk,
}

extension TransportTypeX on TransportType {
  Color get color {
    switch (this) {
      case TransportType.subway: return Colors.blue;
      case TransportType.bus:    return Colors.green;
      case TransportType.taxi:   return Colors.orange;
      case TransportType.walk:   return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case TransportType.subway: return Icons.subway;
      case TransportType.bus:    return Icons.directions_bus;
      case TransportType.taxi:   return Icons.local_taxi;
      case TransportType.walk:   return Icons.directions_walk;
    }
  }
}