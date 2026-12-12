class Weather {
  final double temperature; // °C
  final double windSpeed; // km/h
  final int code; // WMO weather code

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
  });

  factory Weather.fromJson(Map<String, dynamic> json) => Weather(
        temperature: (json['temperature'] as num).toDouble(),
        windSpeed: (json['windspeed'] as num).toDouble(),
        code: (json['weathercode'] as num).toInt(),
      );

  String get description {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    return 'Thunderstorm';
  }
}
