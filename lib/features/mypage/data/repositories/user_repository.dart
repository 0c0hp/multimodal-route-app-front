import '../models/user_preferences.dart';

abstract class UserRepository {
  Future<UserPreferences> getPreferences();
  Future<void> updatePreferences(UserPreferences preferences);
}