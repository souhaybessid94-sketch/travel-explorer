# Travel Explorer

Flutter app to explore countries, check live destination info and plan trips.
Polytech INTL 2026/2027, Licence Informatique 3, Atelier Flutter.

## Screenshots

| Explore | Detail |
|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) |

| My Trips | Compare |
|---|---|
| ![My Trips](screenshots/trips.png) | ![Compare](screenshots/compare.png) |

## Features
- Grid of countries (flag, name, capital) with search, region filter, sort by name or population, and pull to refresh
- Detail screen with current weather and a currency converter
- Favorites and trips (destination, dates, notes), saved on the device with `shared_preferences`
- Last country list cached for 24 hours (saves API quota)
- Loading indicators, and error messages with a Retry button
- Light and dark theme following the device, Hero animation on flags, unit tests

## Personal twist: Compare
Pick two countries on the Compare tab and see them side by side: population, area, currency, exchange rate and current weather. The two selected countries live in `CompareProvider`, and each side loads its own live data with a `DestinationProvider`.

## APIs
| API | Used for |
|---|---|
| REST Countries v5 | Country list (free key required) |
| Open-Meteo | Current weather, chained from the country's latitude and longitude |
| Frankfurter | Exchange rates, chained from the country's currency code |
| flagcdn.com | Flag images from the country code (REST Countries' flag CDN does not allow normal image loading in the browser) |

Frankfurter supports about 30 currencies. When a country's currency is not supported (for example TND), the app shows a clear message instead of crashing.

## How to run
1. Install Flutter and Chrome.
2. Create a free account on restcountries.com and copy your API key.
3. On the API Keys page, edit your key and add `localhost` to **CORS allowed origins** (needed to run on Chrome).
4. Get the dependencies and run, passing your key (never commit it):

```
flutter pub get
flutter run -d chrome --web-port=5000 --dart-define=RC_API_KEY=your_key
```

The key is read with `String.fromEnvironment('RC_API_KEY')`. Use the same web port each time, because Chrome stores favorites and trips per address.

Tests: `flutter test`

## Project structure
```
lib/
  models/      Country, Weather, Trip
  services/    all HTTP calls and local storage
  providers/   CountriesProvider, TripsProvider, DestinationProvider, CompareProvider
  screens/     Explore, Detail, My Trips, Trip form, Compare, country picker
  widgets/     reusable widgets (country card, flag, error view, ...)
```

## Notes
- On web, the key is sent as the `api-key` query parameter, because the `Authorization` header makes Chrome send a CORS preflight request that the API refuses. On other platforms the header is used.
- Flag images come from flagcdn.com, built from the country's two-letter code.
- AI usage is described in [AI_LOG.md](AI_LOG.md).