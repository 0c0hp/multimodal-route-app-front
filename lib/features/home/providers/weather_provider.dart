import 'package:flutter/foundation.dart';
import '../data/models/weather_model.dart';
import '../data/repositories/weather_repository.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherRepository repository;
  
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;

  WeatherProvider(this.repository) {
    loadWeather();
  }

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadWeather() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await repository.getWeather();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ fetchWeather 메서드 추가
  Future<void> fetchWeather() async {
    await loadWeather();
  }

  Future<void> refresh() async {
    await loadWeather();
  }

  // ✅ getWeatherIcon 메서드 추가
  String getWeatherIcon() {
    if (_weather == null) return '☀️';
    return _weather!.icon;
  }

  // ✅ getWeatherMessage 메서드 추가
  String getWeatherMessage() {
    if (_weather == null) return '날씨 정보를 불러오는 중...';
    
    final temp = _weather!.temp;
    final condition = _weather!.condition;
    
    if (temp >= 28) {
      return '더운 날씨입니다. 대중교통 이용을 권장합니다.';
    } else if (temp <= 5) {
      return '추운 날씨입니다. 따뜻하게 입으세요.';
    } else if (condition.contains('비') || condition.contains('rain')) {
      return '비가 옵니다. 우산을 챙기세요.';
    } else if (condition.contains('눈') || condition.contains('snow')) {
      return '눈이 옵니다. 미끄러지지 않도록 조심하세요.';
    } else {
      return '좋은 날씨입니다. 즐거운 하루 되세요!';
    }
  }
}