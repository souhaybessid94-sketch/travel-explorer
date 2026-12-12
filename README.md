# Travel Explorer

Flutter app to explore countries, check live destination info and plan trips.
Polytech INTL 2026/2027, Licence Informatique 3, Atelier Flutter.

## Features
- Grid of countries with search, region filter, sort and pull to refresh
- Detail screen with current weather and a currency converter
- Favorites and trips, saved on the device
- Last country list cached (refreshed after 24 h or on pull)
- Light/dark theme following the device, Hero animation, unit tests

## Personal twist: Compare
Pick two countries and compare population, area, currency, exchange rate and
current weather side by side.

## APIs
| API | Used for |
|---|---|
| REST Countries v5 | Country list (key required) |
| Open-Meteo | Current weather |
| Frankfurter | Exchange rates |

## Run
1. Create a free key on restcountries.com.
2. `flutter pub get`
3. `flutter run --dart-define=RC_API_KEY=your_key`

On Chrome, add your localhost origin to the key's allowed origins.
Use a fixed port, for example `--web-port=5000`.

Tests: `flutter test`

## Structure
`lib/models`, `lib/services` (all HTTP and storage), `lib/providers` (state),
`lib/screens`, `lib/widgets`.

## Screenshots
<!-- Add your own: Explore, Detail, My Trips, Compare -->
