# Weather App

A Flutter weather forecast application powered by the OpenWeatherMap Current Weather API (`/data/2.5/weather`).

For the repository overview, see [`../README.md`](../README.md).

## Screenshots

| Initial Load (`Karachi, PK`) | Clear Sky Search (`Dubai, AE`) | Metrics Grid (`London, GB`) |
| :---: | :---: | :---: |
| <img src="docs/screenshots/new_ss1.jpeg" width="230" alt="Glassmorphic Weather Forecast home screen showing Karachi, PK" /> | <img src="docs/screenshots/new_ss2.jpeg" width="230" alt="Weather Forecast search result showing Dubai, AE with clear sky gradient" /> | <img src="docs/screenshots/new_ss3.jpeg" width="230" alt="Weather Forecast metrics grid showing London, GB" /> |

## Features & Architecture

- [`lib/main.dart`](lib/main.dart) — Loads `.env` via `flutter_dotenv`, renders the weather-reactive gradient background, ambient glow orbs, search bar, popular city chips, pull-to-refresh, hero card (`H` / `L` temperatures), 6-tile metrics grid, and glass error banner.
- [`lib/widgets/glass_container.dart`](lib/widgets/glass_container.dart) — Reusable frosted-glass container (`BackdropFilter` blur, gradient tint, and translucent border).
- [`lib/models/weather_model.dart`](lib/models/weather_model.dart) — `Weather` model parsing OpenWeatherMap JSON responses (`temp`, `feels_like`, `temp_min`, `temp_max`, `humidity`, `pressure`, `visibility`, `clouds.all`) and mapping condition IDs (`2xx`–`8xx`) to Material icons and background gradients.
- [`lib/services/weather_service.dart`](lib/services/weather_service.dart) — `WeatherService` handling HTTPS requests, 15s timeouts, API key resolution (`--dart-define` or `.env`), and HTTP error mapping (`401`, `404`, non-200).
- [`test/widget_test.dart`](test/widget_test.dart) — Unit and widget tests covering JSON parsing, fallback defaults, `WeatherService` error/success cases using `MockClient`, and search/metrics UI rendering.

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
