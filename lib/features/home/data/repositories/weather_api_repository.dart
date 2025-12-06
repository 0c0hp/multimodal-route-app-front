import '../models/weather_model.dart';
import '../api/weather_api.dart';
import 'weather_repository.dart';

class WeatherApiRepository implements WeatherRepository {
  final WeatherApi api;

  WeatherApiRepository(this.api);

  @override
  Future<WeatherModel> getWeather() async {
    try {
      return await api.getWeather();
    } catch (e) {
      throw Exception('날씨 정보를 불러오는데 실패했습니다: $e');
    }
  }
}