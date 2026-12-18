/// Les vrais jeux : +15, 8 américain, Président, Menteur, Bataille, Petits chevaux.
library;
import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

/// Table truquée : mains choisies, `a` joue, [top] est la carte retournée.
GameEngine rig(GameMode mode, List<String> hands, {String? top, Set<HouseRule>? house, List<String> draw = const [], bool call = false}) {
  final ids = [for (var i = 0; i < hands.length; i++) String.fromCharCode(97 + i)];
  final c = RulesConfig.preset(mode, seats: hands.length).copyWith(house: house, lastCardRule: call, rounds: 1);
  final e = GameEngine.start(c, ids, Random(4), 0), s = e.state, deck = buildDeck(c);
  GameCard take(String h) {
    final i = deck.indexWhere((c) => c.code.startsWith('$h.'));
    expect(i, greaterThanOrEqualTo(0), reason: 'carte $h indisponible');
    return deck.removeAt(i);
  }

  for (var i = 0; i < hands.length; i++) {
    s.players[i].hand = [for (final h in hands[i].split(' ').where((x) => x.isNotEmpty)) take(h)];
  }
  final next = [for (final d in draw) take(d)];
  s
    ..pile = top == null
        ? []
        : [
            [take(top)],
          ]
    ..asked = -1
    ..debt = 0
    ..debtValue = 0
    ..passed = {}
    ..drawnIds = {}
    ..lastPlayer = -1
    ..claim = 0
    ..dead = []
    ..discard = []
    ..phase = Phase.turn
    ..draw = [...deck, ...next.reversed]
    ..current = 0;
  e.takeEvents();
  return e;
}

String? play(GameEngine e, int p, String cards, {int? s, int? r, bool call = false}) => e.apply(e.state.players[p].id, {
  'a': 'play',
  'c': [for (final h in cards.split(' ')) e.state.players[p].hand.firstWhere((c) => c.code.startsWith('$h.')).code],
  's': ?s,
  'r': ?r,
  'call': call,
}, 0);

String? act(GameEngine e, int p, String a, [Map<String, dynamic> more = const {}]) => e.apply(e.state.players[p].id, {'a': a, ...more}, 0);
int n(GameEngine e, int p) => e.state.players[p].hand.length;
int rank(GameEngine e, int p) => e.state.players[p].rank;

const red = 0, blue = 1, green = 2, yellow = 3;

