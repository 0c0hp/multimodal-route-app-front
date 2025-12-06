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