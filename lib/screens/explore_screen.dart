import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import 'detail_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountriesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: _body(context, provider),
    );
  }

  Widget _body(BuildContext context, CountriesProvider provider) {
    if (provider.all.isEmpty) {
      if (provider.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return ErrorView(
        message: provider.error ?? 'No countries found.',
        onRetry: () => provider.load(force: true),
      );
    }

    final countries = provider.visible;
    return Column(
      children: [
        if (provider.isLoading) const LinearProgressIndicator(),
        if (provider.error != null)
          MaterialBanner(
            content: Text('${provider.error} Showing saved data.'),
            actions: [
              TextButton(
                onPressed: () => provider.load(force: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            onChanged: provider.setQuery,
            decoration: const InputDecoration(
              hintText: 'Search a country',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: provider.region,
                  onChanged: provider.setRegion,
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All regions')),
                    for (final region in provider.regions)
                      DropdownMenuItem(value: region, child: Text(region)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<SortOption>(
                value: provider.sort,
                onChanged: (value) => provider.setSort(value!),
                items: const [
                  DropdownMenuItem(
                      value: SortOption.name, child: Text('Name')),
                  DropdownMenuItem(
                      value: SortOption.population, child: Text('Population')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => provider.load(force: true),
            child: countries.isEmpty
                // A ListView keeps pull to refresh working when empty.
                ? ListView(children: const [
                    Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('No country matches.')),
                    ),
                  ])
                : GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: countries.length,
                    itemBuilder: (context, i) {
                      final country = countries[i];
                      return CountryCard(
                        country: country,
                        isFavorite: provider.isFavorite(country.code),
                        onTap: () => Navigator.push(
                          context,
                          DetailScreen.route(country,
                              heroTag: 'flag-${country.code}'),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