void main() {
  group('+15', () {
    test('paquet : 113 cartes, une seule +15, codes relus à l’identique', () {
      final d = buildDeck(RulesConfig.preset(GameMode.quinze));
      expect(d.length, 113);
      expect(d.map((c) => c.id).toSet().length, 113);
      int plus(int v) => d.where((c) => c.special == Special.plus && c.value == v).length;
      expect([plus(2), plus(4), plus(6), plus(8), plus(15)], [8, 4, 2, 2, 1]);
      expect(d.where((c) => c.black).length, 13);
      for (final c in d) {
        expect(GameCard.parse(c.code), c);
      }
    });

    test('même couleur, même chiffre, même symbole', () {
      final e = rig(GameMode.quinze, ['b3 g5 rX r9', 'b9 b1 y4', 'r1 r2'], top: 'r5');
      expect(play(e, 0, 'b3'), 'notPlayable');
      expect(play(e, 0, 'g5'), isNull);
      expect(e.state.current, 1);
    });

    test('jamais un +4 sur un +2, ni un +2 sur un +4 ; le même se cumule', () {
      var e = rig(GameMode.quinze, ['r+2 r1 r3', 'n+4 b+2 b1 b4', 'b5 b6 b7'], top: 'r5');
      expect(play(e, 0, 'r+2'), isNull);
      expect(e.state.debt, 2);
      expect(play(e, 1, 'n+4', s: blue), 'noMix');
      expect(play(e, 1, 'b1'), 'debt');
      expect(play(e, 1, 'b+2'), isNull);
      // Le troisième n'a pas de +2 : il pioche 4, puis peut encore jouer.
      expect(n(e, 2), 7);
      expect(e.state.current, 2);
      expect(e.state.debt, 0);
      expect(act(e, 2, 'draw'), 'alreadyDrew');
      expect(play(e, 2, 'b5'), isNull);
      expect(e.state.current, 0);

      e = rig(GameMode.quinze, ['n+4 r1 r3', 'r+2 n+4 b1 b4', 'b5 b6 b7'], top: 'r5');
      expect(play(e, 0, 'n+4', s: red), isNull);
      expect(play(e, 1, 'r+2'), 'noMix');
      expect(play(e, 1, 'n+4', s: green), isNull);
      expect(n(e, 2), 11);
    });

    test('plusieurs fois le même chiffre, toutes couleurs, d’un coup', () {
      final e = rig(GameMode.quinze, ['r7 b7 y7 g2 b3', 'b9 b1 y4', 'r1 r2'], top: 'g7');
      expect(play(e, 0, 'r7 b7 y7'), isNull);
      expect(n(e, 0), 2);
      expect(e.state.pile.last.last.suit, Suit.yellow);
      expect(e.state.current, 1);
      final f = rig(GameMode.quinze, ['b7 r7 g2', 'b9', 'r1'], top: 'r3');
      expect(play(f, 0, 'b7 r7'), isNull, reason: 'le rouge passe, il part en premier');
      expect(f.state.pile.last.map((c) => c.suit), [Suit.red, Suit.blue]);
      final g = rig(GameMode.quinze, ['b7 b2 g2', 'b9', 'r1'], top: 'r3');
      expect(play(g, 0, 'b7 b2'), 'sameNumber');
      expect(play(g, 0, 'b2 g2'), 'notPlayable');
      final h = rig(GameMode.huit, ['s7 h7 c2', 'd9', 'h9'], top: 'd7');
      expect(play(h, 0, 's7 h7'), 'oneCard');
    });

    test('après un +2 on peut jouer, après un +4 le tour est perdu', () {
      var e = rig(GameMode.quinze, ['r+2 r1', 'r4 b1', 'b5 b6'], top: 'r5');
      expect(play(e, 0, 'r+2'), isNull);
      expect(n(e, 1), 4);
      expect(e.state.current, 1);
      expect(play(e, 1, 'r4'), isNull);
      expect(e.state.current, 2);
      e = rig(GameMode.quinze, ['r+2 r1', 'g4 y1', 'b5 b6'], top: 'r5', draw: ['g8', 'b2']);
      expect(play(e, 0, 'r+2'), isNull);
      expect(n(e, 1), 4);
      expect(e.state.current, 2, reason: 'rien à jouer après le +2 : le tour passe');
      e = rig(GameMode.quinze, ['n+4 r1', 'r4 b1', 'b5 b6'], top: 'r5');
      expect(play(e, 0, 'n+4', s: red), isNull);
      expect(n(e, 1), 6);
      expect(e.state.current, 2);
    });

    test('+6, +8 et +15 ne se mélangent pas non plus', () {
      final e = rig(GameMode.quinze, ['n+6 r1 r3', 'n+8 n+15 n+6 b4', 'b5 b6'], top: 'r5');
      expect(play(e, 0, 'n+6', s: red), isNull);
      expect(play(e, 1, 'n+8', s: red), 'noMix');
      expect(play(e, 1, 'n+15', s: red), 'noMix');
      expect(act(e, 1, 'draw'), isNull);
      expect(n(e, 1), 10);
      expect(e.state.current, 2);
    });

    test('+15 : quinze cartes d’un coup', () {
      final e = rig(GameMode.quinze, ['n+15 r1 r3', 'b4', 'b5 b6'], top: 'r5');
      expect(play(e, 0, 'n+15', s: yellow), isNull);
      expect(n(e, 1), 16);
      expect(e.state.asked, yellow);
      expect(e.state.current, 2);
      expect(play(e, 2, 'b5'), 'notPlayable');
    });

    test('sans cumul, la dette se paie toujours', () {
      final e = rig(GameMode.quinze, ['r+2 r1 r3', 'b+2 b1', 'b5 b6'], top: 'r5', house: {HouseRule.blackLoses});
      play(e, 0, 'r+2');
      expect(n(e, 1), 4);
    });

    test('la carte noire demande une couleur', () {
      final e = rig(GameMode.quinze, ['n* r1 r3', 'b4 g2', 'b5 b6'], top: 'r5');
      expect(play(e, 0, 'n*'), 'needSuit');
      expect(play(e, 0, 'n*', s: green), isNull);
      expect(play(e, 1, 'b4'), 'notPlayable');
      expect(play(e, 1, 'g2'), isNull);
      expect(e.state.asked, -1);
    });

    test('finir sur une noire : dernier d’office et les autres continuent', () {
      for (final black in ['n*', 'n+4', 'n+15']) {
        final e = rig(GameMode.quinze, [black, 'b4 b5', 'b6', 'g1 b9'], top: 'b7');
        expect(play(e, 0, black), isNull);
        expect(rank(e, 0), 4);
        expect(e.state.phase, Phase.turn);
        expect(e.state.players[0].active, isFalse);
        expect(e.takeEvents().any((x) => x.type == 'fall' && x.key == 'black'), isTrue);
        if (black != 'n*') expect(n(e, 1), 2 + (black == 'n+4' ? 4 : 15));
      }
    });

    test('classement complet avec un perdant d’office', () {
      final e = rig(GameMode.quinze, ['n*', 'b4 b5', 'b6', 'g1 b9'], top: 'b7');
      play(e, 0, 'n*', s: blue);
      play(e, 1, 'b4');
      play(e, 2, 'b6');
      expect(rank(e, 2), 1);
      play(e, 3, 'b9');
      play(e, 1, 'b5');
      expect(e.state.phase, Phase.gameEnd);
      expect(e.state.roundOrder, [2, 1, 3, 0]);
      expect([for (var i = 0; i < 4; i++) rank(e, i)], [4, 2, 1, 3]);
    });

    test('passe ton tour, changement de sens, et à deux on rejoue', () {
      var e = rig(GameMode.quinze, ['rX r1 r2', 'b1', 'r4 b2'], top: 'r5');
      play(e, 0, 'rX');
      expect(e.state.current, 2);
      e = rig(GameMode.quinze, ['rQ r1 r2', 'b1', 'r4 b2'], top: 'r5');
      play(e, 0, 'rQ');
      expect(e.state.current, 2);
      e = rig(GameMode.quinze, ['rQ rX r1 r2', 'b1'], top: 'r5');
      play(e, 0, 'rQ');
      expect(e.state.current, 0);
      play(e, 0, 'rX');
      expect(e.state.current, 0);
    });

    test('piocher : jouer la carte piochée ou passer', () {
      final e = rig(GameMode.quinze, ['b1 b2', 'b3'], top: 'r5', draw: ['r8']);
      expect(act(e, 0, 'pass'), 'mustDraw');
      expect(act(e, 0, 'draw'), isNull);
      expect(e.state.current, 0);
      expect(act(e, 0, 'draw'), 'alreadyDrew');
      expect(play(e, 0, 'r8'), isNull);
      expect(e.state.current, 1);
    });

    test('dernière carte oubliée : +2 sur dénonciation', () {
      final e = rig(GameMode.quinze, ['r1 r2', 'b3 b4'], top: 'r5', call: true);
      play(e, 0, 'r1');
      expect(act(e, 1, 'report', {'g': 0}), isNull);
      expect(n(e, 0), 3);
    });
  });

  group('8 américain', () {
    test('le 8 choisit, le 2 fait piocher, le 10 rejoue', () {
      final e = rig(GameMode.huit, ['s8 h2 d5 c9', 'd2 c3', 's10 h4'], top: 'c4');
      expect(play(e, 0, 'h2'), 'notPlayable');
      expect(play(e, 0, 's8'), 'needSuit');
      expect(play(e, 0, 's8', s: Pip.diamond.index), isNull);
      expect(play(e, 1, 'd2'), isNull);
      expect(n(e, 2), 4);
      expect(e.state.current, 0);
    });

    test('finir sur un 8 est permis', () {
      final e = rig(GameMode.huit, ['s8', 'd2 c3', 's10 h4'], top: 'c4');
      expect(play(e, 0, 's8'), isNull);
      expect(rank(e, 0), 1);
    });

    test('deux jeux à partir de cinq joueurs', () {
      expect(buildDeck(RulesConfig.preset(GameMode.huit, seats: 6)).length, 104);
      expect(RulesConfig.preset(GameMode.huit, seats: 8).validate(), isEmpty);
    });
  });

  group('Président', () {
    test('la dame de cœur ouvre, tout le paquet est distribué', () {
      final e = GameEngine.start(RulesConfig.preset(GameMode.pres, seats: 5), ['a', 'b', 'c', 'd', 'e'], Random(2), 0);
      expect(e.state.players.fold(0, (a, p) => a + p.hand.length), 52);
      expect(e.state.players[e.state.current].hand.any((c) => c.pip == Pip.heart && c.value == 12), isTrue);
    });

    test('même nombre de cartes, valeur égale ou plus haute, le 2 au sommet', () {
      final e = rig(GameMode.pres, ['s5 h5 s9', 's4 h4 s7 h7 c3', 's14 h14 s2 c6'], house: {HouseRule.twoCloses});
      expect(play(e, 0, 's5 s9'), 'comboMixed');
      expect(play(e, 0, 's5 h5'), isNull);
      expect(play(e, 1, 's4 h4'), 'comboHigher');
      expect(play(e, 1, 's7'), 'comboSize');
      expect(play(e, 1, 's7 h7'), isNull);
      expect(play(e, 2, 's14 h14'), isNull);
      expect(act(e, 0, 'pass'), isNull);
      expect(act(e, 1, 'pass'), isNull);
      expect(e.state.current, 2);
      expect(e.state.pile, isEmpty);
      expect(play(e, 2, 's2'), isNull); // ferme le pli et rejoue
      expect(e.state.current, 2);
    });

    test('même valeur : le suivant saute son tour', () {
      final e = rig(GameMode.pres, ['s5 c9 c3', 'h5 c10 d3', 'c11 c4 s4', 'c12 c13 h3']);
      play(e, 0, 's5');
      play(e, 1, 'h5');
      expect(e.state.current, 3);
    });

    test('quatre cartes identiques ferment le pli', () {
      final e = rig(GameMode.pres, ['s5 h5 c9', 'c5 d5 c10', 'c11 c4'], house: {});
      play(e, 0, 's5 h5');
      play(e, 1, 'c5 d5');
      expect(e.state.pile, isEmpty);
      expect(e.state.current, 1);
    });

    test('carré : révolution, les petites battent les grandes', () {
      final e = rig(GameMode.pres, ['s5 h5 c5 d5 c9', 's4 h4 c4 d4 c10', 'c11 c3']);
      play(e, 0, 's5 h5 c5 d5');
      expect(e.state.revolution, isTrue);
      expect(play(e, 1, 's4 h4 c4 d4'), isNull);
      expect(e.state.revolution, isFalse);
    });

    test('finir sur un 2 : dernier d’office', () {
      final e = rig(GameMode.pres, ['s2', 'c10 c9', 'c11 c3']);
      play(e, 0, 's2');
      expect(rank(e, 0), 3);
      expect(e.state.phase, Phase.turn);
      expect(e.state.current, 1);
    });

    test('entre les manches : deux cartes puis une, rendues au choix', () {
      final e = GameEngine.start(RulesConfig.preset(GameMode.pres, seats: 4, rounds: 2), ['a', 'b', 'c', 'd'], Random(5), 0), s = e.state;
      final bots = BotBrain(BotLevel.hard, Random(1));
      var now = 0;
      while (s.phase != Phase.roundEnd) {
        final p = s.players[s.current];
        expect(e.apply(p.id, bots.decide(GameView.fromJson(s.viewFor(p.id, now)))!, now), isNull);
      }
      final order = List.of(s.roundOrder);
      e.startRound(now = 1000);
      expect(s.phase, Phase.exchange);
      expect(s.exchanges, [
        [order[0], order[3], 2],
        [order[1], order[2], 1],
      ]);
      final top = s.players[order[0]];
      expect(top.hand.length, 15);
      expect(e.apply(top.id, {'a': 'give', 'c': top.hand.first.code}, now), 'giveCount');
      expect(e.apply(top.id, {'a': 'give', 'c': GameCard.codes(top.hand.take(2))}, now), isNull);
      expect(e.tick(now + 30000), isTrue);
      expect(s.phase, Phase.turn);
      expect(s.current, order[3]);
      expect(s.players.every((p) => p.hand.length == 13), isTrue);
    });
  });

  group('Menteur', () {
    test('menteur pris : il ramasse tout, l’autre ouvre', () {
      final e = rig(GameMode.menteur, ['s5 s9 c3', 'h5 c10 d3', 'c11 c4']);
      expect(play(e, 0, 's5'), 'needRank');
      expect(play(e, 0, 's5', r: 5), isNull);
      expect(play(e, 1, 'c10 d3'), isNull);
      expect(act(e, 1, 'doubt'), 'badTarget');
      expect(act(e, 2, 'doubt'), isNull);
      expect(n(e, 1), 4);
      expect(e.state.current, 2);
      expect(e.state.claim, 0);
    });

    test('accusation fausse : l’accusateur ramasse, même hors de son tour', () {
      final e = rig(GameMode.menteur, ['s5 h5 c3', 'c10 d3', 'c11 c4']);
      play(e, 0, 's5 h5', r: 5);
      expect(act(e, 2, 'doubt'), isNull);
      expect(n(e, 2), 4);
      expect(e.state.current, 0);
    });

    test('poser sa dernière carte : gagné seulement si personne ne la conteste', () {
      var e = rig(GameMode.menteur, ['s5', 'c10 d3', 'c11 c4']);
      play(e, 0, 's5', r: 9);
      expect(rank(e, 0), 0);
      act(e, 1, 'doubt');
      expect(n(e, 0), 1);
      e = rig(GameMode.menteur, ['s5', 'c10 d3', 'c11 c4']);
      play(e, 0, 's5', r: 9);
      play(e, 1, 'c10');
      expect(rank(e, 0), 1);
      e = rig(GameMode.menteur, ['s5', 'c10 d3', 'c11 c4']);
      play(e, 0, 's5', r: 5);
      act(e, 1, 'doubt');
      expect(rank(e, 0), 1);
      expect(n(e, 1), 3);
    });

    test('carré ramassé : il sort du jeu', () {
      final e = rig(GameMode.menteur, ['s5 h5 c3', 'c5 d5 d3', 'c11 c4']);
      play(e, 0, 's5 h5', r: 5);
      act(e, 1, 'doubt');
      expect(n(e, 1), 1);
      expect(e.state.dead, [5]);
      expect(play(e, 0, 'c3', r: 5), 'deadRank');
    });

    test('les cartes posées restent secrètes', () {
      final e = rig(GameMode.menteur, ['s5 s9 c3', 'h5 c10 d3', 'c11 c4']);
      play(e, 0, 's9', r: 5);
      expect(jsonEncode(e.state.viewFor('b', 0)), isNot(contains('s9')));
      expect(jsonEncode([for (final x in e.takeEvents()) x.toJson(1)]), isNot(contains('s9')));
      expect(GameView.fromJson(e.state.viewFor('b', 0)).sizes, [1]);
    });
  });

  group('Bataille', () {
    GameEngine war(List<String> hands) {
      final e = rig(GameMode.bataille, hands);
      e.state
        ..draw = []
        ..waiting = {for (var i = 0; i < hands.length; i++) i}
        ..fronts = [for (final _ in hands) <GameCard>[]];
      return e;
    }

    test('la plus forte carte emporte le tout', () {
      final e = war(['c2 s14', 'c3 s10']);
      expect(act(e, 0, 'flip'), isNull);
      expect(act(e, 0, 'flip'), 'notYourTurn');
      act(e, 1, 'flip');
      expect([n(e, 0), n(e, 1)], [3, 1]);
    });

    test('égalité : bataille, une cachée et une retournée', () {
      final e = war(['c9 s14 c4 s10', 'c3 s7 c6 h10']);
      act(e, 0, 'flip');
      act(e, 1, 'flip');
      expect(e.state.waiting, {0, 1});
      act(e, 0, 'flip');
      final v = GameView.fromJson(e.state.viewFor('b', 0));
      expect(v.fronts[0].map((c) => c?.value), [10, null, 14]);
      expect(v.hand, isEmpty);
      act(e, 1, 'flip');
      expect([n(e, 0), n(e, 1)], [7, 1]);
    });

    test('plus de cartes : éliminé', () {
      final e = war(['c9 s14', 's7']);
      act(e, 0, 'flip');
      act(e, 1, 'flip');
      expect(e.state.phase, Phase.gameEnd);
      expect(e.state.roundOrder, [0, 1]);
    });
  });

  group('Petits chevaux', () {
    test('sortie sur un 6, blocage par son propre cheval, centre au compte exact', () {
      final h = [
        [0, 1, 60, 62],
      ];
      expect(horseMoves(h, 0, 5), [1]);
      expect(horseMoves(h, 0, 6), [1]); // la case de départ est prise
      expect(horseMoves(h, 0, 2), [1, 2]);
      expect(horseTarget(h, 0, 2, 6, exact: false), 62);
    });

    test('les départs sont à quatorze cases, face à face à deux', () {
      expect([for (var i = 0; i < 4; i++) horseSquare(i, 4, 1)], [0, 14, 28, 42]);
      expect(horseSquare(1, 2, 1), 28);
      expect(horseSquare(1, 4, 56), 13);
      expect(horseSquare(0, 4, 57), -1);
    });

    test('un cheval pris rentre à l’écurie, un 6 rejoue', () {
      final e = GameEngine.start(RulesConfig.preset(GameMode.chevaux, seats: 4), ['a', 'b', 'c', 'd'], Random(1), 0), s = e.state;
      s
        ..current = 0
        ..die = 6
        ..horses = [
          [10, 30, 0, 0],
          [2, 0, 0, 0], // case commune 15, là où arrive le cheval 10 + 6
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ];
      expect(act(e, 0, 'move', {'h': 0}), isNull);
      expect(s.horses[0][0], 16);
      expect(s.horses[1][0], 0);
      expect(s.current, 0);
      expect(s.die, 0);
    });
  });

  for (final m in [for (final m in GameMode.values) if (m.game != Game.chaos) m]) {
    test('400 parties de ${m.name} : finies, cartes intactes, aucun coup refusé', () {
      var refused = 0, longest = 0;
      for (var seed = 0; seed < 400; seed++) {
        final lo = RulesConfig.preset(m).minSeats, hi = RulesConfig.preset(m).maxSeats;
        final house = {
          for (final h in houseRules[m.game]!)
            if (seed ~/ 3 % 2 == h.index % 2 || seed % 3 == 0) h,
        };
        final c = RulesConfig.preset(m, seats: lo + seed % (hi - lo + 1), rounds: m == GameMode.pres ? 3 : 1).copyWith(house: house);
        final ids = [for (var i = 0; i < c.seats; i++) 'p$i'];
        final rng = Random(seed), e = GameEngine.start(c, ids, rng, 0), s = e.state;
        final brain = BotBrain(BotLevel.values[seed % 4], Random(seed + 1));
        final cards = s.allCards.map((x) => x.id).toSet();
        var now = 0, steps = 0;
        while (s.phase != Phase.gameEnd) {
          expect(++steps, lessThan(30000), reason: '${m.name} seed $seed');
          if (s.phase == Phase.roundEnd) {
            e.startRound(now);
            continue;
          }
          now += 1500;
          if ((seed % 10 == 9 && steps % 7 == 0) || e.awaited.isEmpty) {
            e.tick(s.deadline > now ? now = s.deadline : now); // absent
          } else {
            final p = s.players[e.awaited.first];
            final v = GameView.fromJson(jsonDecode(jsonEncode(s.viewFor(p.id, now))) as Map);
            final a = brain.decide(v);
            expect(a, isNotNull);
            final err = e.apply(p.id, a!, now);
            if (err != null) {
              refused++;
              e.tick(now = s.deadline);
            } else {
              e.tick(now);
            }
          }
          if (steps % 40 == 0) {
            final l = s.allCards;
            expect(l.length, cards.length, reason: '${m.name} seed $seed');
            expect(l.map((x) => x.id).toSet(), cards);
            expect(jsonEncode(GameState.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map).toJson()), jsonEncode(s.toJson()));
          }
        }
        longest = max(longest, steps);
        expect(s.roundOrder.toSet().length, c.seats);
        expect({for (final p in s.players) p.rank}, {for (var i = 1; i <= c.seats; i++) i});
        expect([for (final i in s.roundOrder) s.players[i].rank], [for (var i = 1; i <= c.seats; i++) i]);
      }
      expect(refused, 0);
      // ignore: avoid_print
      print('${m.name} : $longest coups au plus');
    });
  }
}
