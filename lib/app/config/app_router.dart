import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/social_login_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/map_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/mypage/presentation/pages/mypage_page.dart';
import '../../features/route/presentation/pages/location_search_page.dart';
import '../../features/route/presentation/pages/route_result_page.dart';
import '../../features/route/presentation/pages/navigation_guide_page.dart';
import '../../features/mypage/presentation/pages/edit_profile_page.dart';
import '../../features/mypage/presentation/pages/max_transfers_page.dart';
import '../../features/mypage/presentation/pages/max_walk_time_page.dart';
import '../../features/mypage/presentation/pages/default_mode_page.dart';
import '../core/widgets/main_scaffold.dart';
import 'app_routes.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.socialLogin,
  routes: [
    // ✅ 인증 관련 (네비게이션 바 없음)
    GoRoute(
      path: AppRoutes.socialLogin,
      builder: (context, state) => const SocialLoginPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupPage(),
    ),
    
    // ✅ 네비게이션 바가 있는 페이지들
    ShellRoute(
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: AppRoutes.map,
          builder: (context, state) => const MapPage(),
        ),
        GoRoute(
          path: AppRoutes.favorites,
          builder: (context, state) => const FavoritesPage(),
        ),
        GoRoute(
          path: AppRoutes.mypage,
          builder: (context, state) => const MyPagePage(),
        ),
      ],
    ),
    
    // ✅ 네비게이션 바가 없는 페이지들
    GoRoute(
      path: AppRoutes.locationSearch,
      builder: (context, state) {
        final isOrigin = state.uri.queryParameters['isOrigin'] == 'true';
        return LocationSearchPage(isOrigin: isOrigin);
      },
    ),
    // ✅ 수정: initialTab 파라미터 받기
    GoRoute(
      path: AppRoutes.routeResult,
      builder: (context, state) {
        final initialTab = state.uri.queryParameters['initialTab'];
        return RouteResultPage(
          initialTab: initialTab != null ? int.parse(initialTab) : 3,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.navigationGuide,
      builder: (context, state) {
        final route = state.extra;
        return NavigationGuidePage(route: route as dynamic);
      },
    ),
    GoRoute(
      path: AppRoutes.editProfile,
      builder: (context, state) {
        final initialTab = state.uri.queryParameters['tab'];
        return EditProfilePage(
          initialTab: initialTab != null ? int.parse(initialTab) : 0,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.maxTransfers,
      builder: (context, state) => const MaxTransfersPage(),
    ),
    GoRoute(
      path: AppRoutes.maxWalkTime,
      builder: (context, state) => const MaxWalkTimePage(),
    ),
    GoRoute(
      path: AppRoutes.defaultMode,
      builder: (context, state) => const DefaultModePage(),
    ),
  ],
);