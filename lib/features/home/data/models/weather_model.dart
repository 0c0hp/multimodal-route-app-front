class WeatherModel {
  final int temp;              // ✅ temperature 대신 temp
  final String condition;
  final int humidity;
  final String icon;
  final String description;    // ✅ 추가
  final int precipitation;     // ✅ 추가

  WeatherModel({
    required this.temp,
    required this.condition,
    required this.humidity,
    required this.icon,
    required this.description,
    required this.precipitation,
  });

  Map<String, dynamic> toJson() {
    return {
      'temp': temp,
      'condition': condition,
      'humidity': humidity,
      'icon': icon,
      'description': description,
      'precipitation': precipitation,
    };
  }

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temp: json['temp'],
      condition: json['condition'],
      humidity: json['humidity'],
      icon: json['icon'],
      description: json['description'],
      precipitation: json['precipitation'],
    );
  }
}