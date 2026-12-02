# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Versions match `pubspec.yaml`
and the GitHub Releases.

## [1.0.0+1] — 2026-12-03

### Added
- City search on Open-Meteo, debounced, with a per-query cache in Documents and a "saved … ago" banner offline.
- City detail with a 3-day forecast, my trips to that city, an OpenStreetMap link.
- My trips on MockAPI: create, edit, duplicate, delete (asks first), filter chips, list/grid at 600 px.
- Fake login with the token in secure storage; a 401 returns to login.
- Settings in shared_preferences (dark mode, default filter), profile photo with the camera permission flow, About.
- 49 tests; signed, obfuscated release with my icon and splash.
