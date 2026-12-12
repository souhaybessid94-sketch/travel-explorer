import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/compare_provider.dart';
import '../providers/destination_provider.dart';
import '../widgets/compare_column.dart';
import 'country_picker_screen.dart';

/// Personal twist: two countries side by side.
class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final compare = context.watch<CompareProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare'),
        actions: [
          IconButton(
            tooltip: 'Swap',
            icon: const Icon(Icons.swap_horiz),
            onPressed: compare.swap,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: _side(context, compare.first, compare.setFirst)),
            const SizedBox(width: 8),
            Expanded(
                child: _side(context, compare.second, compare.setSecond)),
          ],
        ),
      ),
    );
  }

  Widget _side(
    BuildContext context,
    Country? country,
    ValueChanged<Country> onPicked,
  ) {
    return Column(
      children: [
        OutlinedButton(
          onPressed: () async {
            final picked = await CountryPickerScreen.pick(context);
            if (picked != null) onPicked(picked);
          },
          child: Text(country?.name ?? 'Choose',
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (country != null)
          // The key creates a new provider when the country changes.
          ChangeNotifierProvider(
            key: ValueKey(country.code),
            create: (context) =>
                DestinationProvider(country, context.read(), context.read()),
            child: const CompareColumn(),
          ),
      ],
    );
  }
}
