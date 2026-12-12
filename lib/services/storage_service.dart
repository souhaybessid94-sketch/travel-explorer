import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/trip.dart';

/// Everything saved on the device.
class StorageService {
  static const _favoritesKey = 'favorites';
  static const _tripsKey = 'trips';
  static const _countriesKey = 'countries';
  static const _countriesDateKey = 'countries_date';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  Set<String> loadFavorites() =>
      (_prefs.getStringList(_favoritesKey) ?? []).toSet();

  Future<void> saveFavorites(Set<String> codes) =>
      _prefs.setStringList(_favoritesKey, codes.toList());

  List<Trip> loadTrips() => _decodeList(_tripsKey, Trip.fromJson);

  Future<void> saveTrips(List<Trip> trips) => _prefs.setString(
      _tripsKey, jsonEncode(trips.map((t) => t.toJson()).toList()));

  List<Country> loadCountries() => _decodeList(_countriesKey, Country.fromJson);

  DateTime? get countriesDate =>
      DateTime.tryParse(_prefs.getString(_countriesDateKey) ?? '');

  Future<void> saveCountries(List<Country> countries) async {
    await _prefs.setString(
        _countriesKey, jsonEncode(countries.map((c) => c.toJson()).toList()));
    await _prefs.setString(
        _countriesDateKey, DateTime.now().toIso8601String());
  }

  List<T> _decodeList<T>(String key, T Function(Map<String, dynamic>) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => parse(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // damaged data: start clean instead of crashing
    }
  }
}
