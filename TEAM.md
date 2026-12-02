# Team

**Solo** — Lab 2 and the final project are allowed solo (instructor's announcement in
the course chat). The pair rules (PR reviews by a partner, 35 % each in shortlog) do
not apply; everything below has one owner.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `features/destinations/` (catalogue: search, cache, weather) | Zhangirkhan Askarbek | — |
| `features/trips/` (collection: CRUD, form, join) | Zhangirkhan Askarbek | — |
| `features/auth/` (login, token, 401 gate) | Zhangirkhan Askarbek | — |
| `features/settings/`, `features/home/` (prefs, photo, about) | Zhangirkhan Askarbek | — |
| `core/api`, `core/storage`, `core/widgets` | Zhangirkhan Askarbek | — |
| `test/` | Zhangirkhan Askarbek | — |
| release (signing, env, icons) | Zhangirkhan Askarbek | — |

## Backend

| Resource | Service | Base URL |
|---|---|---|
| Catalogue — city search | Open-Meteo geocoding (public) | `https://geocoding-api.open-meteo.com/v1` |
| Catalogue — weather | Open-Meteo forecast (public) | `https://api.open-meteo.com/v1` |
| Collection — trips (CRUD) | MockAPI.io | `https://6b106eacc997849d0c51c918.mockapi.io/trips` |

## Workflow

One branch `main`, a commit per change with a message that names it. Before every
commit: `flutter analyze`, `flutter test`, `tool/check_layers.sh`.

## Contributions

```
git shortlog -sn   (pasted on the day of the defence)
```

## Decisions

See [docs/decisions.md](docs/decisions.md).
