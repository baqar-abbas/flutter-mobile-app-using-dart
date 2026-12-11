# Weather App

A Flutter weather forecast application powered by the OpenWeatherMap Current Weather API (`/data/2.5/weather`).

For the repository overview, see [`../README.md`](../README.md).

## Screenshots

| Initial Load (`Karachi, PK`) | City Search (`London, GB`) |
| :---: | :---: |
| <img src="docs/screenshots/screenshot1.jpeg" width="260" alt="Weather Forecast home screen showing Karachi, PK" /> | <img src="docs/screenshots/screenshot2.jpeg" width="260" alt="Weather Forecast search result showing London, GB" /> |

## Features & Architecture

- [`lib/main.dart`](lib/main.dart) — Loads `.env` via `flutter_dotenv`, manages loading/error/data UI states, and renders the search bar and weather card.
- [`lib/models/weather_model.dart`](lib/models/weather_model.dart) — `Weather` model parsing OpenWeatherMap JSON responses and mapping condition IDs (`2xx`–`8xx`) to Material icons.
- [`lib/services/weather_service.dart`](lib/services/weather_service.dart) — `WeatherService` handling HTTPS requests, 15s timeouts, API key resolution (`--dart-define` or `.env`), and HTTP error mapping (`401`, `404`, non-200).
- [`test/widget_test.dart`](test/widget_test.dart) — Unit and widget tests covering JSON parsing, `WeatherService` error/success cases using `MockClient`, and search UI behavior.

## Environment Setup

1. Create a `.env` file in `weather_app/` from the template:
   ```powershell
   Copy-Item .env.example .env
   ```
2. Add your OpenWeatherMap API key in `.env`:
   ```env
   OWM_API_KEY=your_openweathermap_api_key_here
   ```
   - `.env` is listed in `.gitignore` and is not committed to version control.
   - `.env` is declared under `flutter: assets:` in [`pubspec.yaml`](pubspec.yaml), so it must exist locally before building or running.
   - You can also override the key at build/run time with `--dart-define=OWM_API_KEY=your_key`.

## Commands

Run all commands from the `weather_app/` directory:

```powershell
# Install packages
flutter pub get

# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test

# List connected devices/emulators
flutter devices

# Run debug build on connected device (or pass -d <device_id>)
flutter run
flutter run -d <device_id>

# Run standalone release build on connected device
flutter run --release -d <device_id>

# Build release Android APK
flutter build apk --release
```
