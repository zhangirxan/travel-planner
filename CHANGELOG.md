# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Versions match `pubspec.yaml`
and the GitHub Releases.

## [1.3.0+9] — 2026-12-11

### Added
- **Packing list** on a trip: add, tick, remove; "2 of 5 packed" with a bar. Stored inside the trip on MockAPI as a JSON array.
- **Expenses**: title, amount, category (stay / food / transport / fun / other). The budget card shows a progress bar, "Spent … · … left", red when over the budget.
- **Exchange rates**: the budget in USD and in the trip country's currency (open.er-api.com, no key, one request per run).
- **Countdown on Explore**: the nearest trip that isn't over, on its city photo — "In 6 days", "Trip in progress · 1 day left".
- **Weather on the trip's dates** when they are within 16 days (Open-Meteo `start_date` / `end_date`), with an icon for every day.

### Changed
- Checklist and expense changes show at once and go to the server after; if the server refuses, the old trip comes back with a message. Only the last of several quick saves is applied.

## [1.2.3+8] — 2026-12-11

### Fixed
- "saint petersburg" showed a US village of 400 people: when no big town starts with the query, big towns found by another name come first (St Petersburg, 5.3 M).
- Search in Cyrillic ("москва") found nothing with no hint: the API only knows Latin names, the empty view now says to try English.
- A reused list tile could keep the previous city's photo after a new search or another filter (`CityPhoto.didUpdateWidget`, widget test).
- Light theme: the collapsed photo app bar was white text on mint — now a dark bar in both themes.
- Phone turned sideways: the empty view's text was pushed off screen, error views didn't scroll.
- "Started 2277 days ago" for a trip that ended years ago: now "Trip in progress · 1 day left", "Last day today", "Ended 3 days ago".

## [1.2.2+7] — 2026-12-11

### Added
- Remove the profile photo (Profile → photo → Remove photo). Asks first, deletes the file from Documents, drops it from the image cache and the prefs; the person icon comes back.

## [1.2.1+6] — 2026-12-11

### Added
- Weather in °C or °F (Profile → Units). Open-Meteo converts on the server (`temperature_unit=fahrenheit`), the unit shown is the one in its `current_units`.

### Changed
- "My trips open with" setting removed — the chips on the tab already filter. Instead the last chip you picked is remembered by itself and comes back on the next launch (`TripsModel.onFilterChanged` → prefs in `main.dart`).
- Profile screen in cards: a big photo on top, Preferences, App; Sign out in red.

## [1.2.0+5] — 2026-12-11

### Added
- City photos from Wikipedia (`photo_repository.dart`): a big photo in the header of the city and trip screens that shrinks into the app bar on scroll, round thumbnails in the search results and the trip list. No photo / offline → the flag. One request per city per run.
- New look: trips are cards with a coloured status badge; the trip and city screens show facts as rows with icons; the weather card has an icon and a row of days; a "Notes" block of its own.
- Readable dates everywhere: `17 – 20 Dec 2026 · 3 nights · In 6 days` instead of `2026-12-17 → 2026-12-20`; population as `15.7 M`; budget per night.

### Changed
- Rating is asked and shown only for a Done trip — a star rating of a trip that hasn't happened made no sense.
- The login token is sent only to my trips server, no longer to Open-Meteo / Wikipedia (`ApiClient.sendToken`).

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
