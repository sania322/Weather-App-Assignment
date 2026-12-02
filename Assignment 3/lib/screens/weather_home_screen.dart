import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/weather_detail_card.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  final _cityController = TextEditingController();
  final _weatherService = WeatherService();

  Weather? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _searchWeather() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      setState(() => _error = 'Please enter a city name.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final weather = await _weatherService.getWeatherByCity(city);
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } on WeatherException catch (exception) {
      if (!mounted) return;
      setState(() {
        _error = exception.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshWeather() async {
    if (_weather == null) return;
    _cityController.text = _weather!.cityName;
    await _searchWeather();
  }

  IconData _weatherIcon(String code) {
    if (code.startsWith('01')) return Icons.wb_sunny_rounded;
    if (code.startsWith('02')) return Icons.cloud_queue_rounded;
    if (code.startsWith('03') || code.startsWith('04')) {
      return Icons.cloud_rounded;
    }
    if (code.startsWith('09') || code.startsWith('10')) {
      return Icons.water_drop_rounded;
    }
    if (code.startsWith('11')) return Icons.bolt_rounded;
    if (code.startsWith('13')) return Icons.ac_unit_rounded;
    if (code.startsWith('50')) return Icons.blur_on_rounded;
    return Icons.cloud_rounded;
  }

  List<Color> _backgroundFor(String code) {
    if (code.startsWith('01')) {
      return const [Color(0xFF312E81), Color(0xFF2563EB), Color(0xFF38BDF8)];
    }
    if (code.startsWith('09') ||
        code.startsWith('10') ||
        code.startsWith('11')) {
      return const [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF475569)];
    }
    if (code.startsWith('13')) {
      return const [Color(0xFF1E3A8A), Color(0xFF64748B), Color(0xFFCBD5E1)];
    }
    return const [Color(0xFF312E81), Color(0xFF2563EB), Color(0xFF0EA5E9)];
  }

  String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = _weather == null
        ? const [Color(0xFF0F172A), Color(0xFF1D4ED8), Color(0xFF38BDF8)]
        : _backgroundFor(_weather!.iconCode);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 700;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 48 : 20,
                  vertical: wide ? 28 : 18,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildSearchBar(),
                        const SizedBox(height: 24),
                        if (_isLoading)
                          _buildLoading()
                        else if (_error != null)
                          _buildError()
                        else if (_weather == null)
                          _buildEmptyState()
                        else
                          _buildWeather(wide),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: const Icon(Icons.cloud_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weather',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text(
              "Today's forecast",
              style: TextStyle(
                color: Color(0xCCFFFFFF),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (_weather != null)
          IconButton(
            tooltip: 'Refresh weather',
            onPressed: _isLoading ? null : _refreshWeather,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
            ),
            icon: const Icon(Icons.refresh_rounded),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: TextField(
        controller: _cityController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchWeather(),
        onChanged: (_) => setState(() {}),
        style: const TextStyle(
          color: Color(0xFF172554),
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Search for a city',
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: const Icon(
            Icons.location_on_outlined,
            color: Color(0xFF2563EB),
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_cityController.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear',
                  onPressed: () {
                    _cityController.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              IconButton(
                tooltip: 'Search',
                onPressed: _isLoading ? null : _searchWeather,
                icon: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const SizedBox(
      height: 390,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 14),
            Text('Getting the latest weather...'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      constraints: const BoxConstraints(minHeight: 390),
      padding: const EdgeInsets.all(28),
      decoration: _glassDecoration(),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_rounded, size: 108, color: Color(0xFFE0F2FE)),
          SizedBox(height: 18),
          Text(
            'Search a city',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8),
          Text(
            'Get temperature, conditions and live weather details',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xCCFFFFFF), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      constraints: const BoxConstraints(minHeight: 390),
      padding: const EdgeInsets.all(28),
      decoration: _glassDecoration(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFFB7185).withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_outlined,
              size: 38,
              color: Color(0xFFFFE4E6),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _searchWeather,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1E3A8A),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
    );
  }

  Widget _buildWeather(bool wide) {
    final weather = _weather!;
    final details = [
      WeatherDetailCard(
        icon: Icons.water_drop_outlined,
        label: 'Humidity',
        value: '${weather.humidity}%',
        accent: const Color(0xFF7DD3FC),
      ),
      WeatherDetailCard(
        icon: Icons.air_rounded,
        label: 'Wind speed',
        value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
        accent: const Color(0xFFA5B4FC),
      ),
      WeatherDetailCard(
        icon: Icons.speed_rounded,
        label: 'Pressure',
        value: '${weather.pressure} hPa',
        accent: const Color(0xFFC4B5FD),
      ),
      WeatherDetailCard(
        icon: Icons.visibility_outlined,
        label: 'Visibility',
        value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
        accent: const Color(0xFF67E8F9),
      ),
      WeatherDetailCard(
        icon: Icons.thermostat_rounded,
        label: 'Feels like',
        value: '${weather.feelsLike.round()}°C',
      ),
      WeatherDetailCard(
        icon: Icons.keyboard_arrow_down_rounded,
        label: 'Minimum',
        value: '${weather.minimumTemperature.round()}°C',
        accent: const Color(0xFF93C5FD),
      ),
      WeatherDetailCard(
        icon: Icons.keyboard_arrow_up_rounded,
        label: 'Maximum',
        value: '${weather.maximumTemperature.round()}°C',
        accent: const Color(0xFFFCA5A5),
      ),
      WeatherDetailCard(
        icon: Icons.cloud_outlined,
        label: 'Cloudiness',
        value: '${weather.cloudiness}%',
      ),
      WeatherDetailCard(
        icon: Icons.wb_twilight_rounded,
        label: 'Sunrise',
        value: _time(weather.sunrise),
      ),
      WeatherDetailCard(
        icon: Icons.nights_stay_outlined,
        label: 'Sunset',
        value: _time(weather.sunset),
      ),
    ];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(wide ? 30 : 22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.19),
                Colors.white.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
          ),
          child: wide
              ? Row(
                  children: [
                    Expanded(child: _buildMainWeather(weather)),
                    const SizedBox(width: 24),
                    Expanded(child: _buildWeatherSummary(weather)),
                  ],
                )
              : Column(
                  children: [
                    _buildMainWeather(weather),
                    const SizedBox(height: 18),
                    _buildWeatherSummary(weather),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: details.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 5 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: wide ? 1.65 : 1.5,
          ),
          itemBuilder: (_, index) => details[index],
        ),
      ],
    );
  }

  Widget _buildMainWeather(Weather weather) {
    return Column(
      children: [
        Text(
          '${weather.cityName}${weather.countryCode.isEmpty ? '' : ', ${weather.countryCode}'}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Icon(
          _weatherIcon(weather.iconCode),
          size: 96,
          color: const Color(0xFFFFF08A),
        ),
        Text(
          '${weather.temperature.round()}°',
          style: const TextStyle(
            fontSize: 68,
            height: 1,
            fontWeight: FontWeight.w800,
            letterSpacing: -3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          weather.description.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherSummary(Weather weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Current conditions',
          style: TextStyle(
            color: Color(0xCCFFFFFF),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          weather.condition,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Feels like ${weather.feelsLike.round()}°C',
          style: const TextStyle(fontSize: 17, color: Color(0xE6FFFFFF)),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Icon(Icons.public_rounded, size: 18),
            SizedBox(width: 8),
            Text('Real-time OpenWeather data'),
          ],
        ),
      ],
    );
  }
}
