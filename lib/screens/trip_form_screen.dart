import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';
import '../utils.dart';
import 'country_picker_screen.dart';

/// Create a trip, or edit [trip]. The form values are local to this screen.
class TripFormScreen extends StatefulWidget {
  final Trip? trip;
  final Country? destination;
  const TripFormScreen({super.key, this.trip, this.destination});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notes;
  String? _code;
  String? _name;
  DateTimeRange? _dates;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _notes = TextEditingController(text: trip?.notes ?? '');
    _code = trip?.countryCode ?? widget.destination?.code;
    _name = trip?.countryName ?? widget.destination?.name;
    if (trip != null) {
      _dates = DateTimeRange(start: trip.start, end: trip.end);
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final country = await CountryPickerScreen.pick(context);
    if (country == null || !mounted) return;
    setState(() {
      _code = country.code;
      _name = country.name;
    });
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = _dates?.start;
    final range = await showDateRangePicker(
      context: context,
      // An old trip must stay editable, so allow its start date.
      firstDate: start != null && start.isBefore(today) ? start : today,
      lastDate: DateTime(today.year + 5),
      initialDateRange: _dates,
    );
    if (range == null || !mounted) return;
    setState(() => _dates = range);
  }

  void _save() {
    context.read<TripsProvider>().save(Trip(
          id: widget.trip?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          countryCode: _code!,
          countryName: _name!,
          start: _dates!.start,
          end: _dates!.end,
          notes: _notes.text.trim(),
        ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final complete = _code != null && _dates != null;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.trip == null ? 'Plan a trip' : 'Edit trip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.flag),
            title: Text(_name ?? 'Choose a destination'),
            onTap: _pickCountry,
          ),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: Text(_dates == null
                ? 'Choose dates'
                : '${formatDate(_dates!.start)} → ${formatDate(_dates!.end)}'),
            onTap: _pickDates,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: complete ? _save : null,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
