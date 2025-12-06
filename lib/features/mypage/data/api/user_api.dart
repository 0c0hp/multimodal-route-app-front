import 'package:dio/dio.dart';
import '../models/user_preferences.dart';

class UserApi {
  final Dio dio;

  UserApi(this.dio);

  // 사용자 설정 조회
  Future<UserPreferences> getPreferences() async {
    final response = await dio.get('/user/preferences');
    return UserPreferences.fromJson(response.data['data']);
  }

  // 사용자 설정 업데이트
  Future<void> updatePreferences(UserPreferences preferences) async {
    await dio.put(
      '/user/preferences',
      data: preferences.toJson(),
    );
  }
}