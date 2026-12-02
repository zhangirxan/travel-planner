# A planted crash, read in thirty seconds

Planted: a fake repository whose server sends `"budget": "150000"` — a string where
the contract says a number. `TripsModel.load()` ran against it:

```
type 'String' is not a subtype of type 'num' in type cast          <- the message
#0      new Trip.fromJson (package:travel_planner/features/trips/trip.dart:82:29)   <- first own frame, line 82, column 29
#1      _Broken.getAll (file:///.../test/probe_test.dart:12:18)
<asynchronous suspension>
#2      TripsModel.load (package:travel_planner/features/trips/trips_model.dart:49:15)   <- the path ends in the model
<asynchronous suspension>
#3      main.<anonymous closure> (file:///.../test/probe_test.dart:19:7)
<asynchronous suspension>
```

- **Message:** a String arrived where the code said `as num`.
- **First own frame:** `trip.dart:82:29` is `(json['budget'] as num).toDouble()`.
- **Path:** Trip.fromJson ← the repository's getAll ← TripsModel.load; each
  `<asynchronous suspension>` is an await between them.
- **The data:** field `budget` of trip `1`.

TripsModel catches only `ApiException`, so a TypeError goes straight through it —
in the app that is a crash, not an error screen.

#0 is the right place for the exception (the cast is the claim that broke) and the
wrong place for the fix: the model is correct, the server broke the contract. The
real `HttpTripRepository` wraps every fromJson in `_parse`, TypeError →
`BadResponseException('trips: ...')`, so the screen shows the generic error and
`ApiErrorView` logs the field. The fake used here skips `_parse` on purpose to show
the raw crash.

Tests that cover it: `trip_test.dart` — "cityId as a string throws";
`destination_repository_test.dart` — "broken JSON in a result -> BadResponseException".
