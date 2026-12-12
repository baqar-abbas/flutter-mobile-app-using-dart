# Flutter Mobile App Using Dart — Weather App

A cross-platform Flutter mobile application built with Dart and Material 3 that fetches and displays real-time weather forecasts using the OpenWeatherMap API.

The Flutter project lives inside [`weather_app/`](weather_app/). For app-specific developer documentation, see [`weather_app/README.md`](weather_app/README.md).

## Demo

| Initial Load (`Karachi, PK`) | Clear Sky Search (`Dubai, AE`) | Metrics Grid (`London, GB`) |
| :---: | :---: | :---: |
| <img src="weather_app/docs/screenshots/new_ss1.jpeg" width="230" alt="Glassmorphic Weather Forecast home screen showing Karachi, PK" /> | <img src="weather_app/docs/screenshots/new_ss2.jpeg" width="230" alt="Weather Forecast search result showing Dubai, AE with clear sky gradient" /> | <img src="weather_app/docs/screenshots/new_ss3.jpeg" width="230" alt="Weather Forecast metrics grid showing London, GB" /> |

## Features

- **Glassmorphic Weather-Reactive UI:** Frosted-glass cards (`GlassContainer` with `BackdropFilter`), ambient glow orbs, and animated background gradients matched to live weather conditions.
- **Live Weather Data:** Fetches current conditions from OpenWeatherMap (`/data/2.5/weather`) in metric units (`°C`, `m/s`).
- **Default, Searchable & Quick-Select Cities:** Automatically loads weather for Karachi on launch, lets users search any city worldwide, and includes quick-select city chips plus pull-to-refresh.
- **Detailed Weather Metrics:** Displays current temperature, high/low (`H` / `L`), condition icon and description, and a 6-tile metrics grid (Feels Like, Humidity, Wind, Pressure, Visibility, Cloudiness).
- **Error & Timeout Handling:** Gracefully handles empty queries, invalid cities (`404`), invalid/missing API keys (`401`), and 15-second request timeouts with a retry action.
- **Environment-Based Secrets:** Loads `OWM_API_KEY` from `.env` (excluded from Git via `.gitignore`).

## Tech Stack

- **Framework:** Flutter (Material 3 via `material_ui`)
- **Language:** Dart (`^3.14.2`)
- **Networking:** `http` (`^1.6.0`)
- **Environment Config:** `flutter_dotenv` (`^6.0.2`)
- **API:** [OpenWeatherMap Current Weather API](https://openweathermap.org/current)

## Repository Structure

```text
flutter-mobile-app-using-dart/
├── .gitignore
├── LICENSE
├── README.md
└── weather_app/
    ├── .env.example
    ├── .gitignore
    ├── pubspec.yaml
    ├── README.md
    ├── docs/
    │   └── screenshots/
    │       ├── new_ss1.jpeg
    │       ├── new_ss2.jpeg
    │       └── new_ss3.jpeg
    ├── lib/
    │   ├── main.dart
    │   ├── models/weather_model.dart
    │   ├── services/weather_service.dart
    │   └── widgets/glass_container.dart
    └── test/
        └── widget_test.dart
```

## Getting Started

### 1. Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and on your `PATH`
- An [OpenWeatherMap](https://openweathermap.org/api) API key
- A connected Android/iOS device or emulator

### 2. Configure Environment Variables

Copy the example env file inside `weather_app/` and add your OpenWeatherMap API key:

```powershell
cd weather_app
Copy-Item .env.example .env
```

Edit `weather_app/.env`:

```env
OWM_API_KEY=your_openweathermap_api_key_here
```

> **Note:** `.env` is ignored by Git so your API key is never pushed to GitHub.

### 3. Install Dependencies, Test, and Run

Run these commands from inside `weather_app/`:

```powershell
cd weather_app
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

To target a specific connected device (for example, an Android phone):

```powershell
flutter run -d <device_id>
```

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file.
