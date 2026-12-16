/// Arbitre piloté par messages, commun à l'isolat (Android, PC) et au worker (navigateur).
library;

import 'dart:async';

import 'config.dart';
import 'room.dart';

class HostCore {
  HostCore(List<dynamic> a, void Function(List<dynamic> m) out) {
    int clock() => DateTime.now().millisecondsSinceEpoch;
    void send(String to, String ch, Map<String, dynamic> p) => out(['s', to, ch, p]);
    _host = a[6] != null
        ? RoomHost.restore(a[6] as Map, hostId: a[0] as String, send: send, clock: clock)
        : RoomHost(hostId: a[0] as String, code: a[1] as String, config: RulesConfig.fromJson(a[2] as Map), isPublic: a[3] as bool, ranked: a[4] as bool, send: send, clock: clock);
    if (a[5] as bool) _host.onChange = () => out(['p', _host.snapshot()]);
    Timer.periodic(const Duration(milliseconds: 120), (_) => _host.tick());
  }

  late final RoomHost _host;

  void handle(List<dynamic> m) {
    switch (m[0]) {
      case 'r':
        _host.receive(m[1] as String, m[2] as Map);
      case 'c':
        _host.setConnected(m[1] as String, m[2] as bool);
      case 'a':
        _host.announce();
    }
  }
}
