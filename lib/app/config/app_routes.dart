class AppRoutes {
  // 인증
  static const String socialLogin = '/';  // ✅ 초기 화면
  static const String login = '/login';  // ✅ 추가
  static const String signup = '/signup';  // ✅ 추가
  
  // 메인 네비게이션
  static const String home = '/home';
  static const String map = '/map';
  static const String favorites = '/favorites';
  static const String mypage = '/mypage';
  
  // 경로 관련
  static const String locationSearch = '/location-search';
  static const String routeResult = '/route-result';
  static const String navigationGuide = '/navigation-guide';
  
  // 마이페이지 설정
  static const String editProfile = '/edit-profile';
  static const String maxTransfers = '/max-transfers';
  static const String maxWalkTime = '/max-walk-time';
  static const String defaultMode = '/default-mode';
}