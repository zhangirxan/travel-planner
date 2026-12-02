# Packages — one-sentence verdicts

Order: publisher, last release, platforms, pub points, dependencies, licence.
Checked on pub.dev in December 2026; `pubspec.lock` is committed.

## Runtime
- **http** 1.6.0 — verified publisher dart.dev, Nov 2025, all six platforms, 160 points, depends only on web/meta/async/http_parser, BSD-3; the only package that touches the wire, used in `core/api/` only.
- **provider** 6.1.5+1 — verified publisher dash-overflow.net (Remi Rousselet), Aug 2025, all six platforms, 150 points, depends on nested + collection, MIT; the course's state management, nothing heavier needed.
- **shared_preferences** 2.5.6 — flutter.dev, Oct 2026, six platforms, 160 points, its own platform packages, BSD-3; dark mode, default filter, avatar path.
- **flutter_secure_storage** 11.2.0 — steenbakker.dev (one maintainer, active), Sep 2026, six platforms, 160 points, its own platform packages + meta, BSD-3; only the token.
- **path_provider** 2.1.6 — flutter.dev, Jun 2026, five platforms (no web), 160 points, its own platform packages, BSD-3; Documents for the search cache and the avatar.
- **image_picker** 1.2.4 — flutter.dev, Oct 2026, six platforms, 160 points, its own platform packages, Apache-2.0/BSD-3; the profile photo.
- **permission_handler** 13.0.2 — baseflow.com (a company), Sep 2026, Android/iOS/Windows/web, 160 points, its own platform packages + meta, MIT; the camera permission flow. Needs compileSdk 37.
- **url_launcher** 6.3.3 — flutter.dev, Oct 2026, six platforms, 160 points, its own platform packages, BSD-3; the OpenStreetMap link.
- **package_info_plus** 10.2.2 — fluttercommunity.dev, Oct 2026, six platforms, 150 points, a few small deps (ffi, win32 for desktop), BSD-3; version and build number for About.

## Dev only
- **flutter_launcher_icons** 0.14.4 — fluttercommunity.dev, Jun 2025, generator (runs on my machine, not in the app), 150 points, MIT.
- **flutter_native_splash** 2.4.8 — jonhanson.net, May 2026, generator, 150 points, MIT; Android 12 splash.
- **fake_async** 1.3.3 — dart.dev, Jan 2025, 150 points, Apache-2.0; controls time in the debounce test.
- **shared_preferences_platform_interface** — flutter.dev; only for the in-memory prefs in widget tests.
