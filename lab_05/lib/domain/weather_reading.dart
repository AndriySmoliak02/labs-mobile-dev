class WeatherReading {
  const WeatherReading({
    required this.temperature,
    required this.humidity,
    required this.weatherCode,
    required this.observedAt,
  });

  final double temperature;
  final int humidity;
  final int weatherCode;
  final String observedAt;

  Map<String, Object?> toJson() => <String, Object?>{
    'temperature': temperature,
    'humidity': humidity,
    'weatherCode': weatherCode,
    'observedAt': observedAt,
  };

  factory WeatherReading.fromJson(Map<String, Object?> json) {
    final temperature = json['temperature'];
    final humidity = json['humidity'];
    final weatherCode = json['weatherCode'];
    final observedAt = json['observedAt'];
    if (temperature is! num ||
        humidity is! int ||
        weatherCode is! int ||
        observedAt is! String) {
      throw const FormatException('Invalid weather data.');
    }
    return WeatherReading(
      temperature: temperature.toDouble(),
      humidity: humidity,
      weatherCode: weatherCode,
      observedAt: observedAt,
    );
  }
}
