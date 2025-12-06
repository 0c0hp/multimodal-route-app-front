import '../models/user_model.dart';
import '../api/auth_api.dart';
import 'auth_repository.dart';

class AuthApiRepository implements AuthRepository {
  final AuthApi api;

  AuthApiRepository(this.api);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      return await api.login(email, password);
    } catch (e) {
      throw Exception('로그인에 실패했습니다: $e');
    }
  }

  @override
  Future<UserModel> signup(String email, String password) async {
    try {
      return await api.signup(email, password);
    } catch (e) {
      throw Exception('회원가입에 실패했습니다: $e');
    }
  }

  @override
  Future<UserModel> socialLogin(String provider) async {
    try {
      return await api.socialLogin(provider);
    } catch (e) {
      throw Exception('소셜 로그인에 실패했습니다: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await api.logout();
    } catch (e) {
      throw Exception('로그아웃에 실패했습니다: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      return await api.getCurrentUser();
    } catch (e) {
      return null;
    }
  }
}