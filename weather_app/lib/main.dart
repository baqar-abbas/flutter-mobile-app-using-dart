import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'models/weather_model.dart';
import 'services/weather_service.dart';
import 'widgets/glass_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Allow startup if .env is absent; WeatherService reports a clear message.
  }
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  final WeatherService? weatherService;

  const WeatherApp({super.key, this.weatherService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: WeatherHomePage(weatherService: weatherService),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  final WeatherService? weatherService;

  const WeatherHomePage({super.key, this.weatherService});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  late final WeatherService _weatherService =
      widget.weatherService ?? WeatherService();
  final TextEditingController _cityController = TextEditingController();

  static const List<String> _popularCities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'London',
    'Dubai',
    'Tokyo',
  ];

  Weather? _weather;
  String _currentCity = 'Karachi';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadWeather(_currentCity);
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadWeather(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.fetchWeather(trimmed);
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _currentCity = weather.cityName;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors =
        _weather?.gradientColors ??
        const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: AnimatedContainer(
          constraints: const BoxConstraints.expand(),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: Stack(
            children: [
              // Soft ambient glow orbs behind the glass cards
              const Positioned(
                top: -60,
                right: -40,
                child: _AmbientGlowOrb(
                  size: 240,
                  color: Color.fromRGBO(56, 189, 248, 0.25),
                ),
              ),
              const Positioned(
                bottom: 80,
                left: -70,
                child: _AmbientGlowOrb(
                  size: 260,
                  color: Color.fromRGBO(168, 85, 247, 0.20),
                ),
              ),

              SafeArea(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: const Color(0xFF1E293B),
                  onRefresh: () => _loadWeather(_currentCity),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 18),
                        _buildSearchBar(),
                        const SizedBox(height: 14),
                        _buildCityChips(),
                        const SizedBox(height: 24),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: _buildBody(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weather Forecast',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Live conditions & metrics',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Color.fromRGBO(255, 255, 255, 0.70),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: 'Refresh weather',
          child: GlassContainer(
            borderRadius: 14,
            padding: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _isLoading ? null : () => _loadWeather(_currentCity),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: Color.fromRGBO(255, 255, 255, 0.75),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _cityController,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              onSubmitted: _loadWeather,
              decoration: InputDecoration(
                hintText: 'Search city (e.g. Multan, Tokyo)',
                hintStyle: const TextStyle(
                  color: Color.fromRGBO(255, 255, 255, 0.55),
                ),
                border: InputBorder.none,
                isDense: true,
                suffixIcon: _cityController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color.fromRGBO(255, 255, 255, 0.7),
                        ),
                        onPressed: () {
                          _cityController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          FilledButton(
            onPressed: _isLoading
                ? null
                : () => _loadWeather(_cityController.text),
            style: FilledButton.styleFrom(
              backgroundColor: const Color.fromRGBO(255, 255, 255, 0.24),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }

  Widget _buildCityChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _popularCities.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final city = _popularCities[index];
          final isSelected =
              _weather?.cityName.toLowerCase() == city.toLowerCase();

          return GestureDetector(
            onTap: _isLoading
                ? null
                : () {
                    _cityController.text = city;
                    _loadWeather(city);
                  },
            child: GlassContainer(
              borderRadius: 20,
              opacity: isSelected ? 0.28 : 0.10,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Text(
                city,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _weather == null) {
      return const Padding(
        key: ValueKey('loading'),
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_errorMessage != null) {
      return _GlassErrorBanner(
        key: const ValueKey('error'),
        message: _errorMessage!,
        onRetry: () => _loadWeather(_currentCity),
      );
    }

    if (_weather != null) {
      return Column(
        key: ValueKey(_weather!.cityName),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WeatherHeroCard(weather: _weather!, isRefreshing: _isLoading),
          const SizedBox(height: 18),
          _WeatherMetricsGrid(weather: _weather!),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _AmbientGlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

class _WeatherHeroCard extends StatelessWidget {
  final Weather weather;
  final bool isRefreshing;

  const _WeatherHeroCard({required this.weather, required this.isRefreshing});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          if (isRefreshing)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: Color.fromRGBO(255, 255, 255, 0.15),
                color: Colors.white,
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    weather.country.isEmpty
                        ? weather.cityName
                        : '${weather.cityName}, ${weather.country}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color.fromRGBO(255, 255, 255, 0.12),
            ),
            child: Icon(weather.conditionIcon, size: 72, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            '${weather.temperature.toStringAsFixed(1)}°',
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w200,
              color: Colors.white,
              height: 1.0,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weather.conditionText,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color.fromRGBO(255, 255, 255, 0.88),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'H: ${weather.tempMax.toStringAsFixed(0)}°   •   L: ${weather.tempMin.toStringAsFixed(0)}°',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color.fromRGBO(255, 255, 255, 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherMetricsGrid extends StatelessWidget {
  final Weather weather;

  const _WeatherMetricsGrid({required this.weather});

  @override
  Widget build(BuildContext context) {
    final metrics = [
      (
        icon: Icons.thermostat_rounded,
        label: 'Feels Like',
        value: '${weather.feelsLike.toStringAsFixed(1)}°C',
      ),
      (
        icon: Icons.water_drop_rounded,
        label: 'Humidity',
        value: '${weather.humidity}%',
      ),
      (
        icon: Icons.air_rounded,
        label: 'Wind',
        value: '${weather.windSpeed} m/s',
      ),
      (
        icon: Icons.speed_rounded,
        label: 'Pressure',
        value: '${weather.pressure} hPa',
      ),
      (
        icon: Icons.visibility_rounded,
        label: 'Visibility',
        value: weather.visibilityKm,
      ),
      (
        icon: Icons.cloud_outlined,
        label: 'Cloudiness',
        value: '${weather.cloudiness}%',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 108,
      ),
      itemBuilder: (context, index) {
        final item = metrics[index];
        return GlassContainer(
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: 22,
                color: const Color.fromRGBO(255, 255, 255, 0.85),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color.fromRGBO(255, 255, 255, 0.68),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GlassErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _GlassErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      tintColor: Colors.redAccent,
      opacity: 0.22,
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
