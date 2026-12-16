/// Arbitre de salon dans un worker. Compilé en `host.js` par `scripts/build_web.py`.
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:chaos_engine/src/host_core.dart';
import 'package:web/web.dart' as web;

@JS('self')
external web.DedicatedWorkerGlobalScope get _self;

void main() {
  void out(List<dynamic> m) => _self.postMessage(jsonEncode(m).toJS);
  HostCore? core;
  _self.onmessage = ((web.MessageEvent e) {
    final m = jsonDecode((e.data! as JSString).toDart) as List;
    if (core != null) return core!.handle(m);
    core = HostCore(m, out);
    out(['ready']);
  }).toJS;
}
