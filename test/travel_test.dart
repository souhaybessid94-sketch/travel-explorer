import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/country_service.dart';

const tunisia = {
  'names': {'common': 'Tunisia'},
  'codes': {'alpha_2': 'TN'},
  'capitals': [
    {'name': 'Tunis'}
  ],
  'region': 'Africa',
  'population': 12000000,
  'currencies': [
    {'code': 'TND'}
  ],
  'coordinates': {'lat': 34, 'lng': 9},
  'area': {'kilometers': 163610},
};

void main() {
  test('fromJson reads the v5 fields', () {
    final country = Country.fromJson(tunisia);
    expect(country.name, 'Tunisia');
    expect(country.capital, 'Tunis');
    expect(country.currencyCode, 'TND');
    expect(country.latitude, 34.0);
  });

  test('fromJson survives missing fields', () {
    final country = Country.fromJson({});
    expect(country.name, 'Unknown');
    expect(country.hasCoordinates, false);
  });

  test('fetchAll follows pagination', () async {
    var calls = 0;
    final service = CountryService(
      apiKey: 'test',
      client: MockClient((request) async {
        calls++;
        return http.Response(
          jsonEncode({
            'data': {
              'objects': [tunisia],
              'meta': {'more': calls < 3},
            }
          }),
          200,
        );
      }),
    );
    expect((await service.fetchAll()).length, 3);
    expect(calls, 3);
  });

  test('a bad key gives a readable error', () {
    final service = CountryService(
      apiKey: 'bad',
      client: MockClient((_) async => http.Response('', 401)),
    );
    expect(service.fetchAll(), throwsA(isA<ApiException>()));
  });
    test('id falls back to the name when the code is empty', () {
    final country = Country.fromJson({
      'names': {'common': 'Abkhazia'},
      'codes': {'alpha_2': ''},
    });
    expect(country.id, 'Abkhazia');
  });
}
