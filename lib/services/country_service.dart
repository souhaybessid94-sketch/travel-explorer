import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';

class CountryService {
  static const _apiKey = String.fromEnvironment('RC_API_KEY');
  static const _fields = 'names.common,codes.alpha_2,flag.url_png,capitals,'
      'region,population,currencies,coordinates,area.kilometers';

  final http.Client _client;
  final String apiKey;

  CountryService({http.Client? client, this.apiKey = _apiKey})
      : _client = client ?? http.Client();

  /// Loads every country, 100 per request (free plan limit).
  Future<List<Country>> fetchAll() async {
    if (apiKey.isEmpty) {
      throw const ApiException(
          'Missing API key. Run with --dart-define=RC_API_KEY=your_key');
    }
    final countries = <Country>[];
    var offset = 0;
    var more = true;

    while (more && offset < 500) {
         final uri = Uri.https('api.restcountries.com', '/countries/v5', {
     'limit': '100',
     'offset': '$offset',
     'response_fields': _fields,
     // Chrome blocks the Authorization header (CORS preflight),
     // so on web the key goes in the URL instead.
     if (kIsWeb) 'api-key': apiKey,
   });
   final body = await getJson(_client, uri,
       headers: kIsWeb ? null : {'Authorization': 'Bearer $apiKey'});

      // Errors can come with status 200, so check the shape too.
      final data = body is Map ? body['data'] : null;
      if (data is! Map || data['objects'] is! List) {
        throw const ApiException('The countries API returned an error.');
      }
      for (final item in data['objects'] as List) {
        countries.add(Country.fromJson(item as Map<String, dynamic>));
      }
      more = (data['meta'] as Map?)?['more'] == true;
      offset += 100;
    }

    if (countries.isEmpty) throw const ApiException('No countries found.');
    return countries;
  }
}
