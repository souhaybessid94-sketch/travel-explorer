import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import '../services/weather_service.dart';

/// Live data (weather and exchange rate) for one country.
class DestinationProvider extends ChangeNotifier {
  final Country country;
  final WeatherService _weatherService;
  final CurrencyService _currencyService;

  DestinationProvider(
      this.country, this._weatherService, this._currencyService) {
    loadWeather();
    loadRate();
  }

  static const baseCurrencies = ['EUR', 'USD', 'GBP'];

  Weather? weather;
  bool weatherLoading = false;
  String? weatherError;

  String base = 'EUR';
  double amount = 100;
  double? rate;
  bool rateLoading = false;
  String? rateError;

  bool _disposed = false;

  double? get converted => rate == null ? null : amount * rate!;

  Future<void> loadWeather() async {
    if (!country.hasCoordinates) {
      weatherError = 'No coordinates for this country.';
      return;
    }
    weatherLoading = true;
    weatherError = null;
    _notify();
    try {
      weather = await _weatherService.fetchCurrent(
          country.latitude!, country.longitude!);
    } on ApiException catch (e) {
      weatherError = e.message;
    } catch (_) {
      weatherError = 'Could not read the weather.';
    }
    weatherLoading = false;
    _notify();
  }

  Future<void> loadRate() async {
    final target = country.currencyCode;
    if (target == null) {
      rateError = 'No currency listed for this country.';
      return;
    }
    final requested = base;
    rate = null;
    rateLoading = true;
    rateError = null;
    _notify();

    double? result;
    String? error;
    try {
      result = await _currencyService.fetchRate(requested, target);
      if (result == null) {
        error = 'Conversion to $target is not supported by Frankfurter.';
      }
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Could not read the exchange rate.';
    }
    if (requested != base) return; // the user changed currency meanwhile
    rate = result;
    rateError = error;
    rateLoading = false;
    _notify();
  }

  void setBase(String value) {
    base = value;
    loadRate();
  }

  void setAmount(String text) {
    amount = double.tryParse(text.replaceAll(',', '.')) ?? 0;
    _notify();
  }

  // The screen can be closed before a request finishes.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
