import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/storage_service.dart';

class TripsProvider extends ChangeNotifier {
  final StorageService _storage;
  final List<Trip> _trips;

  TripsProvider(this._storage) : _trips = _storage.loadTrips();

  List<Trip> get trips =>
      [..._trips]..sort((a, b) => a.start.compareTo(b.start));

  /// Adds a trip, or replaces the one with the same id.
  void save(Trip trip) {
    _trips.removeWhere((t) => t.id == trip.id);
    _trips.add(trip);
    _commit();
  }

  void delete(String id) {
    _trips.removeWhere((t) => t.id == id);
    _commit();
  }

  void _commit() {
    notifyListeners();
    _storage.saveTrips(_trips);
  }
}
