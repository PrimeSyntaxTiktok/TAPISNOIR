/// Fait tourner l'arbitre d'un salon à l'écart de l'affichage : les bots Expert ne le ralentissent jamais.
library;

import 'dart:async';

import 'config.dart';
import 'host_io.dart' if (dart.library.js_interop) 'host_web.dart';

class HostIsolate {
  HostIsolate._();

  late final HostThread _thread;
  void Function(String to, String channel, Map<String, dynamic> payload)? onSend;
  void Function(Map<String, dynamic> snapshot)? onSnapshot;

  static Future<HostIsolate> spawn({
    required String hostId,
    required String code,
    required RulesConfig config,
    bool isPublic = false,
    bool ranked = false,
    bool snapshots = false,
    Map<dynamic, dynamic>? restore,
  }) async {
    final h = HostIsolate._();
    final early = <List<dynamic>>[];
    var bound = false;
    h._thread = await HostThread.start([hostId, code, config.toJson(), isPublic, ranked, snapshots, restore], (m) => bound ? h._dispatch(m) : early.add(m));
    bound = true;
    for (final m in early) {
      scheduleMicrotask(() => h._dispatch(m));
    }
    return h;
  }

  void _dispatch(List<dynamic> m) {
    if (m[0] == 's') {
      onSend?.call(m[1] as String, m[2] as String, (m[3] as Map).cast<String, dynamic>());
    } else {
      onSnapshot?.call((m[1] as Map).cast<String, dynamic>());
    }
  }

  void receive(String from, Map<dynamic, dynamic> msg) => _thread.send(['r', from, msg]);
  void setConnected(String id, bool on) => _thread.send(['c', id, on]);
  void announce() => _thread.send(['a']);
  void close() => _thread.close();
}
