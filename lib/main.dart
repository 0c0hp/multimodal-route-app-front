import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';  // 👈 추가!
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

// App
import 'app/config/app_router.dart';

// ============================================
// 📌 Auth
// ============================================
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/data/repositories/auth_mock_repository.dart';
import 'features/auth/data/repositories/auth_api_repository.dart';
import 'features/auth/data/api/auth_api.dart';

// ============================================
// 📌 Route
// ============================================
import 'features/route/providers/route_provider.dart';
import 'features/route/data/repositories/route_mock_repository.dart';
import 'features/route/data/repositories/route_api_repository.dart';
import 'features/route/data/api/route_api.dart';

// ============================================
// 📌 MyPage
// ============================================
import 'features/mypage/providers/user_preferences_provider.dart';
import 'features/mypage/data/repositories/user_mock_repository.dart';
import 'features/mypage/data/repositories/user_api_repository.dart';
import 'features/mypage/data/api/user_api.dart';

// ============================================
// 📌 Favorites
// ============================================
import 'features/favorites/providers/favorite_provider.dart';
import 'features/favorites/data/repositories/favorite_mock_repository.dart';

// ============================================
// 📌 Weather
// ============================================
import 'features/home/providers/weather_provider.dart';
import 'features/home/data/repositories/weather_mock_repository.dart';
import 'features/home/data/repositories/weather_api_repository.dart';
import 'features/home/data/api/weather_api.dart';

// ✅ main 함수 수정 (async 추가)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ .env 파일 로드
  await dotenv.load(fileName: ".env");
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ============================================
    // ⚙️ API 연동 설정
    // ============================================
    // 🔧 이 값만 true → false로 바꾸면 모든 API가 연동됨!
    const bool useMock = true;

    // Dio 설정 (API 모드용)
    final dio = Dio(BaseOptions(
      baseUrl: 'http://localhost:3000/api',  // 🔧 실제 서버 주소로 변경
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ));

    return MultiProvider(
      providers: [
        // ============================================
        // 📌 Auth Provider
        // ============================================
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            useMock
                ? AuthMockRepository()
                : AuthApiRepository(AuthApi(dio)),
          ),
        ),
        
        // ============================================
        // 📌 Route Provider
        // ============================================
        ChangeNotifierProvider(
          create: (_) => RouteProvider(
            useMock
                ? RouteMockRepository()
                : RouteApiRepository(RouteApi(dio)),
          ),
        ),
        
        // ============================================
        // 📌 User Preferences Provider
        // ============================================
        ChangeNotifierProvider(
          create: (_) => UserPreferencesProvider(
            useMock
                ? UserMockRepository()
                : UserApiRepository(UserApi(dio)),
          ),
        ),
        
        // ============================================
        // 📌 Favorites Provider (항상 Mock)
        // ============================================
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(
            FavoriteMockRepository(),
          ),
        ),
        
        // ============================================
        // 📌 Weather Provider
        // ============================================
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            useMock
                ? WeatherMockRepository()
                : WeatherApiRepository(WeatherApi(dio)),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'Multimodal Route App',
        
        // ============================================
        // 🇰🇷 한글 설정 추가!
        // ============================================
        locale: const Locale('ko', 'KR'),
        supportedLocales: const [
          Locale('ko', 'KR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ============================================
// 📋 API 연동 체크리스트
// ============================================
/*

✅ 한 줄만 바꾸면 끝!

Step 1: useMock = false로 변경
----------------------------------------
const bool useMock = false;  // ← true를 false로!


Step 2: 서버 주소 변경
----------------------------------------
baseUrl: 'http://your-server.com/api',  // ← 실제 서버 주소


✅ 자동으로 전환되는 것들:
- Auth (로그인/회원가입/소셜 로그인)
- Route (경로 검색)
- User Preferences (사용자 설정)
- Weather (날씨)

⚠️ 항상 Mock으로 유지:
- Favorites (즐겨찾기) - 서버 필요 없음


📝 추가 설정 필요한 것들:
1. weather_api.dart에 OpenWeatherMap API 키 입력
2. auth_api.dart에 소셜 로그인 설정 (선택)
3. Backend 서버 실행

*/