# Proposal — Travel planner

**The user and the sentence.** A student planning a trip home or abroad finds a city,
sees its weather for the next days, and keeps the trips they plan — dates, budget,
status, notes and a rating after.

**Features** (folders under `lib/features/`, one owner — solo)
- `destinations` — city search against the API, cache, weather forecast
- `trips` — my trips: create, edit, delete, filter, duplicate
- `auth` + `settings` — login with a token, dark mode, default filter, profile photo, about

**Screens** (7+)
login · explore (search: loading/error/empty/data, stale banner) · city detail
(weather, my trips here, map link) · my trips (four states, filter chips, swipe to
delete) · trip detail (trip + weather of its city) · trip form (create/edit) ·
profile/settings · profile photo · about

**Data**
- Catalogue: Open-Meteo geocoding `GET /v1/search?name=` (public, no key). `Destination(id, name, latitude, longitude, country?, countryCode?, region?, population?, timezone?)` — population/region missing for small places; "results" missing when nothing matches. Weather: Open-Meteo forecast, nested `current {…}` and `daily {time[], min[], max[]}`.
- Collection: MockAPI `/trips` with GET/POST/PUT/DELETE. `Trip(id, cityId, cityName, country, countryCode, latitude, longitude, startDate, endDate, budget, notes?, rating?, status)`.

**Storage and device**
token → secure storage; dark mode, default filter, avatar path → prefs; search
cache and avatar file → Documents; camera for the profile photo.

**Split** — solo, all areas mine (TEAM.md).

**Risks**
1. MockAPI free tier limits or downtime → the app runs end to end with `USE_FAKES=true`; the exam demo uses that.
2. Open-Meteo changes or rate-limits → the search cache keeps the last answers per query offline; fakes cover every screen.
