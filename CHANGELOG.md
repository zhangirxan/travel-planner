# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Versions match `pubspec.yaml`
and the GitHub Releases.

## [1.1.2+4] — 2026-12-11

### Fixed
- City search showed noise: villages, airports, mountains, parks and places that matched only by an alternative name ("istan" brought Korkuteli and Istanbul Airport). Results are now towns whose name starts with the query, 5 000+ people first, biggest first (`destination_ranking.dart`, 4 tests).
- The launcher cut the icon's edges: the adaptive icon shows only the centre two thirds of its layer, so the artwork now sits inside that part.

## [1.1.1+3] — 2026-12-09

### Changed
- New app icon (plane, map, travel notebook) and a splash in its colour, Android 12 included.

## [1.1.0+2] — 2026-12-03

### Added
- Widget tests for settings (dark mode saved to prefs, sign out asks first); 51 tests.
- docs/: API response screenshots, the release signature, decisions, package verdicts, a planted trace.

### Changed
- A 404 now says the item is gone from the server and offers Go back.
- Checked with the largest system font (2.0) on every main screen: no overflow.

## [1.0.0+1] — 2026-12-03

### Added
- City search on Open-Meteo, debounced, with a per-query cache in Documents and a "saved … ago" banner offline.
- City detail with a 3-day forecast, my trips to that city, an OpenStreetMap link.
- My trips on MockAPI: create, edit, duplicate, delete (asks first), filter chips, list/grid at 600 px.
- Fake login with the token in secure storage; a 401 returns to login.
- Settings in shared_preferences (dark mode, default filter), profile photo with the camera permission flow, About.
- 49 tests; signed, obfuscated release with my icon and splash.
