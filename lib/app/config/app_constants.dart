import 'package:flutter/material.dart';

class AppConstants {
  // 🎨 색상
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color secondaryBlue = Color(0xFF03A9F4);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningRed = Color(0xFFF44336);
  
  // 📏 크기
  static const double buttonHeight = 48.0;
  static const double borderRadius = 12.0;
  static const double cardPadding = 16.0;
  static const double spacing = 8.0;
  
  // 🔢 제한값
  static const int maxTransfers = 5;
  static const int maxSearchResults = 20;
  static const int maxRecentSearches = 10;
  
  // 📝 텍스트
  static const String appName = 'Multimodal Route';
  static const String searchHint = '목적지를 입력하세요';
  static const String noResultsMessage = '검색 결과가 없습니다';
  static const String loadingMessage = '경로를 검색 중입니다...';
  
  // 🗺️ 지도
  static const double defaultZoom = 15.0;
  static const double defaultLat = 37.4511; // 가천대
  static const double defaultLng = 127.1286;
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