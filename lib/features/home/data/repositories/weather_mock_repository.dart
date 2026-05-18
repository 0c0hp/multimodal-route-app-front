import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';
import 'weather_repository.dart';

class WeatherMockRepository implements WeatherRepository {
  @override
  Future<WeatherModel> getWeather() async {
    try {
      final apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';
      if (apiKey.isEmpty) return _getSeasonWeather();

      final dio = Dio();
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'lat': 37.5665,
          'lon': 126.9780,
          'appid': apiKey,
          'units': 'metric',
          'lang': 'kr',
        },
      );

      final data = response.data;
      print('✅ [날씨 API 연동 성공] 실제 데이터: ${data['main']['temp']}°C, ${data['weather'][0]['description']}');
      final temp = (data['main']['temp'] as num).round();
      final humidity = data['main']['humidity'] as int;
      final weatherInfo = data['weather'][0];
      final conditionId = weatherInfo['id'] as int;
      final description = weatherInfo['description'] as String? ?? '맑음';
      final rainMm = (data['rain']?['1h'] as num?)?.toDouble() ?? 0.0;
      final precipitation = rainMm > 0 ? (rainMm * 10).clamp(0, 100).round() : 0;

      return WeatherModel(
        temp: temp,
        condition: description,
        humidity: humidity,
        icon: _iconFromId(conditionId),
        description: description,
        precipitation: precipitation,
      );
    } catch (e) {
      print('❌ [날씨 API 실패] $e');
      return _getSeasonWeather();
    }
  }

  String _iconFromId(int id) {
    if (id >= 200 && id < 300) return '⛈️';
    if (id >= 300 && id < 600) return '🌧️';
    if (id >= 600 && id < 700) return '❄️';
    if (id >= 700 && id < 800) return '🌫️';
    if (id == 800) return '☀️';
    return '⛅';
  }

  WeatherModel _getSeasonWeather() {
    final month = DateTime.now().month;
    if (month >= 12 || month <= 2) {
      return WeatherModel(temp: 2, condition: '맑음', humidity: 55, icon: '🌥️', description: '맑음', precipitation: 0);
    } else if (month <= 5) {
      return WeatherModel(temp: 13, condition: '맑음', humidity: 58, icon: '☀️', description: '맑음', precipitation: 5);
    } else if (month <= 8) {
      return WeatherModel(temp: 30, condition: '흐림', humidity: 80, icon: '⛅', description: '흐리고 습함', precipitation: 30);
    } else {
      return WeatherModel(temp: 14, condition: '맑음', humidity: 55, icon: '☀️', description: '맑음', precipitation: 0);
    }
  }
}
