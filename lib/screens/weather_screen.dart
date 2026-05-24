import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../widgets/weather_detail_card.dart';
import '../widgets/forecast_card.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with TickerProviderStateMixin {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  WeatherModel? _weather;
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _slideController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fetchByGPS();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _animateIn() {
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _fetchByGPS() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final Position? pos = await _locationService.getCurrentLocation();
      if (pos != null) {
        final weather = await _weatherService.getWeatherByCoords(
            pos.latitude, pos.longitude);
        setState(() {
          _weather = weather;
          _isLoading = false;
        });
        _animateIn();
      } else {
        setState(() {
          _isLoading = false;
          _error = null; // show search prompt
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _fetchByCity(String city) async {
    if (city.trim().isEmpty) return;
    _searchFocus.unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
      _isSearching = false;
    });
    try {
      final weather = await _weatherService.getWeatherByCity(city.trim());
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
      _animateIn();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  LinearGradient _backgroundGradient() {
    if (_weather == null) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
      );
    }
    switch (_weather!.mainCondition.toLowerCase()) {
      case 'clear':
        final hour = DateTime.now().hour;
        return hour >= 6 && hour < 20
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1a6fc4), Color(0xFF3aa6e8), Color(0xFF87ceeb)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0a0a2e), Color(0xFF1a1a4e), Color(0xFF2d2d7e)],
              );
      case 'clouds':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4a5568), Color(0xFF718096), Color(0xFF9aa5b4)],
        );
      case 'rain':
      case 'drizzle':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a202c), Color(0xFF2d3748), Color(0xFF4a5568)],
        );
      case 'thunderstorm':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a1a1a), Color(0xFF2d1b4e), Color(0xFF4a2c7e)],
        );
      case 'snow':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFb8c9d9), Color(0xFFd1e8f2), Color(0xFFe8f4fb)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a6fc4), Color(0xFF3aa6e8), Color(0xFF5bc0de)],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(gradient: _backgroundGradient()),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: _isLoading
                    ? _buildLoading()
                    : _error != null
                        ? _buildError()
                        : _weather == null
                            ? _buildSearchPrompt()
                            : _buildWeatherContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          // App title / location display
          Expanded(
            child: _weather != null && !_isSearching
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Colors.white70, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${_weather!.cityName}, ${_weather!.country}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        DateFormat('EEEE, d MMMM').format(DateTime.now()),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  )
                : const Text(
                    'SkyWatch',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
          ),
          // Search button / GPS button
          if (!_isSearching) ...[
            IconButton(
              onPressed: () => setState(() => _isSearching = true),
              icon: const Icon(Icons.search, color: Colors.white),
              tooltip: 'Search city',
            ),
            IconButton(
              onPressed: _fetchByGPS,
              icon: const Icon(Icons.my_location, color: Colors.white),
              tooltip: 'Use GPS',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  textInputAction: TextInputAction.search,
                  onSubmitted: _fetchByCity,
                  decoration: InputDecoration(
                    hintText: 'Enter city name...',
                    hintStyle:
                        TextStyle(color: Colors.white.withValues(alpha: .5)),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    border: InputBorder.none,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: .15),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              setState(() => _isSearching = false);
              _searchController.clear();
            },
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌤️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 24),
          const CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2),
          const SizedBox(height: 16),
          Text(
            'Fetching weather...',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .7),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 20),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => setState(() {
                _error = null;
                _isSearching = true;
              }),
              icon: const Icon(Icons.search),
              label: const Text('Search manually'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: .2),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _fetchByGPS,
              icon: const Icon(Icons.my_location, color: Colors.white70),
              label: Text(
                'Try GPS again',
                style: TextStyle(color: Colors.white.withValues(alpha: .7)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchPrompt() {
    return Column(
      children: [
        if (_isSearching) _buildSearchBar(),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🌍', style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 24),
                  const Text(
                    'SkyWatch',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Real-time weather for any city in the world.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .7),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 40),
                  if (!_isSearching) ...[
                    ElevatedButton.icon(
                      onPressed: _fetchByGPS,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Use My Location'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1a6fc4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _isSearching = true),
                      icon: const Icon(Icons.search, color: Colors.white),
                      label: const Text(
                        'Search a City',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherContent() {
    final w = _weather!;
    return Column(
      children: [
        if (_isSearching) _buildSearchBar(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main weather display
                      Center(
                        child: Column(
                          children: [
                            Text(
                              w.weatherIcon,
                              style: const TextStyle(fontSize: 100),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${w.temperature.round()}°C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 72,
                                fontWeight: FontWeight.w200,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              w.description.toUpperCase(),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .8),
                                fontSize: 16,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Feels like ${w.feelsLike.round()}°C  ·  H:${w.tempMax.round()}°  L:${w.tempMin.round()}°',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .65),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Detail cards grid
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.6,
                        children: [
                          WeatherDetailCard(
                            label: 'Humidity',
                            value: '${w.humidity}%',
                            icon: Icons.water_drop_outlined,
                            iconColor: Colors.blue.shade200,
                          ),
                          WeatherDetailCard(
                            label: 'Wind Speed',
                            value: '${w.windSpeed.toStringAsFixed(1)} m/s',
                            icon: Icons.air,
                            iconColor: Colors.green.shade200,
                          ),
                          WeatherDetailCard(
                            label: 'Pressure',
                            value: '${w.pressure.round()} hPa',
                            icon: Icons.speed_outlined,
                            iconColor: Colors.orange.shade200,
                          ),
                          WeatherDetailCard(
                            label: 'Visibility',
                            value: '${(w.visibility / 1000).toStringAsFixed(1)} km',
                            icon: Icons.visibility_outlined,
                            iconColor: Colors.purple.shade200,
                          ),
                          WeatherDetailCard(
                            label: 'Sunrise',
                            value: DateFormat('h:mm a').format(w.sunrise),
                            icon: Icons.wb_twilight,
                            iconColor: Colors.yellow.shade200,
                          ),
                          WeatherDetailCard(
                            label: 'Sunset',
                            value: DateFormat('h:mm a').format(w.sunset),
                            icon: Icons.nights_stay_outlined,
                            iconColor: Colors.deepOrange.shade200,
                          ),
                        ],
                      ),

                      // 5-day forecast
                      if (w.forecast.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(
                          '5-DAY FORECAST',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .6),
                            fontSize: 13,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 130,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: w.forecast.length,
                            itemBuilder: (ctx, i) =>
                                ForecastCard(forecast: w.forecast[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
