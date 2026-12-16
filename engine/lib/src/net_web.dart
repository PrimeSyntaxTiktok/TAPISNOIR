/// Réseau dans un navigateur.
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

const bool sharedSocket = true;

Future<(int, String)> httpSend(String method, Uri uri, String? json, Map<String, String>? headers) async {
  final h = web.Headers();
  headers?.forEach((k, v) => h.set(k, v));
  if (json != null) h.set('Content-Type', 'application/json');
  final rs = await web.window.fetch(uri.toString().toJS, web.RequestInit(method: method, headers: h, body: json?.toJS, signal: web.AbortSignal.timeout(20000))).toDart;
  return (rs.status, (await rs.text().toDart).toDart);
}

class EventFeed {
  Future<(int, Stream<String>)> open(Uri uri) => throw UnsupportedError('flux HTTP');
  void close() {}
}

class Wire {
  Wire._(this._ws, this._ctl);
  final web.WebSocket _ws;
  final StreamController<String> _ctl;

  static Future<Wire> connect(String url) {
    final ws = web.WebSocket(url), ctl = StreamController<String>(), ready = Completer<Wire>();
    void end(web.Event _) {
      if (!ready.isCompleted) ready.completeError(StateError('websocket'));
      if (!ctl.isClosed) unawaited(ctl.close());
    }

    ws
      ..onopen = ((web.Event _) {
        if (!ready.isCompleted) ready.complete(Wire._(ws, ctl));
      }).toJS
      ..onmessage = ((web.MessageEvent e) {
        if (!ctl.isClosed) ctl.add((e.data! as JSString).toDart);
      }).toJS
      ..onerror = end.toJS
      ..onclose = end.toJS;
    return ready.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        ws.close();
        throw TimeoutException('websocket');
      },
    );
  }

  Stream<String> get messages => _ctl.stream;
  void send(String s) {
    if (_ws.readyState != web.WebSocket.OPEN) throw StateError('websocket');
    _ws.send(s.toJS);
  }

  void close() {
    _ws.close();
    if (!_ctl.isClosed) unawaited(_ctl.close());
  }
}
