import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signup(String email, String password);
  Future<UserModel> socialLogin(String provider); // kakao, naver, google
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}