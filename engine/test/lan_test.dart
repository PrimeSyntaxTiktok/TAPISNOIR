@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

Future<void> until(bool Function() ok, {int seconds = 15, String why = ''}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('délai dépassé : $why');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('partie Wi-Fi : hébergement, invité, coupure, reconnexion et usurpation refusée', () async {
    final host = await HostIsolate.spawn(
      hostId: 'host',
      code: 'LANLAN',
      config: const RulesConfig(rounds: 1, turnSeconds: 5),
    );
    final server = await LanServer.start(host, port: 0, announce: false);
    final local = LocalLink('host', (m) => host.receive('host', m));
    host.onSend = (to, ch, p) => to == 'host' ? local.push(ch, p) : server.deliver(to, ch, p);
    final me = RoomClient(local, const PlayerCard(name: 'Hôte'));
    await until(() => me.joined, why: 'hôte');
    final link = LanLink('127.0.0.1:${server.port}');
    final guest = RoomClient(link, const PlayerCard(name: 'Invité'));
    await until(() => guest.joined && me.members.length == 2, why: 'invité');

    final thief = LanLink('127.0.0.1:${server.port}', id: link.myId, key: 'x' * 24);
    final statuses = <LinkStatus>[];
    thief.status.listen(statuses.add);
    await until(() => statuses.contains(LinkStatus.reconnecting), why: 'usurpation');
    expect(statuses.contains(LinkStatus.online), isFalse);
    await thief.close();

    me.send({'t': 'start'});
    await until(() => guest.view != null, why: 'départ');
    expect(guest.view!.hand, isNotEmpty);
    var lost = false;
    me.onUpdate = () => lost |= !me.member(link.myId)!.connected;
    await link.drop();
    await until(() => lost, why: 'coupure vue');
    await until(() => me.member(link.myId)!.connected, why: 'retour');
    expect(guest.view!.me, greaterThanOrEqualTo(0));
    await guest.dispose();
    await me.dispose();
    await server.close();
    host.close();
  });
}
