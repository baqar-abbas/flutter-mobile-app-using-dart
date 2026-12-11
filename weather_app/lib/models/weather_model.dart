import 'package:material_ui/material_ui.dart';

class Weather {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int conditionId;
  final String description;

  const Weather({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.conditionId,
    required this.description,
  });

  // Parses OpenWeatherMap's /data/2.5/weather JSON response
  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weatherInfo = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    return Weather(
      cityName: json['name'] as String? ?? 'Unknown',
      country: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: (wind['speed'] as num? ?? 0).toDouble(),
      conditionId: (weatherInfo['id'] as num? ?? 800).toInt(),
      description: weatherInfo['description'] as String? ?? 'Clear',
    );
  }

  // Capitalizes the first letter of description (e.g. "clear sky" -> "Clear sky")
  String get conditionText {
    if (description.isEmpty) return 'Unknown';
    return description[0].toUpperCase() + description.substring(1);
  }

  // Maps OpenWeatherMap condition IDs to Material icons
  // 2xx: Thunderstorm, 3xx: Drizzle, 5xx: Rain, 6xx: Snow, 7xx: Mist/Haze, 800: Clear, 80x: Clouds
  IconData get conditionIcon {
    if (conditionId >= 200 && conditionId < 300) return Icons.thunderstorm;
    if (conditionId >= 300 && conditionId < 400) return Icons.grain;
    if (conditionId >= 500 && conditionId < 600) return Icons.umbrella;
    if (conditionId >= 600 && conditionId < 700) return Icons.ac_unit;
    if (conditionId >= 700 && conditionId < 800) return Icons.foggy;
    if (conditionId == 800) return Icons.wb_sunny;
    if (conditionId > 800 && conditionId <= 804) return Icons.cloud_queue;
    return Icons.cloud;
  }
}
