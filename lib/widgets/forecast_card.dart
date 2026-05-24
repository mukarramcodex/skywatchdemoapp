import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';

class ForecastCard extends StatelessWidget {
  final ForecastModel forecast;

  const ForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            DateFormat('EEE').format(forecast.dateTime),
            style: TextStyle(
              color: Colors.white.withValues(alpha: .8),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            forecast.weatherIcon,
            style: const TextStyle(fontSize: 26),
          ),
          Text(
            '${forecast.temperature.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${forecast.humidity}%',
            style: TextStyle(
              color: Colors.blue.shade200,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
