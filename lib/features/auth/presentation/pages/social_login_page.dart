import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../widgets/social_login_button.dart';
import '../../../../app/config/app_routes.dart';

class SocialLoginPage extends StatelessWidget {
  const SocialLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // 아이콘
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.directions_transit,
                  size: 48,
                  color: Colors.blue,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // 타이틀
              const Text(
                '빠르고 편안한 이동의 시작',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 8),
              
              const Text(
                '소셜 계정으로 간편하게 시작하세요',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // 카카오 로그인
              SocialLoginButton(
                provider: 'kakao',
                onPressed: () => _handleSocialLogin(context, 'kakao'),
              ),
              
              const SizedBox(height: 12),
              
              // 네이버 로그인
              SocialLoginButton(
                provider: 'naver',
                onPressed: () => _handleSocialLogin(context, 'naver'),
              ),
              
              const SizedBox(height: 12),
              
              // Google 로그인
              SocialLoginButton(
                provider: 'google',
                onPressed: () => _handleSocialLogin(context, 'google'),
              ),
              
              const SizedBox(height: 32),
              
              // 이메일 로그인/회원가입 링크
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => context.push(AppRoutes.login),
                    child: const Text('이메일로 로그인'),
                  ),
                  Container(
                    width: 1,
                    height: 12,
                    color: Colors.grey[300],
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.signup),
                    child: const Text('회원가입'),
                  ),
                ],
              ),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSocialLogin(BuildContext context, String provider) async {
    final authProvider = context.read<AuthProvider>();
    
    final success = await authProvider.socialLogin(provider);
    
    if (success) {
      // ✅ 약간의 딜레이 후 네비게이션
      await Future.delayed(const Duration(milliseconds: 100));
      if (context.mounted) {
        context.go(AppRoutes.home);
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authProvider.error ?? '로그인에 실패했습니다')),
        );
      }
    }
  }
}