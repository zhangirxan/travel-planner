# Travel planner — a Flutter REST client

Find a city, see its weather for the next days, and keep the trips you plan — for a
student planning a trip home or abroad.

| ![search](docs/screenshots/list.png) | ![city](docs/screenshots/detail.png) | ![my trips](docs/screenshots/trips.png) | ![offline](docs/screenshots/offline.png) |
|---|---|---|---|
| search on the API | city: weather + my trips here | my trips (MockAPI) | offline: the saved search |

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

Release APK (arm64): see **Releases** → v1.0.0 — install on any Android phone.

## Architecture (five lines)
- `features/<name>/` — model, repository (interface + Http + Fake), ChangeNotifier, screens, per feature: destinations, trips, auth, settings
- `core/api/` — ApiClient: `Uri.https`, 10 s timeout, status before body, sealed `ApiException` (5 kinds), 401 → login
- repositories behind interfaces; fakes for tests and demo mode; `main.dart` is the only composition root
- storage: shared_preferences (settings), secure storage (token), files in Documents (search cache, photo)
- `flutter test`: 49 tests — models, MockClient error mapping, timeout, cache, debounce, join, validators, widget tests, auth gate

## APIs
- City search: Open-Meteo geocoding `GET /v1/search?name=` — public, no key
- Weather: Open-Meteo forecast — nested `current` and `daily`
- My trips: MockAPI `/trips` — GET, POST (201), PUT, DELETE; base URL in TEAM.md

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything (solo) | Zhangirkhan Askarbek | — |

Details: [TEAM.md](TEAM.md) · Proposal: [PROPOSAL.md](PROPOSAL.md) · Changes: [CHANGELOG.md](CHANGELOG.md)

## Decisions

Fourteen one-line decisions with what was rejected: [docs/decisions.md](docs/decisions.md).
Package verdicts: [docs/packages.md](docs/packages.md). A planted crash read line by line: [docs/trace.md](docs/trace.md).

## Quality

```
$ flutter analyze
No issues found!

$ dart format .
(no changes)

$ flutter test
00:03 +49: All tests passed!

$ bash tool/check_layers.sh
(prints nothing)
```
