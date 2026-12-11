# Travel planner — a Flutter REST client

Find a city, see its weather for the next days, and keep the trips you plan — for a
student planning a trip home or abroad. Each trip has a budget with expenses and the
amount in dollars / local money, a packing list, and the forecast for its own dates;
Explore counts down to the next trip.

| ![search](docs/screenshots/list.png) | ![city](docs/screenshots/detail.png) | ![my trips](docs/screenshots/trips.png) | ![trip](docs/screenshots/trip.png) | ![offline](docs/screenshots/offline.png) |
|---|---|---|---|---|
| search on the API | city: photo, facts, weather | my trips (MockAPI) | a trip: dates, budget, notes | offline: the saved search |

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true            # no network needed (exam machine)
flutter run                                         # real APIs, local defaults
flutter run --dart-define-from-file=env/local.json  # trips on a local Mockoon (10.0.2.2:3001)
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json --android-project-arg=force-version-code-ignoring-abi=true
```

Sign in with any email and a password of 8+ characters (the login is fake, the token
is real secure storage).

Release APK (arm64): see **Releases** → v1.3.0 — install on any Android phone.

## Architecture (five lines)
- `features/<name>/` — model, repository (interface + Http + Fake), ChangeNotifier, screens, per feature: destinations, trips, auth, settings
- `core/api/` — ApiClient: `Uri.https`, 10 s timeout, status before body, sealed `ApiException` (5 kinds), 401 → login
- repositories behind interfaces; fakes for tests and demo mode; `main.dart` is the only composition root
- storage: shared_preferences (settings), secure storage (token), files in Documents (search cache, photo)
- `flutter test`: 77 tests — models, MockClient error mapping, timeout, cache, debounce, join, validators, widget tests, auth gate

## APIs
- City search: Open-Meteo geocoding `GET /v1/search?name=` — public, no key
- Weather: Open-Meteo forecast — nested `current` and `daily`
- My trips: MockAPI `/trips` — GET, POST (201), PUT, DELETE; base URL in TEAM.md. The packing list and the expenses are JSON arrays inside a trip
- City photos: Wikipedia page summary `/api/rest_v1/page/summary/{title}` — public, no key
- Exchange rates: `open.er-api.com/v6/latest/KZT` — public, no key, daily

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything (solo) | Zhangirkhan Askarbek | — |

Details: [TEAM.md](TEAM.md) · Proposal: [PROPOSAL.md](PROPOSAL.md) · Changes: [CHANGELOG.md](CHANGELOG.md)

## Decisions

Twenty-two one-line decisions with what was rejected: [docs/decisions.md](docs/decisions.md).
Package verdicts: [docs/packages.md](docs/packages.md). A planted crash read line by line: [docs/trace.md](docs/trace.md).

**Demo:** [docs/demo.mp4](docs/demo.mp4) — the main flow in about two minutes (release build, real APIs).
API responses: [docs/api/](docs/api) · Release signature: [docs/signing.md](docs/signing.md)

## Pre-release checklist (v1.3.0)

Identity and version
- [x] applicationId final, reverse-domain — `kz.zhangirxan.travel_planner`
- [x] version name bumped, +N bumped — `1.0.0+1` → `1.1.0+2` → `1.1.1+3` → `1.1.2+4` → `1.2.0+5` → `1.2.1+6` → `1.2.2+7` → `1.2.3+8` → `1.3.0+9`
- [x] app name and icon are mine — "Travel planner", own adaptive icon
- [x] splash for Android 12+ — flutter_native_splash, `android12.png`

Code and config
- [x] analyze 0, format clean, tests green — see Quality below (77 tests)
- [x] no print(), logs gated by kDebugMode — `avoid_print`; `log(name: 'api')` only `if (kDebugMode)`
- [x] no secrets in code or repo, env file gitignored — `*.jks`, `key.properties`, `env/*.local.json` ignored ([signing.md](docs/signing.md))
- [x] only the permissions I use, iOS usage strings — INTERNET, CAMERA; `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`
- [x] https only, timeout on every request — `Uri.https`, 10 s in ApiClient

Build and test
- [x] release build with the production define — `--dart-define-from-file=env/prod.json`
- [x] --obfuscate + --split-debug-info, symbols archived — `releases/1.1.0+2/symbols/` (kept outside git)
- [ ] installed from the APK on a real phone — `docs/screenshot_about_release.png`
- [ ] first launch, offline launch, denied permission, rotate — on that phone
- [x] About shows the right version and host — `1.3.0 (9) · release · prod`, five hosts (checked on the phone)

## Quality

```
$ flutter analyze
No issues found!

$ dart format .
(no changes)

$ flutter test
00:03 +77: All tests passed!

$ bash tool/check_layers.sh
(prints nothing)
```
