import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';

class WeatherService {
  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<Weather> fetchCurrent(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current_weather': 'true',
    });
    final body = await getJson(_client, uri);
    final current = body is Map ? body['current_weather'] : null;
    if (current is! Map<String, dynamic>) {
      throw const ApiException('No weather data for this place.');
    }
    return Weather.fromJson(current);
  }
}
