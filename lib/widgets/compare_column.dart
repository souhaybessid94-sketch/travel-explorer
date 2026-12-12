import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/destination_provider.dart';
import '../utils.dart';
import 'flag_image.dart';

/// One side of the Compare screen.
class CompareColumn extends StatelessWidget {
  const CompareColumn({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DestinationProvider>();
    final country = data.country;
    final weather = data.weather;

    return Column(
      children: [
        const SizedBox(height: 8),
        FlagImage(url: country.flagUrl, height: 80),
        _row('Population', formatNumber(country.population)),
        _row('Area', '${formatNumber(country.area.round())} km²'),
        _row('Currency', country.currencyCode ?? '—'),
        _row(
          '1 ${data.base} =',
          data.rateLoading
              ? 'Loading…'
              : data.rate == null
                  ? data.rateError ?? '—'
                  : '${data.rate!.toStringAsFixed(2)} ${country.currencyCode}',
        ),
        _row(
          'Weather',
          data.weatherLoading
              ? 'Loading…'
              : weather == null
                  ? data.weatherError ?? '—'
                  : '${weather.temperature} °C, ${weather.description}',
        ),
        if (data.weatherError != null || data.rateError != null)
          TextButton(
            onPressed: () {
              data.loadWeather();
              data.loadRate();
            },
            child: const Text('Retry'),
          ),
      ],
    );
  }

  Widget _row(String label, String value) => Card(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Text(label),
                Text(value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
}
