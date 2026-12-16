import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

/// Salon en mémoire avec une horloge simulée.
class Lab {
  Lab({RulesConfig config = const RulesConfig(), bool ranked = false, int seed = 1}) {
    host = RoomHost(
      hostId: 'h',
      code: 'ABCDEF',
      config: config,
      ranked: ranked,
      send: send,
      clock: () => now,
      rng: Random(seed),
    );
  }
  int now = 1000000, _id = 0;
  late RoomHost host;
  final Map<String, Map<String, Map<String, dynamic>>> box = {};

  void send(String to, String ch, Map<String, dynamic> p) =>
      (box[to] ??= {})[ch] = jsonDecode(jsonEncode(p)) as Map<String, dynamic>;
  void hello(String id, {int v = protocolVersion}) => host.receive(id, {'t': 'hello', 'v': v, 'n': 'Nom-$id'});
  void msg(String id, Map<String, dynamic> m) => host.receive(id, {...m, 'id': 'm${_id++}'});
  String? err(String id) => box[id]?['err']?['code'] as String?;
  GameView view(String id) => GameView.fromJson(box[id]!['game']!['v'] as Map);
  void run(int ms) {
    for (var t = 0; t < ms; t += 120) {
      now += 120;
      host.tick();
    }
  }

  void finish() {
    for (var i = 0; i < 400 && host.status != RoomStatus.finished; i++) {
      run(10000);
    }
    expect(host.status, RoomStatus.finished);
  }
}

void main() {
  test('création, arrivée, salon complet, version et bannissement', () {
    final l = Lab(config: const RulesConfig(seats: 2, spectators: false))..hello('h');
    l.hello('a', v: 99);
    expect(l.err('a'), 'version');
    l
      ..hello('a')
      ..hello('b');
    expect(l.err('b'), 'full');
    l.msg('a', {'t': 'start'});
    expect(l.err('a'), 'hostOnly');
    l.msg('h', {'t': 'kick', 'who': 'a'});
    expect(l.box['a']!['bye']!['why'], 'kicked');
    l.hello('a');
    expect(l.err('a'), 'banned');
  });

  test('action dupliquée, falsifiée ou hors tour : refusée sans effet', () {
    final l = Lab(config: const RulesConfig(allowBots: false))
      ..hello('h')
      ..hello('a')
      ..msg('h', {'t': 'start'});
    final s = l.host.engine!.state;
    final cur = s.players[s.current].id, other = cur == 'h' ? 'a' : 'h';
    l.msg(other, {
      't': 'act',
      'a': {
        'a': 'play',
        'c': [l.view(other).hand.first.code],
      },
    });
    expect(l.err(other), 'notYourTurn');
    l.msg(cur, {
      't': 'act',
      'a': {
        'a': 'play',
        'c': [s.players.firstWhere((p) => p.id == other).hand.first.code],
      },
    });
    expect(l.err(cur), 'notInHand');
    final c = l.view(cur).hand.firstWhere((x) => !x.isPower);
    final m = {
      't': 'act',
      'id': 'same',
      'a': {
        'a': 'play',
        'c': [c.code],
        'call': true,
      },
    };
    l.host.receive(cur, m);
    final v = s.version;
    l.host.receive(cur, m);
    expect(s.version, v);
    l.host.receive(cur, {'t': 'act', 'a': 42});
    expect(l.err(cur), 'malformed');
  });

  test('aucun message ne révèle la main d’un autre joueur', () {
    final l = Lab(config: const RulesConfig(allowBots: false, seats: 2))
      ..hello('h')
      ..hello('a')
      ..hello('spec')
      ..msg('h', {'t': 'start'});
    final s = l.host.engine!.state;
    for (final viewer in ['h', 'a', 'spec']) {
      final text = jsonEncode(l.box[viewer]);
      for (final p in s.players.where((p) => p.id != viewer)) {
        for (final c in p.hand) {
          expect(text.contains('"${c.code}"'), isFalse, reason: '$viewer voit ${c.code}');
        }
      }
    }
  });

  test('déconnexion : un bot prend le relais, le joueur reprend sa place', () {
    final l = Lab(config: const RulesConfig(allowBots: false))
      ..hello('h')
      ..hello('a')
      ..msg('h', {'t': 'start'});
    l.host.setConnected('a', false);
    l.run(11000);
    expect(l.host.member('a')!.auto, isFalse);
    l.run(2000);
    expect(l.host.member('a')!.auto, isTrue);
    l.hello('a');
    expect(l.host.member('a')!.auto, isFalse);
    expect(l.host.member('a')!.connected, isTrue);
    expect(l.box['a']!['game'], isNotNull);
  });

  test('une partie complète avec bots et un joueur absent se termine', () {
    final l = Lab(config: const RulesConfig(rounds: 2, turnSeconds: 10))
      ..hello('h')
      ..msg('h', {'t': 'start'})
      ..finish();
    final o = l.box['h']!['game']!['over'] as Map;
    expect((o['order'] as List).toSet().length, 4);
  });

  test('tous les modes se terminent dans un salon', () {
    for (final m in GameMode.values) {
      Lab(config: RulesConfig.preset(m, rounds: 1), seed: m.index)
        ..hello('h')
        ..msg('h', {'t': 'start'})
        ..finish();
    }
  });

  test('reprise par un nouvel hôte depuis la sauvegarde', () {
    final l = Lab(config: const RulesConfig(rounds: 1))
      ..hello('h')
      ..hello('a')
      ..msg('h', {'t': 'start'});
    l.run(4000);
    final snap = jsonDecode(jsonEncode(l.host.snapshot())) as Map;
    final before = jsonEncode(GameCard.codes(l.host.engine!.state.allCards));
    l.now += 25000;
    l.host = RoomHost.restore(snap, hostId: 'a', send: l.send, clock: () => l.now, rng: Random(3))..announce();
    expect(jsonEncode(GameCard.codes(l.host.engine!.state.allCards)), before);
    expect(l.box['h']!['lobby']!['host'], 'a');
    l.finish();
  });

  test('l’hôte quitte : le rôle est transmis', () {
    final l = Lab()
      ..hello('h')
      ..hello('a')
      ..msg('h', {'t': 'leave'});
    expect(l.host.hostId, 'a');
  });

  test('discussion : filtre, longueur et anti-spam', () {
    final l = Lab()..hello('h');
    List<dynamic> lines() => l.box['h']!['chat']!['l'] as List;
    l.msg('h', {'t': 'chat', 'm': 'espèce de connard !'});
    expect((lines().last as Map)['m'], 'espèce de ••••••• !');
    l.msg('h', {'t': 'chat', 'm': 'x' * 500});
    expect(((lines().last as Map)['m'] as String).length, 160);
    for (var i = 0; i < 4; i++) {
      l.msg('h', {'t': 'chat', 'm': 'ok'});
    }
    expect(l.err('h'), 'slowDown');
  });

  test('configuration invalide refusée, partie classée chiffrée', () {
    final l = Lab(ranked: true, config: const RulesConfig(rounds: 1, allowBots: false))
      ..hello('h')
      ..hello('a');
    l.msg('h', {'t': 'cfg', 'cfg': const RulesConfig(handSize: 15, seats: 8).toJson()});
    expect(l.err('h'), 'config.deckTooSmall');
    l
      ..msg('h', {'t': 'start'})
      ..finish();
    final d = (l.box['h']!['game']!['over'] as Map)['deltas'] as List;
    expect(d.where((x) => (x as int) > 0).length, 1);
  });
}
