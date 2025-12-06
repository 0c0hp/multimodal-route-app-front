import '../models/user_preferences.dart';
import '../api/user_api.dart';
import 'user_repository.dart';

class UserApiRepository implements UserRepository {
  final UserApi api;

  UserApiRepository(this.api);

  @override
  Future<UserPreferences> getPreferences() async {
    try {
      return await api.getPreferences();
    } catch (e) {
      throw Exception('사용자 설정을 불러오는데 실패했습니다: $e');
    }
  }

  @override
  Future<void> updatePreferences(UserPreferences preferences) async {
    try {
      await api.updatePreferences(preferences);
    } catch (e) {
      throw Exception('사용자 설정 업데이트에 실패했습니다: $e');
    }
  }
}