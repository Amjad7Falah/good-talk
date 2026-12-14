import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Talks to `functions/server.py`, which holds the AI key (NFR-3). Without the
/// server, or when it can't answer, the app uses its prepared replies and the
/// voice of the device.
class AiServer {
  AiServer({http.Client? client, DateTime Function()? clock})
    : _client = client ?? http.Client(),
      _clock = clock ?? DateTime.now;

  static final address = Uri.parse('http://127.0.0.1:8787');

  /// After a failure, how long to go on without trying again. Otherwise every
  /// sentence would wait for a server that isn't there.
  static const pause = Duration(seconds: 30);

  final http.Client _client;
  final DateTime Function() _clock;
  final _resting = <String, DateTime>{};

  /// Returns null when there is no answer. It never throws.
  Future<Map<String, dynamic>?> post(
    String path,
    Map<String, dynamic> data, {
    required Duration timeout,
  }) async {
    if (_resting[path]?.isAfter(_clock()) ?? false) return null;
    try {
      final response = await _client
          .post(
            address.resolve(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(timeout);
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      }
      debugPrint('AI server: $path answered ${response.statusCode}');
      // 503: the service is down or its limit is reached. Anything else is about
      // this one sentence.
      if (response.statusCode == 503) rest(path);
    } on TimeoutException {
      // One slow answer says nothing about the next.
      debugPrint('AI server: $path was too slow');
    } on Object catch (error) {
      debugPrint('AI server: $path failed, ${error.runtimeType}');
      rest(path);
    }
    return null;
  }

  void rest(String path) => _resting[path] = _clock().add(pause);
}
