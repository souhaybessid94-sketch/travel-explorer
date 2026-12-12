import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// An error with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// GET a URL and decode its JSON. Every failure becomes an [ApiException].
Future<dynamic> getJson(
  http.Client client,
  Uri uri, {
  Map<String, String>? headers,
}) async {
  try {
    final response = await client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    switch (response.statusCode) {
      case 200:
        return jsonDecode(utf8.decode(response.bodyBytes));
      case 401:
        throw const ApiException('Invalid API key.');
      case 403:
        throw const ApiException(
            'Access refused: monthly quota reached or key not allowed.');
      case 429:
        throw const ApiException('Too many requests. Wait a few seconds.');
      default:
        throw ApiException(
            'The service is unavailable (error ${response.statusCode}).');
    }
  } on TimeoutException {
    throw const ApiException('The server took too long to answer.');
  } on http.ClientException {
    throw const ApiException('Network error. Check your internet connection.');
  } on FormatException {
    throw const ApiException('The server sent an unreadable answer.');
  }
}
