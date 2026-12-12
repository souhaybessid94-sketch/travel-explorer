/// One country, built from a REST Countries v5 object.
class Country {
  final String code; // alpha-2, e.g. "TN"
  final String name;
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final String? currencyCode;
  final double? latitude;
  final double? longitude;
  final double area; // km²

  const Country({
    required this.code,
    required this.name,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.currencyCode,
    required this.latitude,
    required this.longitude,
    required this.area,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
  
  /// Unique key for favorites, Hero tags and widget keys.
  /// A few countries have an empty code in the API, so fall back to the name.
  String get id => code.isNotEmpty ? code : name;
  
  /// Flag image used by the UI. flagcdn.com allows normal image loading on web.
  String get flagSrc => code.isNotEmpty
      ? 'https://flagcdn.com/w320/${code.toLowerCase()}.png'
      : flagUrl;
  
  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'] as Map<String, dynamic>?;
    final codes = json['codes'] as Map<String, dynamic>?;
    final flag = json['flag'] as Map<String, dynamic>?;
    final capitals = json['capitals'] as List<dynamic>?;
    final coordinates = json['coordinates'] as Map<String, dynamic>?;
    final area = json['area'] as Map<String, dynamic>?;
    final code = codes?['alpha_2'] as String? ?? '';

    return Country(
      code: code,
      name: names?['common'] as String? ?? 'Unknown',
      flagUrl: flag?['url_png'] as String? ??
          'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png',
      capital: (capitals != null && capitals.isNotEmpty)
          ? (capitals.first as Map<String, dynamic>)['name'] as String? ?? '—'
          : '—',
      region: json['region'] as String? ?? 'Other',
      population: (json['population'] as num?)?.toInt() ?? 0,
      currencyCode: _readCurrency(json['currencies']),
      latitude: (coordinates?['lat'] as num?)?.toDouble(),
      longitude: (coordinates?['lng'] as num?)?.toDouble(),
      area: (area?['kilometers'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Accepts a list of {code: ...} or a map keyed by currency code.
  static String? _readCurrency(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is Map) return first['code'] as String?;
      if (first is String) return first;
    }
    if (value is Map && value.isNotEmpty) return value.keys.first as String;
    return null;
  }

  /// Same shape as the API, so the cache can reuse [Country.fromJson].
  Map<String, dynamic> toJson() => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'flag': {'url_png': flagUrl},
        'capitals': [
          {'name': capital}
        ],
        'region': region,
        'population': population,
        'currencies': [
          if (currencyCode != null) {'code': currencyCode}
        ],
        'coordinates': {'lat': latitude, 'lng': longitude},
        'area': {'kilometers': area},
      };
}
