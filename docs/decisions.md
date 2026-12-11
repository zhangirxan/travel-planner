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
