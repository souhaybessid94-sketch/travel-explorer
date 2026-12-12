import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../providers/destination_provider.dart';
import '../utils.dart';
import '../widgets/currency_converter.dart';
import '../widgets/flag_image.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

class DetailScreen extends StatelessWidget {
  final Country country;
  final String? heroTag;
  const DetailScreen({super.key, required this.country, this.heroTag});

  static Route<void> route(Country country, {String? heroTag}) {
    return MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (context) =>
            DestinationProvider(country, context.read(), context.read()),
        child: DetailScreen(country: country, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<CountriesProvider, bool>(
        (p) => p.isFavorite(country.code));
    Widget flag = FlagImage(url: country.flagUrl, height: 180);
    if (heroTag != null) flag = Hero(tag: heroTag!, child: flag);

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: 'Favorite',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () =>
                context.read<CountriesProvider>().toggleFavorite(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: flag),
          const SizedBox(height: 16),
          _info('Capital', country.capital),
          _info('Region', country.region),
          _info('Population', formatNumber(country.population)),
          _info('Area', '${formatNumber(country.area.round())} km²'),
          _info('Currency', country.currencyCode ?? '—'),
          const SizedBox(height: 16),
          const WeatherCard(),
          const CurrencyConverter(),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TripFormScreen(destination: country)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(width: 110, child: Text(label)),
            Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
}
