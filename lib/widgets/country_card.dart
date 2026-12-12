import 'package:flutter/material.dart';

import '../models/country.dart';
import 'flag_image.dart';

class CountryCard extends StatelessWidget {
  final Country country;
  final bool isFavorite;
  final VoidCallback onTap;

  const CountryCard({
    super.key,
    required this.country,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: Hero(
                  tag: 'flag-${country.code}',
                  child: FlagImage(url: country.flagUrl),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                country.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(country.capital,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              if (isFavorite) const Icon(Icons.favorite, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
