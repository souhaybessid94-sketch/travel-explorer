import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/destination_provider.dart';
import 'error_view.dart';

class CurrencyConverter extends StatelessWidget {
  const CurrencyConverter({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DestinationProvider>();
    final target = data.country.currencyCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: data.amount.toStringAsFixed(0),
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    onChanged: data.setAmount,
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: data.base,
                  onChanged: (value) => data.setBase(value!),
                  items: [
                    for (final code in DestinationProvider.baseCurrencies)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (data.rateLoading)
              const CircularProgressIndicator()
            else if (data.converted != null)
              Text('= ${data.converted!.toStringAsFixed(2)} $target',
                  style: Theme.of(context).textTheme.titleLarge)
            else
              ErrorView(
                message: data.rateError ?? 'No rate.',
                onRetry: data.loadRate,
              ),
          ],
        ),
      ),
    );
  }
}
