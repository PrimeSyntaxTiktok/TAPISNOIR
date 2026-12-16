/// Réseau natif (Android, PC, tests).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Le navigateur limite à six les connexions simultanées : il passe tout par un seul WebSocket.
const bool sharedSocket = false;

final HttpClient _http = HttpClient()
  ..connectionTimeout = const Duration(seconds: 10)
  ..idleTimeout = const Duration(seconds: 45);

Future<(int, String)> httpSend(String method, Uri uri, String? json, Map<String, String>? headers) async {
  final rq = await _http.openUrl(method, uri).timeout(const Duration(seconds: 12));
  headers?.forEach(rq.headers.set);
  if (json != null) {
    rq.headers.contentType = ContentType.json;
    rq.add(utf8.encode(json));
  }
  final rs = await rq.close().timeout(const Duration(seconds: 15));
  return (rs.statusCode, await utf8.decodeStream(rs).timeout(const Duration(seconds: 20)));
}

/// Flux d'événements d'un abonnement.
class EventFeed {
  final HttpClient _client = HttpClient()..connectionTimeout = const Duration(seconds: 10);

  Future<(int, Stream<String>)> open(Uri uri) async {
    final rq = await _client.getUrl(uri);
    rq.headers.set('Accept', 'text/event-stream');
    final rs = await rq.close();
    // Firebase envoie un « keep-alive » toutes les 30 s : au-delà, la connexion est morte.
    return (rs.statusCode, rs.timeout(const Duration(seconds: 45)).transform(utf8.decoder).transform(const LineSplitter()));
  }

  void close() => _client.close(force: true);
}

class Wire {
  Wire._(this._ws);
  final WebSocket _ws;

  static Future<Wire> connect(String url) async => Wire._(await WebSocket.connect(url).timeout(const Duration(seconds: 10)));

  Stream<String> get messages => _ws.cast<String>();
  void send(String s) => _ws.add(s);
  void close() => unawaited(_ws.close());
}
