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
    test('parses OpenWeatherMap payload including extended metrics', () {
      final weather = Weather.fromJson({
        'name': 'Karachi',
        'sys': {'country': 'PK'},
        'main': {
          'temp': 31.4,
          'feels_like': 34.0,
          'temp_min': 28.2,
          'temp_max': 33.8,
          'humidity': 55,
          'pressure': 1011,
        },
        'wind': {'speed': 4.2},
        'visibility': 8500,
        'clouds': {'all': 20},
        'weather': [
          {'id': 800, 'description': 'clear sky'},
        ],
      });

      expect(weather.cityName, 'Karachi');
      expect(weather.country, 'PK');
      expect(weather.temperature, 31.4);
      expect(weather.feelsLike, 34.0);
      expect(weather.tempMin, 28.2);
      expect(weather.tempMax, 33.8);
      expect(weather.humidity, 55);
      expect(weather.pressure, 1011);
      expect(weather.windSpeed, 4.2);
      expect(weather.visibilityMeters, 8500);
      expect(weather.visibilityKm, '8.5 km');
      expect(weather.cloudiness, 20);
      expect(weather.conditionText, 'Clear sky');
      expect(weather.conditionIcon, Icons.wb_sunny_rounded);
      expect(weather.gradientColors, const [
        Color(0xFF0B3B66),
        Color(0xFF1565C0),
        Color(0xFF1E88E5),
      ]);
    });

    test('uses safe defaults when optional fields are missing', () {
      final weather = Weather.fromJson({
        'name': 'Multan',
        'main': {'temp': 29.0, 'feels_like': 30.0, 'humidity': 40},
        'weather': [
          {'id': 200, 'description': 'thunderstorm'},
        ],
      });

      expect(weather.tempMin, 29.0);
      expect(weather.tempMax, 29.0);
      expect(weather.pressure, 1013);
      expect(weather.visibilityMeters, 10000);
      expect(weather.visibilityKm, '10.0 km');
      expect(weather.cloudiness, 0);
      expect(weather.conditionIcon, Icons.thunderstorm_rounded);
      expect(weather.gradientColors, const [
        Color(0xFF0F172A),
        Color(0xFF1E293B),
        Color(0xFF312E81),
      ]);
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
            'main': {
              'temp': 26.5,
              'feels_like': 27.0,
              'temp_min': 24.0,
              'temp_max': 28.0,
              'humidity': 40,
              'pressure': 1012,
            },
            'wind': {'speed': 3.1},
            'visibility': 6000,
            'clouds': {'all': 35},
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
      expect(weather.pressure, 1012);
      expect(weather.visibilityMeters, 6000);
      expect(weather.cloudiness, 35);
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

  testWidgets(
    'WeatherApp renders glassmorphic UI, metrics grid, and searches cities on narrow screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockClient = MockClient((request) async {
        final city = request.url.queryParameters['q'];
        final isIslamabad = city == 'Islamabad';
        final temp = isIslamabad ? 22.0 : 30.0;
        return http.Response(
          jsonEncode({
            'name': city,
            'sys': {'country': 'PK'},
            'main': {
              'temp': temp,
              'feels_like': temp + 1,
              'temp_min': temp - 2,
              'temp_max': temp + 3,
              'humidity': 50,
              'pressure': 1015,
            },
            'wind': {'speed': 2.5},
            'visibility': 9000,
            'clouds': {'all': 15},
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
      expect(find.text('30.0°'), findsOneWidget);
      expect(find.text('Feels Like'), findsOneWidget);
      expect(find.text('Humidity'), findsOneWidget);
      expect(find.text('Wind'), findsOneWidget);
      expect(find.text('Pressure'), findsOneWidget);
      expect(find.text('Visibility'), findsOneWidget);
      expect(find.text('Cloudiness'), findsOneWidget);
      expect(find.text('1015 hPa'), findsOneWidget);
      expect(find.text('9.0 km'), findsOneWidget);
      expect(find.text('15%'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Islamabad');
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();

      expect(find.text('Islamabad, PK'), findsOneWidget);
      expect(find.text('22.0°'), findsOneWidget);
    },
  );
}
