import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/destination_provider.dart';
import 'error_view.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DestinationProvider>();
    final weather = data.weather;

    final Widget content;
    if (data.weatherLoading) {
      content = const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (weather == null) {
      content = ErrorView(
        message: data.weatherError ?? 'No weather data.',
        onRetry: data.loadWeather,
      );
    } else {
      content = ListTile(
        leading: const Icon(Icons.thermostat),
        title: Text('${weather.temperature} °C, ${weather.description}'),
        subtitle: Text('Wind ${weather.windSpeed} km/h'),
      );
    }
    return Card(child: content);
  }
}
