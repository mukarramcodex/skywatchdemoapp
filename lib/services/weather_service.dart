import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // ⚠️ IMPORTANT: Replace with your own API key from https://openweathermap.org/api
  // Free tier is sufficient for this app (1000 calls/day)
  static const String _apiKey = '21bde729abacd868b99eedff48f3a82e';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  /// Fetch current weather by city name
  Future<WeatherModel> getWeatherByCity(String city) async {
    final url = Uri.parse(
      '$_baseUrl/weather?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric',
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw Exception('Connection timed out. Check your internet.'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final weather = WeatherModel.fromJson(data);
      // Attach forecast
      final forecast = await getForecastByCoords(
        data['coord']['lat'].toDouble(),
        data['coord']['lon'].toDouble(),
      );
      return WeatherModel(
        cityName: weather.cityName,
        country: weather.country,
        temperature: weather.temperature,
        feelsLike: weather.feelsLike,
        tempMin: weather.tempMin,
        tempMax: weather.tempMax,
        humidity: weather.humidity,
        windSpeed: weather.windSpeed,
        description: weather.description,
        mainCondition: weather.mainCondition,
        visibility: weather.visibility,
        pressure: weather.pressure,
        sunrise: weather.sunrise,
        sunset: weather.sunset,
        forecast: forecast,
      );
    } else if (response.statusCode == 404) {
      throw Exception('City "$city" not found. Please check the spelling.');
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your OpenWeatherMap API key.');
    } else {
      throw Exception('Failed to load weather (${response.statusCode}).');
    }
  }

  /// Fetch current weather by coordinates (lat/lon)
  Future<WeatherModel> getWeatherByCoords(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw Exception('Connection timed out. Check your internet.'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final weather = WeatherModel.fromJson(data);
      final forecast = await getForecastByCoords(lat, lon);
      return WeatherModel(
        cityName: weather.cityName,
        country: weather.country,
        temperature: weather.temperature,
        feelsLike: weather.feelsLike,
        tempMin: weather.tempMin,
        tempMax: weather.tempMax,
        humidity: weather.humidity,
        windSpeed: weather.windSpeed,
        description: weather.description,
        mainCondition: weather.mainCondition,
        visibility: weather.visibility,
        pressure: weather.pressure,
        sunrise: weather.sunrise,
        sunset: weather.sunset,
        forecast: forecast,
      );
    } else {
      throw Exception('Failed to load weather data.');
    }
  }

  /// Fetch 5-day / 3-hour forecast
  Future<List<ForecastModel>> getForecastByCoords(
      double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 10),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['list'];

      // Filter to one entry per day (noon forecast)
      final Map<String, ForecastModel> dailyMap = {};
      for (var item in list) {
        final dt = DateTime.fromMillisecondsSinceEpoch(
            (item['dt'] as int) * 1000);
        final key = '${dt.year}-${dt.month}-${dt.day}';
        // Prefer the noon forecast (12:00)
        if (!dailyMap.containsKey(key) || dt.hour == 12) {
          dailyMap[key] = ForecastModel.fromJson(item);
        }
      }

      // Return next 5 days (skip today)
      final today = DateTime.now();
      final todayKey = '${today.year}-${today.month}-${today.day}';
      return dailyMap.entries
          .where((e) => e.key != todayKey)
          .take(5)
          .map((e) => e.value)
          .toList();
    } else {
      return [];
    }
  }
}
