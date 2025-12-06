import '../models/user_preferences.dart';
import 'user_repository.dart';

class UserMockRepository implements UserRepository {
  UserPreferences _preferences = UserPreferences(
    defaultMode: 'custom',
    maxTransfers: 3,
    maxWalkMinutes: 10,
    departureNotification: true,
    voiceGuidance: true,
  );

  @override
  Future<UserPreferences> getPreferences() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _preferences;
  }

  @override
  Future<void> updatePreferences(UserPreferences preferences) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _preferences = preferences;
  }
}