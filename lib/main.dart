import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/compare_provider.dart';
import 'providers/countries_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/home_screen.dart';
import 'services/country_service.dart';
import 'services/currency_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService(await SharedPreferences.getInstance());

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => WeatherService()),
        Provider(create: (_) => CurrencyService()),
        ChangeNotifierProvider(
          create: (_) => CountriesProvider(CountryService(), storage)..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsProvider(storage)),
        ChangeNotifierProvider(create: (_) => CompareProvider()),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: Colors.teal, brightness: brightness),
        useMaterial3: true,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark), // follows the device setting
      home: const HomeScreen(),
    );
  }
}
