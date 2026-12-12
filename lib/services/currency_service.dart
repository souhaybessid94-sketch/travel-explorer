import 'package:http/http.dart' as http;

import 'api_exception.dart';

class CurrencyService {
  final http.Client _client;
  CurrencyService({http.Client? client}) : _client = client ?? http.Client();

  /// How much 1 [from] is worth in [to]. Returns null if [to] is not supported.
  Future<double?> fetchRate(String from, String to) async {
    if (from == to) return 1;

    final supported = await getJson(
        _client, Uri.https('api.frankfurter.dev', '/v1/currencies'));
    if (supported is! Map || !supported.containsKey(to)) return null;

    final body = await getJson(
      _client,
      Uri.https('api.frankfurter.dev', '/v1/latest', {'from': from, 'to': to}),
    );
    final rates = body is Map ? body['rates'] : null;
    final rate = rates is Map ? rates[to] : null;
    if (rate is! num) throw const ApiException('No exchange rate received.');
    return rate.toDouble();
  }
}
