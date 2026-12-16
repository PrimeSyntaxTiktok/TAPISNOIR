library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Worker compilé depuis `web/host.dart`. Ses minuteries continuent quand l'onglet est en arrière-plan.
class HostThread {
  HostThread._(this._worker);
  final web.Worker _worker;

  static Future<HostThread> start(List<dynamic> args, void Function(List<dynamic>) onMessage) {
    final w = web.Worker('host.js'.toJS), ready = Completer<HostThread>();
    w
      ..onmessage = ((web.MessageEvent e) {
        final m = jsonDecode((e.data! as JSString).toDart) as List;
        if (m[0] == 'ready') {
          ready.complete(HostThread._(w));
        } else {
          onMessage(m);
        }
      }).toJS
      ..onerror = ((web.Event _) {
        if (!ready.isCompleted) ready.completeError(StateError('host.js'));
      }).toJS
      ..postMessage(jsonEncode(args).toJS);
    return ready.future;
  }

  void send(List<dynamic> m) => _worker.postMessage(jsonEncode(m).toJS);
  void close() => _worker.terminate();
}
