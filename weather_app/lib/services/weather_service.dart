import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const String _envDefineKey = String.fromEnvironment('OWM_API_KEY');
  static const Duration _requestTimeout = Duration(seconds: 15);

  final http.Client _client;
  final String? _apiKeyOverride;

  WeatherService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKeyOverride = apiKey;

  String _resolveApiKey() {
    final override = _apiKeyOverride?.trim();
    if (override != null && override.isNotEmpty) {
      return override;
    }
    if (_envDefineKey.trim().isNotEmpty) {
      return _envDefineKey.trim();
    }
    if (dotenv.isInitialized) {
      return dotenv.maybeGet('OWM_API_KEY')?.trim() ?? '';
    }
    return '';
  }

  Future<Weather> fetchWeather(String cityName) async {
    final trimmedCity = cityName.trim();
    if (trimmedCity.isEmpty) {
      throw Exception('Please enter a city name.');
    }

    final apiKey = _resolveApiKey();
    if (apiKey.isEmpty ||
        apiKey == 'YOUR_OPENWEATHERMAP_API_KEY' ||
        apiKey == 'your_openweathermap_api_key_here') {
      throw Exception(
        'Missing OpenWeatherMap API key. Set OWM_API_KEY in your .env file.',
      );
    }

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': trimmedCity,
      'units': 'metric',
      'appid': apiKey,
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_requestTimeout);
    } on TimeoutException {
      throw Exception(
        'Request timed out. Please check your internet connection.',
      );
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Invalid or inactive API key (401). New OpenWeatherMap keys can take a few minutes to activate.',
      );
    }
    if (response.statusCode == 404) {
      throw Exception('City "$trimmedCity" not found.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load weather data (HTTP ${response.statusCode}).',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Weather.fromJson(data);
  }
}
