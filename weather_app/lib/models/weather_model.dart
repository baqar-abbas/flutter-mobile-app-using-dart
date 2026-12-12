import 'package:material_ui/material_ui.dart';

class Weather {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final int visibilityMeters;
  final int cloudiness;
  final int conditionId;
  final String description;

  const Weather({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibilityMeters,
    required this.cloudiness,
    required this.conditionId,
    required this.description,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    if (main is! Map<String, dynamic>) {
      throw const FormatException('Missing weather "main" data.');
    }
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weatherInfo = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    final double currentTemp = (main['temp'] as num).toDouble();

    return Weather(
      cityName: json['name'] as String? ?? 'Unknown',
      country: sys['country'] as String? ?? '',
      temperature: currentTemp,
      feelsLike: (main['feels_like'] as num? ?? currentTemp).toDouble(),
      tempMin: (main['temp_min'] as num? ?? currentTemp).toDouble(),
      tempMax: (main['temp_max'] as num? ?? currentTemp).toDouble(),
      humidity: (main['humidity'] as num? ?? 0).toInt(),
      windSpeed: (wind['speed'] as num? ?? 0).toDouble(),
      pressure: (main['pressure'] as num? ?? 1013).toInt(),
      visibilityMeters: (json['visibility'] as num? ?? 10000).toInt(),
      cloudiness: (clouds['all'] as num? ?? 0).toInt(),
      conditionId: (weatherInfo['id'] as num? ?? 800).toInt(),
      description: weatherInfo['description'] as String? ?? 'Clear',
    );
  }

  String get conditionText {
    if (description.isEmpty) return 'Unknown';
    return description[0].toUpperCase() + description.substring(1);
  }

  String get visibilityKm =>
      '${(visibilityMeters / 1000).toStringAsFixed(1)} km';

  IconData get conditionIcon {
    if (conditionId >= 200 && conditionId < 300) {
      return Icons.thunderstorm_rounded;
    }
    if (conditionId >= 300 && conditionId < 400) return Icons.grain_rounded;
    if (conditionId >= 500 && conditionId < 600) return Icons.umbrella_rounded;
    if (conditionId >= 600 && conditionId < 700) return Icons.ac_unit_rounded;
    if (conditionId >= 700 && conditionId < 800) return Icons.foggy;
    if (conditionId == 800) return Icons.wb_sunny_rounded;
    if (conditionId > 800 && conditionId <= 804) return Icons.cloud_rounded;
    return Icons.cloud_queue_rounded;
  }

  // Dynamic background gradients matched to current weather condition
  List<Color> get gradientColors {
    if (conditionId >= 200 && conditionId < 300) {
      return const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF312E81)];
    }
    if (conditionId >= 300 && conditionId < 600) {
      return const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];
    }
    if (conditionId >= 600 && conditionId < 700) {
      return const [Color(0xFF1E3A5F), Color(0xFF3B6978), Color(0xFF4E89AE)];
    }
    if (conditionId >= 700 && conditionId < 800) {
      // Mist / Smoke / Haze
      return const [Color(0xFF1F2937), Color(0xFF374151), Color(0xFF4B5563)];
    }
    if (conditionId == 800) {
      // Clear Sky
      return const [Color(0xFF0B3B66), Color(0xFF1565C0), Color(0xFF1E88E5)];
    }
    // Clouds
    return const [Color(0xFF162447), Color(0xFF1F4068), Color(0xFF2B5876)];
  }
}
