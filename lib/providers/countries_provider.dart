import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';
import '../services/storage_service.dart';

enum SortOption { name, population }

/// Countries list, search/filter/sort state and favorites.
class CountriesProvider extends ChangeNotifier {
  final CountryService _service;
  final StorageService _storage;

  CountriesProvider(this._service, this._storage)
      : _favorites = _storage.loadFavorites();

  List<Country> _all = [];
  final Set<String> _favorites;
  bool _loading = false;
  String? _error;
  String _query = '';
  String? _region;
  SortOption _sort = SortOption.name;

  List<Country> get all => _all;
  bool get isLoading => _loading;
  String? get error => _error;
  String get query => _query;
  String? get region => _region;
  SortOption get sort => _sort;

  List<String> get regions =>
      _all.map((c) => c.region).toSet().toList()..sort();

  /// The list shown on Explore: filtered by search and region, then sorted.
  List<Country> get visible {
    final result = search(_all, _query)
        .where((c) => _region == null || c.region == _region)
        .toList();
    switch (_sort) {
      case SortOption.name:
        result.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.population:
        result.sort((a, b) => b.population.compareTo(a.population));
    }
    return result;
  }

  List<Country> get favorites =>
      _all.where((c) => _favorites.contains(c.code)).toList();

  static List<Country> search(List<Country> list, String query) {
    final q = query.trim().toLowerCase();
    return list.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  Country? byCode(String code) {
    for (final country in _all) {
      if (country.code == code) return country;
    }
    return null;
  }

  /// Uses the saved list if it is less than a day old (saves API quota).
  /// [force] is used by pull to refresh and Retry.
  Future<void> load({bool force = false}) async {
    if (_loading) return;

    if (_all.isEmpty) _all = _storage.loadCountries();
    final date = _storage.countriesDate;
    final fresh =
        date != null && DateTime.now().difference(date).inHours < 24;
    if (!force && fresh && _all.isNotEmpty) {
      notifyListeners();
      return;
    }

    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _service.fetchAll();
      await _storage.saveCountries(_all);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong while loading countries.';
    }
    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String? value) {
    _region = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    _sort = value;
    notifyListeners();
  }

  bool isFavorite(String code) => _favorites.contains(code);

  void toggleFavorite(String code) {
    if (!_favorites.remove(code)) _favorites.add(code);
    notifyListeners();
    _storage.saveFavorites(_favorites);
  }
}
