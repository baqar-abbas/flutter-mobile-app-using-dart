import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:weather_app/main.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  group('Weather.fromJson', () {
    test('parses OpenWeatherMap payload and maps condition icon', () {
      final weather = Weather.fromJson({
        'name': 'Karachi',
        'sys': {'country': 'PK'},
        'main': {'temp': 31.4, 'feels_like': 34.0, 'humidity': 55},
        'wind': {'speed': 4.2},
        'weather': [
          {'id': 800, 'description': 'clear sky'},
        ],
      });

      expect(weather.cityName, 'Karachi');
      expect(weather.country, 'PK');
      expect(weather.temperature, 31.4);
      expect(weather.feelsLike, 34.0);
      expect(weather.humidity, 55);
      expect(weather.windSpeed, 4.2);
      expect(weather.conditionText, 'Clear sky');
      expect(weather.conditionIcon, Icons.wb_sunny);
    });
  });

  group('WeatherService', () {
    test('fetches weather successfully with mock client', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.host, 'api.openweathermap.org');
        expect(request.url.path, '/data/2.5/weather');
        expect(request.url.queryParameters['q'], 'Lahore');
        expect(request.url.queryParameters['appid'], 'test_key');

        return http.Response(
          jsonEncode({
            'name': 'Lahore',
            'sys': {'country': 'PK'},
            'main': {'temp': 26.5, 'feels_like': 27.0, 'humidity': 40},
            'wind': {'speed': 3.1},
            'weather': [
              {'id': 802, 'description': 'scattered clouds'},
            ],
          }),
          200,
        );
      });

      final service = WeatherService(client: mockClient, apiKey: 'test_key');
      final weather = await service.fetchWeather('Lahore');

      expect(weather.cityName, 'Lahore');
      expect(weather.temperature, 26.5);
      expect(weather.conditionText, 'Scattered clouds');
    });

    test('throws clear error when API key is missing', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('', 200)),
        apiKey: '',
      );

      expect(
        () => service.fetchWeather('Karachi'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Missing OpenWeatherMap API key'),
          ),
        ),
      );
    });

    test('throws city not found error on 404', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{"cod":"404"}', 404)),
        apiKey: 'test_key',
      );

      expect(
        () => service.fetchWeather('InvalidCity'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('City "InvalidCity" not found.'),
          ),
        ),
      );
    });
  });

  testWidgets('WeatherApp loads initial city and searches for a new city', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      final city = request.url.queryParameters['q'];
      final temp = city == 'Islamabad' ? 22.0 : 30.0;
      return http.Response(
        jsonEncode({
          'name': city,
          'sys': {'country': 'PK'},
          'main': {'temp': temp, 'feels_like': temp + 1, 'humidity': 50},
          'wind': {'speed': 2.5},
          'weather': [
            {'id': 800, 'description': 'clear sky'},
          ],
        }),
        200,
      );
    });

    final service = WeatherService(client: mockClient, apiKey: 'test_key');
    await tester.pumpWidget(WeatherApp(weatherService: service));
    await tester.pumpAndSettle();

    expect(find.text('Karachi, PK'), findsOneWidget);
    expect(find.text('30.0°C'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Islamabad');
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(find.text('Islamabad, PK'), findsOneWidget);
    expect(find.text('22.0°C'), findsOneWidget);
  });
}
