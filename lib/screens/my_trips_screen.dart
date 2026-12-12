import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/trips_provider.dart';
import '../utils.dart';
import '../widgets/flag_image.dart';
import 'detail_screen.dart';
import 'trip_form_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountriesProvider>();
    final trips = context.watch<TripsProvider>().trips;
    final favorites = countries.favorites;
    final heading = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TripFormScreen())),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Text('Planned trips', style: heading),
          if (trips.isEmpty)
            const ListTile(title: Text('No trip planned yet.')),
          for (final trip in trips)
            Card(
              child: ListTile(
                title: Text(trip.countryName),
                subtitle: Text(
                    '${formatDate(trip.start)} → ${formatDate(trip.end)}'
                    '${trip.notes.isEmpty ? '' : '\n${trip.notes}'}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => TripFormScreen(trip: trip)),
                ),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<TripsProvider>().delete(trip.id),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Favorites', style: heading),
          if (favorites.isEmpty)
            const ListTile(title: Text('No favorite yet.')),
          for (final country in favorites)
            ListTile(
              leading: SizedBox(
                  width: 56, child: FlagImage(url: country.flagUrl)),
              title: Text(country.name),
              subtitle: Text(country.capital),
              trailing: IconButton(
                tooltip: 'Remove favorite',
                icon: const Icon(Icons.favorite),
                onPressed: () => countries.toggleFavorite(country.code),
              ),
              onTap: () =>
                  Navigator.push(context, DetailScreen.route(country)),
            ),
        ],
      ),
    );
  }
}
