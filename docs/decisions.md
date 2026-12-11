# Decisions

Solo project — every decision is mine (Zhangirkhan Askarbek). Each line: what,
what I rejected, why.

1. **Open-Meteo for the catalogue**, not REST Countries — REST Countries moved to v5 with an API key; Open-Meteo is public, keyless, and its search runs on the server (`?name=`). *Zhangirkhan*
2. **MockAPI for trips**, not a local Mockoon — the same https URL works from the emulator, a real phone and the release build; Mockoon stays an option through the debug host switch. *Zhangirkhan*
3. **One `ApiClient` per host**, not one client with full URLs — `Uri.https(host, path)` everywhere, and each API can get its own timeout. *Zhangirkhan*
4. **Repositories behind `abstract interface class`, fakes in lib/**, not mocks generated in tests — the same fake runs the exam demo (`USE_FAKES=true`) and the tests. *Zhangirkhan*
5. **Search debounce in the model** (400 ms Timer), not in the TextField — testable with fake_async, and the screen stays dumb. *Zhangirkhan*
6. **Ignore stale answers with a request counter**, not cancellation — http can't cancel a request; the newest search wins, an older answer is dropped. *Zhangirkhan*
7. **Cache per search query in Documents**, not one "last list" in Temporary — the OS may wipe Temporary; per-query means offline search for "tok" shows Tokyo, not the last thing typed. *Zhangirkhan*
8. **Trips have no offline cache**, an honest offline view instead — they are my own data being edited; showing an old copy invites edits that can't be saved. *Zhangirkhan*
9. **The list takes the server's answer after save/delete**, not my draft — MockAPI assigns the id; the list never shows something the server didn't accept. *Zhangirkhan*
10. **401 → `onUnauthorized` callback on ApiClient wired in main.dart**, not a check in every model — one place; models stay unaware of auth. *Zhangirkhan*
11. **Filter and sort as getters on TripsModel**, not in build() — testable, and `items` (the server data) is never mutated. *Zhangirkhan*
12. **Badge count with `select`**, not `watch` — the badge rebuilds only when the count changes, not on every filter tap. *Zhangirkhan*
13. **Forecast Future stored in State (initState)**, not created in build — a rebuild must not refetch the weather. *Zhangirkhan*
14. **Dates without time of day** (`DateTime(y, m, d)`), not `now + 7 days` — the first real POST to MockAPI stored `19:34:01` as the time of a field that means a calendar day. *Zhangirkhan*
15. **Filter and sort the city search on my side** (towns only, name starts with the query, 5 000+ people first, biggest first), not show the API's raw list — Open-Meteo matches alternative names and returns airports and mountains; a traveller typing "istan" means Istanbul. If only small places match, they are shown rather than nothing. *Zhangirkhan*
16. **City photos from the Wikipedia page summary** (`Name, Region` → `Name, Country` → `Name`), not Unsplash/Pexels — no key, no account, and the region picks Moscow, Idaho rather than the Russian one; the flag stays as the fallback, so a missing photo is never an error screen. *Zhangirkhan*
17. **The token only goes to my own server** (`sendToken: true` on one ApiClient), not to every host — Open-Meteo and Wikipedia don't need it, and a header sent to a third party is a leak. *Zhangirkhan*
18. **Remember the last trip filter by itself**, not a "default filter" setting — the chips are already on the tab, nobody goes to Profile to pick one; TripsModel only calls `onFilterChanged`, main.dart writes prefs, so the model still doesn't know about storage. *Zhangirkhan*
19. **°F asked from the API** (`temperature_unit`), not converted in the app — one source of truth for the numbers and the unit label. *Zhangirkhan*
20. **Checklist and expenses inside the trip** (JSON arrays on MockAPI), not separate resources — MockAPI keeps nested arrays; one PUT saves the trip with them, no joins, old trips simply read as empty lists. *Zhangirkhan*
21. **Optimistic update with rollback for ticks and expenses**, not waiting for the server like the form does — a checkbox that waits 300 ms feels broken; if the PUT fails the old trip comes back and a SnackBar says so. A counter drops answers to older saves. *Zhangirkhan*
22. **Rates from open.er-api.com** (base KZT), not Frankfurter — the ECB list has no tenge. *Zhangirkhan*
