import 'package:flutter/material.dart';
import 'screens/weather_screen.dart';

void main() {
  runApp(const SkyWatchApp());
}

class SkyWatchApp extends StatelessWidget {
  const SkyWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkyWatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1a6fc4),
        brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const WeatherScreen(),
    );
  }
}
