import '../models/weather_model.dart';
import 'weather_repository.dart';

class WeatherMockRepository implements WeatherRepository {
  @override
  Future<WeatherModel> getWeather() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock 날씨 데이터
    return WeatherModel(
      temp: 15,                    // ✅ temp
      condition: '맑음',
      humidity: 60,
      icon: '☀️',
      description: '화창한 날씨',   // ✅ 추가
      precipitation: 0,            // ✅ 추가 (강수확률 0%)
    );
  }
}