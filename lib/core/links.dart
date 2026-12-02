import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// launchUrl says false when no app can open it; on Android it can also
// throw ACTIVITY_NOT_FOUND instead (found in Practice 12), both mean "no"
Future<bool> openLink(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

// OpenStreetMap needs no key and opens in any browser
Uri mapLink(double lat, double lon) => Uri(
  scheme: 'https',
  host: 'www.openstreetmap.org',
  queryParameters: {'mlat': '$lat', 'mlon': '$lon'},
  fragment: 'map=11/$lat/$lon',
);
