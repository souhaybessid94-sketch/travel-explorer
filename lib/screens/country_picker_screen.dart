import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../widgets/flag_image.dart';

/// A searchable list that returns the chosen country.
class CountryPickerScreen extends StatefulWidget {
  const CountryPickerScreen({super.key});

  static Future<Country?> pick(BuildContext context) => Navigator.push<Country>(
        context,
        MaterialPageRoute(builder: (_) => const CountryPickerScreen()),
      );

  @override
  State<CountryPickerScreen> createState() => _CountryPickerScreenState();
}

class _CountryPickerScreenState extends State<CountryPickerScreen> {
  String _query = ''; // local: must not change the Explore search

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CountriesProvider>().all;
    final results = CountriesProvider.search(all, _query)
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Search a country'),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: results.isEmpty
          ? const Center(child: Text('No country found.'))
          : ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, i) {
                final country = results[i];
                return ListTile(
                  leading: SizedBox(
                      width: 56, child: FlagImage(url: country.flagSrc)),
                  title: Text(country.name),
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
    );
  }
}
