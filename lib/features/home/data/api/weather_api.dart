import 'package:dio/dio.dart';
import '../models/weather_model.dart';

class WeatherApi {
  final Dio dio;

  WeatherApi(this.dio);

  // 날씨 정보 조회
  Future<WeatherModel> getWeather() async {
    final response = await dio.get('/weather');
    
    return WeatherModel.fromJson(response.data['data']);
  }
}