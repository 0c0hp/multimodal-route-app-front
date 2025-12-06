import 'package:dio/dio.dart';
import '../models/user_model.dart';

class AuthApi {
  final Dio dio;

  AuthApi(this.dio);

  // 이메일 로그인
  Future<UserModel> login(String email, String password) async {
    final response = await dio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    
    return UserModel.fromJson(response.data['data']);
  }

  // 회원가입
  Future<UserModel> signup(String email, String password) async {
    final response = await dio.post(
      '/auth/signup',
      data: {
        'email': email,
        'password': password,
      },
    );
    
    return UserModel.fromJson(response.data['data']);
  }

  // 소셜 로그인
  Future<UserModel> socialLogin(String provider) async {
    final response = await dio.post(
      '/auth/social/$provider',
    );
    
    return UserModel.fromJson(response.data['data']);
  }

  // 로그아웃
  Future<void> logout() async {
    await dio.post('/auth/logout');
  }

  // 현재 사용자 정보
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await dio.get('/auth/me');
      return UserModel.fromJson(response.data['data']);
    } catch (e) {
      return null;
    }
  }
}