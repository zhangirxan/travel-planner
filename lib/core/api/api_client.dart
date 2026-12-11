import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// the only class that knows http exists. one instance per host
class ApiClient {
  ApiClient(
    this._store, {
    required this.host,
    this.basePath = '',
    this.timeout = const Duration(seconds: 10),
    this.sendToken = false,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final String basePath;
  final Duration timeout;
  // only my trips server gets the token, never Open-Meteo or Wikipedia
  final bool sendToken;

  // main.dart sets this: a 401 anywhere sends the user back to login
  void Function()? onUnauthorized;

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, '$basePath$path', query);

  // the token is added here, the repositories and the screens never see it
  Future<Map<String, String>> _headers({bool json = false}) async => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (sendToken)
      if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<dynamic> get(Uri uri) async {
    final headers = await _headers();
    final r = await _send('GET', uri, () => _client.get(uri, headers: headers));
    return _decode(r);
  }

  Future<dynamic> post(Uri uri, Object body) async {
    final headers = await _headers(json: true);
    final r = await _send(
      'POST',
      uri,
      () => _client.post(uri, headers: headers, body: jsonEncode(body)),
    );
    _expect(r, const {201});
    return _decode(r);
  }

  Future<dynamic> put(Uri uri, Object body) async {
    final headers = await _headers(json: true);
    final r = await _send(
      'PUT',
      uri,
      () => _client.put(uri, headers: headers, body: jsonEncode(body)),
    );
    _expect(r, const {200});
    return _decode(r);
  }

  Future<void> delete(Uri uri) async {
    final headers = await _headers();
    final r = await _send(
      'DELETE',
      uri,
      () => _client.delete(uri, headers: headers),
    );
    _expect(r, const {200, 204});
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Future<http.Response> Function() call,
  ) async {
    final sw = Stopwatch()..start();
    try {
      final r = await call().timeout(timeout);
      if (kDebugMode) {
        log(
          '$method ${uri.path} -> ${r.statusCode} in ${sw.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
      _check(r);
      return r;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      // DNS failure / connection closed comes wrapped like this on some devices
      throw const NoConnectionException();
    }
  }

  // status first, body after: a 404 body can still be valid JSON
  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
    if (s >= 400) {
      throw BadResponseException('${r.request?.url.path}: status $s');
    }
  }

  void _expect(http.Response r, Set<int> ok) {
    if (!ok.contains(r.statusCode)) {
      throw BadResponseException(
        '${r.request?.method} ${r.request?.url.path}: '
        'expected $ok, got ${r.statusCode}',
      );
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('${r.request?.url.path}: ${e.message}');
    }
  }
}
