import '../models/user_model.dart';
import 'auth_repository.dart';

class AuthMockRepository implements AuthRepository {
  UserModel? _currentUser;

  @override
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock 로그인 (아무 이메일이나 허용)
    _currentUser = UserModel(
      id: 'mock_user_123',
      email: email,
      name: '테스트 사용자',
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    
    return _currentUser!;
  }

  @override
  Future<UserModel> signup(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock 회원가입
    _currentUser = UserModel(
      id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: email.split('@')[0],
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    
    return _currentUser!;
  }

  @override
  Future<UserModel> socialLogin(String provider) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock 소셜 로그인
    _currentUser = UserModel(
      id: 'mock_${provider}_user_123',
      email: 'user@$provider.com',
      name: '$provider 사용자',
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _currentUser;
  }
}