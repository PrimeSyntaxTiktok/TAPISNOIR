/// Dames, Reversi, Morpion, Bataille navale et Yams.
library;

import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

GameEngine start(GameMode m, {int seed = 1, int? seats}) {
  final c = RulesConfig.preset(m, seats: seats);
  return GameEngine.start(c, [for (var i = 0; i < c.seats; i++) 'p$i'], Random(seed), 0);
}

String? act(GameEngine e, int p, Map<String, dynamic> a) => e.apply('p$p', a, 0);

GameView view(GameEngine e, int p) => GameView.fromJson(jsonDecode(jsonEncode(e.state.viewFor('p$p', 0))) as Map);

List<List<int>> empty(int n) => [for (var r = 0; r < n; r++) List.filled(n, 0)];

int sq(int r, int c) => r * damesN + c;

void main() {
  group('Dames', () {
    test('départ : vingt pions chacun sur les cases foncées', () {
      final b = damesStart();
      expect(b.expand((r) => r).where((x) => x == 1).length, 20);
      expect(b.expand((r) => r).where((x) => x == 2).length, 20);
      expect(damesMoves(b, 0).length, 9);
      expect(damesMoves(b, 0).every((m) => m.taken.isEmpty), isTrue);
    });

    test('la prise est obligatoire, et la rafle la plus longue l’emporte', () {
      final b = empty(damesN);
      b[6][1] = 1;
      b[5][2] = 2;
      b[3][4] = 2;
      b[6][7] = 1;
      b[5][8] = 2;
      final l = damesMoves(b, 0);
      expect(l.length, 1);
      expect(l.single.path, [sq(6, 1), sq(4, 3), sq(2, 5)]);
      expect(l.single.taken.length, 2);
    });

    test('le pion prend aussi en arrière, la dame vole', () {
      final b = empty(damesN);
      b[4][4] = 1;
      b[5][5] = 2;
      expect(damesMoves(b, 0).single.path, [sq(4, 4), sq(6, 6)]);
      final k = empty(damesN);
      k[9][0] = 3;
      expect(damesMoves(k, 0).length, 9);
      k[5][4] = 2;
      final caps = damesMoves(k, 0);
      expect(caps.every((m) => m.taken.single == sq(5, 4)), isTrue);
      expect(caps.length, 5);
    });

    test('un pion qui arrive au bout devient dame', () {
      final b = empty(damesN);
      b[1][2] = 1;
      damesApply(b, (path: [sq(1, 2), sq(0, 1)], taken: const []));
      expect(b[0][1], 3);
    });

    test('coup refusé hors des coups permis, puis fin quand l’adversaire ne peut plus jouer', () {
      final e = start(GameMode.dames), s = e.state, p = s.current;
      expect(act(e, p, {'a': 'move', 'path': [0, 11]}), 'badMove');
      s.horses = empty(damesN);
      s.horses[p == 0 ? 6 : 3][3] = p + 1;
      s.horses[p == 0 ? 5 : 4][4] = 2 - p;
      final m = damesMoves(s.horses, p).single;
      expect(act(e, p, {'a': 'move', 'path': m.path}), isNull);
      expect(s.players[p].rank, 1);
      expect(s.phase, Phase.gameEnd);
    });
  });

  group('Reversi', () {
    test('quatre coups au départ, et les pions encadrés se retournent', () {
      final b = reversiStart();
      expect(reversiMoves(b, 1).length, 4);
      expect(reversiFlips(b, 2, 3, 1), [3 * reversiN + 3]);
      final e = start(GameMode.reversi), s = e.state, p = s.current;
      expect(act(e, p, {'a': 'drop', 'k': 0}), 'badMove');
      expect(act(e, p, {'a': 'drop', 'k': reversiMoves(s.horses, p + 1).first}), isNull);
      expect(reversiCount(s.horses, p + 1), 4);
      expect(s.current, 1 - p);
    });

    test('sans coup possible on passe, et plus personne : on compte', () {
      final e = start(GameMode.reversi), s = e.state, p = s.current;
      s.horses = empty(reversiN);
      s.horses[0][0] = p + 1;
      s.horses[0][1] = 2 - p;
      s.horses[5][5] = 2 - p;
      expect(act(e, p, {'a': 'drop', 'k': 2}), isNull);
      expect(s.phase, Phase.gameEnd);
      expect(s.players[p].rank, 1);
    });
  });

  group('Morpion', () {
    test('cinq alignés gagnent la manche', () {
      final e = start(GameMode.morpion), s = e.state, a = s.current, b = 1 - a;
      for (var i = 0; i < 4; i++) {
        expect(act(e, a, {'a': 'drop', 'k': 7 * morpionN + i}), isNull);
        expect(act(e, b, {'a': 'drop', 'k': 9 * morpionN + i}), isNull);
      }
      expect(act(e, a, {'a': 'drop', 'k': 7 * morpionN}), 'taken');
      expect(act(e, a, {'a': 'drop', 'k': 7 * morpionN + 4}), isNull);
      expect(s.players[a].rank, 1);
      expect(s.info['ln4'], 7 * morpionN + 4);
    });

    test('le bot gagne s’il peut, sinon il bloque quatre', () {
      final e = start(GameMode.morpion), s = e.state, me = s.current;
      for (var i = 0; i < 4; i++) {
        s.horses[3][3 + i] = 2 - me;
      }
      expect(BotBrain(BotLevel.hard, Random(1)).decide(view(e, me))!['k'], anyOf(3 * morpionN + 2, 3 * morpionN + 7));
      for (var i = 0; i < 4; i++) {
        s.horses[10][3 + i] = me + 1;
      }
      expect(BotBrain(BotLevel.hard, Random(1)).decide(view(e, me))!['k'], anyOf(10 * morpionN + 2, 10 * morpionN + 7));
    });
  });

  group('Bataille navale', () {
    test('flottes de 17 cases, navires qui ne se touchent pas', () {
      for (var seed = 0; seed < 50; seed++) {
        final b = navalePlace(Random(seed));
        expect(b.where((x) => x > 0).length, 17);
        for (var k = 0; k < b.length; k++) {
          if (b[k] == 0) continue;
          for (final (dr, dc) in const [(1, 1), (1, -1)]) {
            final r = k ~/ navaleN + dr, c = k % navaleN + dc;
            if (r < navaleN && c >= 0 && c < navaleN) expect(b[r * navaleN + c] == 0 || b[r * navaleN + c] == b[k], isTrue);
          }
        }
      }
    });

    test('la flotte adverse reste cachée, touché on rejoue, à l’eau on passe la main', () {
      final e = start(GameMode.navale), s = e.state, p = s.current;
      final v = view(e, p);
      expect(v.horses[p], s.horses[p]);
      expect(v.horses[1 - p].every((x) => x == 0), isTrue);
      final ship = s.horses[1 - p].indexWhere((x) => x > 0), water = s.horses[1 - p].indexOf(0);
      expect(act(e, p, {'a': 'fire', 'k': ship}), isNull);
      expect(s.current, p);
      expect(view(e, p).horses[1 - p][ship], 20);
      expect(act(e, p, {'a': 'fire', 'k': ship}), 'taken');
      expect(act(e, p, {'a': 'fire', 'k': water}), isNull);
      expect(s.current, 1 - p);
    });

    test('couler toute la flotte gagne', () {
      final e = start(GameMode.navale), s = e.state, p = s.current;
      for (var k = 0; k < 100; k++) {
        if (s.horses[1 - p][k] > 0) expect(act(e, p, {'a': 'fire', 'k': k}), isNull);
      }
      expect(s.players[p].stats['sunk'], 5);
      expect(s.players[p].rank, 1);
      expect(view(e, 1 - p).horses[p], s.horses[p]);
    });
  });

  group('Yams', () {
    test('les cases se comptent comme à la table', () {
      expect(yamsScore([3, 3, 3, 5, 5], 2), 9);
      expect(yamsScore([3, 3, 3, 5, 5], 6), 9);
      expect(yamsScore([3, 3, 3, 5, 5], 8), 25);
      expect(yamsScore([3, 3, 3, 3, 5], 7), 12);
      expect(yamsScore([1, 2, 3, 4, 6], 9), 30);
      expect(yamsScore([2, 3, 4, 5, 6], 10), 40);
      expect(yamsScore([6, 6, 6, 6, 6], 11), 50);
      expect(yamsScore([6, 6, 6, 6, 6], 12), 30);
      expect(yamsTotal([3, 6, 9, 12, 15, 18, 0, 0, 0, 0, 0, 0, 0]), 63 + 35);
    });

    test('trois lancers au plus, on garde des dés, puis on marque', () {
      final e = start(GameMode.yams), s = e.state, p = s.current;
      expect(act(e, p, {'a': 'score', 'k': 0}), 'mustRoll');
      expect(act(e, p, {'a': 'roll', 'h': 0}), isNull);
      final kept = s.info['d0'];
      expect(act(e, p, {'a': 'roll', 'h': 1}), isNull);
      expect(s.info['d0'], kept);
      expect(act(e, p, {'a': 'roll', 'h': 1}), isNull);
      expect(act(e, p, {'a': 'roll', 'h': 0}), 'noRollLeft');
      expect(act(e, p, {'a': 'score', 'k': 12}), isNull);
      expect(s.horses[p][12], greaterThan(4));
      expect(s.current, (p + 1) % s.players.length);
      expect(s.info['rl'], 0);
    });
  });
}
