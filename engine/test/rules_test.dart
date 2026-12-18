import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

/// Table dont on choisit les mains. Le joueur `a` commence.
GameEngine table(List<String> hands, {RulesConfig config = const RulesConfig(), List<String>? draw}) {
  final ids = [for (var i = 0; i < hands.length; i++) String.fromCharCode(97 + i)];
  final e = GameEngine.start(config.copyWith(seats: hands.length), ids, Random(1), 0);
  final s = e.state;
  final deck = buildDeck(config);
  GameCard take(String head) {
    final i = deck.indexWhere((c) => c.code.startsWith('$head.'));
    expect(i, greaterThanOrEqualTo(0), reason: 'carte $head indisponible');
    return deck.removeAt(i);
  }

  for (var i = 0; i < hands.length; i++) {
    s.players[i].hand = [for (final h in hands[i].split(' ').where((x) => x.isNotEmpty)) take(h)];
  }
  final top = [for (final d in draw ?? const <String>[]) take(d)];
  s
    ..draw = [...deck, ...top.reversed]
    ..current = 0;
  e.takeEvents();
  return e;
}

String code(GameEngine e, int p, String head) =>
    e.state.players[p].hand.firstWhere((c) => c.code.startsWith('$head.')).code;

String? play(GameEngine e, int p, String cards, {int? g, int now = 0, bool call = true}) => e.apply(
  e.state.players[p].id,
  {
    'a': 'play',
    'c': [for (final h in cards.split(' ')) h == '' ? '' : code2(e, p, h, cards)],
    'g': g,
    'call': call,
  },
  now,
);

String code2(GameEngine e, int p, String head, String all) => code(e, p, head);

String? act(GameEngine e, int p, String a, {int now = 0, Map<String, dynamic> more = const {}}) =>
    e.apply(e.state.players[p].id, {'a': a, ...more}, now);

int n(GameEngine e, int p) => e.state.players[p].hand.length;

void main() {
  group('Paquet', () {
    test('80 cartes : 48 numériques uniques et 4 de chaque pouvoir', () {
      final d = buildDeck(const RulesConfig());
      expect(d.length, 80);
      expect(d.where((c) => !c.isPower).map((c) => '${c.suit}${c.value}').toSet().length, 48);
      for (final p in Power.values) {
        expect(d.where((c) => c.power == p).length, 4);
      }
      expect(d.map((c) => c.id).toSet().length, 80);
    });

    test('codage et décodage de chaque carte', () {
      for (final c in buildDeck(RulesConfig.preset(GameMode.extreme))) {
        expect(GameCard.parse(c.code), c);
      }
    });

    test('distribution de sept cartes', () {
      for (var k = 2; k <= 8; k++) {
        final e = GameEngine.start(RulesConfig(seats: k), [for (var i = 0; i < k; i++) 'p$i'], Random(k), 0);
        expect(e.state.players.every((p) => p.hand.length == 7), isTrue);
        expect(e.state.draw.length, 80 - 7 * k);
        expect(e.state.pile, isEmpty);
      }
    });
  });

  group('Mode simple', () {
    const c = RulesConfig();
    TableContext on(String top) => TableContext(config: c, pile: [GameCard.parse('$top.900')]);

    test('chaque carte numérique contre chaque carte numérique', () {
      final d = buildDeck(c).where((x) => !x.isPower).toList();
      for (final top in d) {
        final t = TableContext(config: c, pile: [top]);
        for (final x in d) {
          if (x == top) continue;
          expect(checkPlay(t, [x]) == null, x.suit == top.suit || x.value > top.value, reason: '$x sur $top');
        }
      }
    });

    test("exemple des règles : rouge 7", () {
      for (final ok in ['r3', 'r7', 'b8', 'g12', 'A']) {
        expect(checkPlay(on('r7'), [GameCard.parse('$ok.1')]), isNull, reason: ok);
      }
      expect(checkPlay(on('r7'), [GameCard.parse('b4.1')]), 'notPlayable');
      expect(checkPlay(on('r7'), [GameCard.parse('b7.1')]), 'notPlayable');
    });

    test('mode Couleurs : même couleur ou même valeur uniquement', () {
      final t = TableContext(config: RulesConfig.preset(GameMode.colors), pile: [GameCard.parse('r7.1')]);
      expect(checkPlay(t, [GameCard.parse('b7.2')]), isNull);
      expect(checkPlay(t, [GameCard.parse('r2.2')]), isNull);
      expect(checkPlay(t, [GameCard.parse('b9.2')]), 'notPlayable');
    });

    test('Révolution : les valeurs sont inversées', () {
      final t = TableContext(config: c, pile: [GameCard.parse('r7.1')], revolution: true);
      expect(checkPlay(t, [GameCard.parse('b4.2')]), isNull);
      expect(checkPlay(t, [GameCard.parse('b9.2')]), 'notPlayable');
    });
  });

  group('Combinaisons', () {
    for (var k = 2; k <= 4; k++) {
      test('taille $k : strictement supérieure, même taille, couleurs ignorées', () {
        List<GameCard> set(int v, int size) => [
          for (var i = 0; i < size; i++) GameCard.number(v * 10 + i, Suit.values[i], v),
        ];
        final t = TableContext(config: const RulesConfig(), pile: set(6, k));
        for (var v = 1; v <= 12; v++) {
          if (v == 6) continue;
          expect(checkPlay(t, set(v, k)), v > 6 ? isNull : 'comboHigher');
          for (var other = 1; other <= 4; other++) {
            if (other != k) expect(checkPlay(t, set(v, other)), 'comboSize');
          }
        }
        expect(checkPlay(t, [const GameCard.power(99, Power.attack)]), 'powerInCombo');
        expect(
          checkPlay(TableContext(config: const RulesConfig(powersInCombos: true), pile: set(6, k)), [
            const GameCard.power(99, Power.attack),
          ]),
          isNull,
        );
      });
    }

    test('mélanges interdits', () {
      const t = TableContext(config: RulesConfig(), pile: []);
      expect(checkPlay(t, GameCard.parseAll(['r7.1', 'b8.2'])), 'comboMixed');
      expect(checkPlay(t, GameCard.parseAll(['A.1', 'A.2'])), 'powerAlone');
      expect(checkPlay(t, GameCard.parseAll(['r7.1', 'r7.1'])), 'duplicate');
    });

    test('une paire posée impose une paire', () {
      final e = table(['r5 b5 r1', 'r6 b6 g9 g1', 'r2 r3']);
      expect(play(e, 0, 'r5 b5'), isNull);
      expect(play(e, 1, 'g9'), 'comboSize');
      expect(play(e, 1, 'r6 b6'), isNull);
      expect(e.state.players[1].stats['combos'], 1);
    });
  });

  group('Tours', () {
    test('jouer hors de son tour, carte absente, action périmée', () {
      final e = table(['r5 r6 r7', 'b9 b1', 'g9 g1']);
      expect(play(e, 1, 'b9'), 'notYourTurn');
      expect(e.apply('a', {'a': 'play', 'c': ['b9.20']}, 0), 'notInHand');
      expect(act(e, 0, 'pass'), 'mustLead');
      expect(e.apply('z', {'a': 'pass'}, 0), 'unknownPlayer');
      final tn = e.state.turnNo;
      expect(play(e, 0, 'r5'), isNull);
      expect(e.apply('b', {'a': 'pass', 'tn': tn}, 0), 'stale');
    });

    test('tous passent : la pile est vidée et le dernier poseur reprend', () {
      final e = table(['r9 b1 b2', 'g1 g2', 'y1 y2']);
      play(e, 0, 'r9');
      expect(act(e, 1, 'pass'), isNull);
      expect(e.state.pile, isNotEmpty);
      expect(act(e, 2, 'pass'), isNull);
      expect(e.state.pile, isEmpty);
      expect(e.state.current, 0);
    });

    test('une pose réinitialise les passages', () {
      final e = table(['r5 b1 b2', 'g1 g2', 'y8 y2 y3']);
      play(e, 0, 'r5');
      act(e, 1, 'pass');
      play(e, 2, 'y8');
      expect(e.state.passed, isEmpty);
      act(e, 0, 'pass');
      expect(e.state.pile, isNotEmpty);
      act(e, 1, 'pass');
      expect(e.state.current, 2);
    });

    test('si le gagnant de la pile a terminé, le suivant prend la main', () {
      final e = table(['r9', 'g1 g2', 'y1 y2']);
      play(e, 0, 'r9');
      expect(e.state.players[0].rank, 1);
      act(e, 1, 'pass');
      act(e, 2, 'pass');
      expect(e.state.pile, isEmpty);
      expect(e.state.current, 1);
    });

    test('Président : passer exclut jusqu’à la pile suivante', () {
      final e = table(['r5 r9 b1', 'g1 g2', 'y6 y2 y3'], config: RulesConfig.preset(GameMode.president));
      play(e, 0, 'r5');
      act(e, 1, 'pass');
      play(e, 2, 'y6');
      play(e, 0, 'r9');
      expect(e.state.current, 2);
      act(e, 2, 'pass');
      expect(e.state.pile, isEmpty);
      expect(e.state.current, 0);
    });
  });

  group('Pioche', () {
    test('impossible si une carte est jouable, unique par tour', () {
      final e = table(['r9 b1', 'g10 g2', 'y1 y2 y3'], draw: ['y12']);
      play(e, 0, 'r9', call: true);
      expect(act(e, 1, 'draw'), 'canPlay');
      play(e, 1, 'g10');
      expect(act(e, 2, 'draw'), isNull);
      expect(n(e, 2), 4);
      expect(e.state.current, 2, reason: 'la carte piochée est jouable');
      expect(act(e, 2, 'draw'), 'alreadyDrew');
      expect(play(e, 2, 'y1'), 'mustUseDrawn');
      expect(play(e, 2, 'y12'), isNull);
    });

    test('carte non jouable : le tour se termine', () {
      final e = table(['r9 b1', 'g1 g2'], draw: ['y3']);
      play(e, 0, 'r9');
      expect(act(e, 1, 'draw'), isNull);
      expect(n(e, 1), 3);
      expect(e.state.current, 0);
      expect(e.state.pile, isEmpty);
    });

    test('pioche vide : les défausses sont remélangées, pas la pile active', () {
      final e = table(['r9 b1 b2', 'g1 g2', 'y1 y2']);
      final s = e.state;
      s.discard = List.of(s.draw);
      s.draw = [];
      play(e, 0, 'r9');
      act(e, 1, 'draw');
      expect(e.takeEvents().any((x) => x.type == 'reshuffle'), isTrue);
      expect(s.pile.expand((p) => p).any((c) => c.value == 9), isTrue);
      expect(s.allCards.map((c) => c.id).toSet().length, 80);
    });

    test('plus aucune carte : passer reste possible', () {
      final e = table(['r9 b1 b2', 'g1 g2']);
      e.state
        ..draw = []
        ..discard = [];
      play(e, 0, 'r9');
      expect(act(e, 1, 'draw'), 'noCards');
      expect(act(e, 1, 'pass'), isNull);
    });
  });

  group('Pouvoirs', () {
    test('Attaque +3 : pioche et tour perdu', () {
      final e = table(['A r1 r2', 'b1 b2', 'g1 g2']);
      play(e, 0, 'A');
      expect(n(e, 1), 5);
      expect(e.state.current, 2);
      expect(e.state.pile, isEmpty);
    });

    test('Attaque annulée par un bouclier', () {
      final e = table(['A r1 r2', 'H b2 b3', 'g1 g2']);
      play(e, 0, 'A');
      expect(e.state.phase, Phase.reaction);
      expect(act(e, 2, 'react', more: {'k': 'shield'}), 'notYourTurn');
      expect(act(e, 1, 'react', more: {'k': 'shield'}), isNull);
      expect(n(e, 1), 2);
      expect(e.state.current, 1);
      expect(e.state.players[1].stats['shields'], 1);
    });

    test('délai de réaction dépassé : l’attaque touche', () {
      final e = table(['A r1 r2', 'H b2', 'g1 g2']);
      play(e, 0, 'A', now: 1000);
      expect(e.tick(5999), isFalse);
      expect(e.tick(6000), isTrue);
      expect(n(e, 1), 5);
      expect(e.state.current, 2);
    });

    test('Blocage : tour perdu, et rejouer en duel', () {
      final e = table(['B r1 r2', 'b1 b2', 'g1 g2']);
      play(e, 0, 'B');
      expect(e.state.current, 2);
      final d = table(['B r1 r2', 'b1 b2'], config: RulesConfig.preset(GameMode.duel));
      play(d, 0, 'B');
      expect(d.state.current, 0);
    });

    test('Blocage paré par un bouclier', () {
      final e = table(['B r1 r2', 'H b2 b4', 'g1 g2']);
      play(e, 0, 'B');
      act(e, 1, 'react', more: {'k': 'shield'});
      expect(e.state.current, 1);
    });

    test('Retour : sens inversé, et rejouer en duel', () {
      final e = table(['R r1 r2', 'b1 b2', 'g1 g2']);
      play(e, 0, 'R');
      expect(e.state.direction, -1);
      expect(e.state.current, 2);
      final d = table(['R r1 r2', 'b1 b2'], config: RulesConfig.preset(GameMode.duel));
      play(d, 0, 'R');
      expect(d.state.current, 0);
    });

    test('Domination : vide la pile et fait rejouer', () {
      final e = table(['r5 r1 r2', 'D b2 b3', 'g1 g2']);
      play(e, 0, 'r5');
      play(e, 1, 'D');
      expect(e.state.pile, isEmpty);
      expect(e.state.current, 1);
    });

    test('Bouclier défaussé à son tour : sans effet', () {
      final e = table(['H r1 r2', 'b1 b2', 'g1 g2']);
      expect(play(e, 0, 'H'), isNull);
      expect(e.state.current, 1);
      expect([n(e, 0), n(e, 1), n(e, 2)], [2, 2, 2]);
    });

    test('Échange : mains complètes, cible valide obligatoire', () {
      final e = table(['S r1 r2 r3', 'b1', 'g1 g2']);
      expect(play(e, 0, 'S'), 'badTarget');
      expect(play(e, 0, 'S', g: 0), 'badTarget');
      expect(play(e, 0, 'S', g: 1), isNull);
      expect(n(e, 0), 1);
      expect(n(e, 1), 3);
    });

    test('Échange interdit avec un joueur qui a terminé', () {
      final e = table(['r9', 'S b1', 'g1 g2']);
      play(e, 0, 'r9');
      expect(play(e, 1, 'S', g: 0), 'badTarget');
    });

    test('Échange en dernière carte : la cible reçoit une main vide et gagne', () {
      final e = table(['S', 'b1 b2', 'g1 g2']);
      play(e, 0, 'S', g: 1);
      expect(e.state.players[1].rank, 1);
      expect(n(e, 0), 2);
      expect(e.state.players[0].active, isTrue);
    });

    test('Chaos : redistribution équitable, sans les joueurs qui ont terminé', () {
      final e = table(['r9', 'C b1 b2 b3 b4', 'g1 g2 g3']);
      play(e, 0, 'r9');
      play(e, 1, 'C');
      expect(n(e, 0), 0);
      expect((n(e, 1) - n(e, 2)).abs(), lessThanOrEqualTo(1));
      expect(n(e, 1) + n(e, 2), 7);
    });

    test('Chaos : mains vides simultanées classées dans l’ordre de rotation', () {
      final e = table(['C', 'r1', 'g1', 'b1']);
      play(e, 0, 'C');
      final order = e.state.roundOrder;
      expect(order.length, 1, reason: '3 cartes pour 4 joueurs');
      final e2 = table(['C', 'r1', 'g1 g2', 'b1']);
      e2.state.players[1].hand.clear();
      e2.state.players[3].hand.clear();
      play(e2, 0, 'C');
      final o = e2.state.roundOrder;
      expect(o, [...o.take(2).toList()..sort(), ...o.skip(2)]);
    });

    test('Vol : la cible reçoit une carte au hasard', () {
      final e = table(['V r1 r2', 'b1', 'g1 g2']);
      play(e, 0, 'V', g: 1, call: true);
      expect(n(e, 0), 1);
      expect(n(e, 1), 2);
    });

    test('Vol en dernière carte : résolu sans transfert, victoire', () {
      final e = table(['V', 'b1 b2', 'g1 g2']);
      play(e, 0, 'V', g: 1);
      expect(n(e, 1), 2);
      expect(e.state.players[0].rank, 1);
    });

    test('Attaque en dernière carte : effet puis victoire', () {
      final e = table(['A', 'b1 b2', 'g1 g2']);
      play(e, 0, 'A');
      expect(n(e, 1), 5);
      expect(e.state.players[0].rank, 1);
      expect(e.state.current, 2);
    });

    test('empilement des attaques en Chaos Extrême', () {
      final e = table(
        ['A r1 r2', 'A b1 b2', 'g1 g2'],
        config: RulesConfig.preset(GameMode.extreme).copyWith(eventPercent: 0),
      );
      play(e, 0, 'A');
      expect(act(e, 1, 'react', more: {'k': 'stack'}), isNull);
      expect(n(e, 2), 10);
      expect(e.state.current, 0);
    });

    test('pas d’empilement en classique', () {
      final e = table(['A r1 r2', 'A H b1 b2', 'g1 g2']);
      play(e, 0, 'A');
      expect(act(e, 1, 'react', more: {'k': 'stack'}), 'cannotStack');
    });
  });

  group('Dernière carte', () {
    test('oubli dénoncé : deux cartes de pénalité', () {
      final e = table(['r5 r6', 'b1 b2', 'g1 g2']);
      play(e, 0, 'r5', call: false, now: 100);
      expect(act(e, 1, 'report', now: 200, more: {'g': 0}), isNull);
      expect(n(e, 0), 3);
      expect(act(e, 2, 'report', now: 210, more: {'g': 0}), 'noWindow');
    });

    test('annonce avant la pose, ou dans les trois secondes', () {
      final e = table(['r5 r6', 'b1 b2', 'g1 g2']);
      expect(act(e, 0, 'call'), isNull);
      play(e, 0, 'r5', call: false);
      expect(act(e, 1, 'report', more: {'g': 0}), 'noWindow');
      final f = table(['r5 r6', 'b1 b2', 'g1 g2']);
      play(f, 0, 'r5', call: false);
      expect(act(f, 0, 'call', now: 2900), isNull);
      expect(act(f, 1, 'report', now: 2950, more: {'g': 0}), 'noWindow');
    });

    test('trop tard pour dénoncer, et signalements abusifs bloqués', () {
      final e = table(['r5 r6', 'b1 b2', 'g1 g2']);
      play(e, 0, 'r5', call: false);
      for (var i = 0; i < 3; i++) {
        expect(act(e, 1, 'report', now: 3000, more: {'g': 0}), 'noWindow');
      }
      expect(act(e, 1, 'report', now: 3000, more: {'g': 0}), 'reportsBlocked');
    });

    test('règle désactivable', () {
      final e = table(['r5 r6', 'b1 b2'], config: const RulesConfig(lastCardRule: false));
      play(e, 0, 'r5');
      expect(act(e, 1, 'report', more: {'g': 0}), 'ruleDisabled');
    });
  });

  group('Fin de manche', () {
    test('le classement continue jusqu’au dernier', () {
      final e = table(['r9', 'r10', 'g1 g2']);
      play(e, 0, 'r9');
      play(e, 1, 'r10');
      expect(e.state.phase, Phase.roundEnd);
      expect(e.state.roundOrder, [0, 1, 2]);
      expect([for (final p in e.state.players) p.points], [3, 1, 0]);
    });

    test('temps écoulé : cartes, puis valeur, puis rotation', () {
      final e = table(['r9 r1', 'b1 b2', 'g3', 'y1 y2']);
      expect(e.tick(900 * 1000), isTrue);
      expect(e.state.roundOrder, [2, 1, 3, 0]);
    });

    test('tour expiré : passe, ou pose minimale à l’ouverture', () {
      final e = table(['r9 r2', 'b1 b2', 'g3 g4']);
      expect(e.tick(25000), isTrue);
      expect(e.state.pile.single.single.value, 2);
      expect(e.tick(50000), isTrue);
      expect(e.state.passed, {1});
    });

    test('titres adaptés au nombre de joueurs', () {
      for (var k = 2; k <= 8; k++) {
        final t = [for (var r = 1; r <= k; r++) titleIndex(r, k)];
        expect(t.first, 0);
        expect(t.last, 7);
        expect(t.toSet().length, k);
        expect(t, List.of(t)..sort());
      }
    });

    test('hiérarchie : tribut de la meilleure carte et carte rendue', () {
      final c = RulesConfig.preset(GameMode.president, seats: 6);
      expect(c.handSize, 8);
      final e = GameEngine.start(c, ['a', 'b', 'c', 'd', 'e', 'f'], Random(3), 0);
      e.state.roundOrder = [0, 1, 2, 3, 4, 5];
      e.startRound(0);
      expect(e.state.phase, Phase.exchange);
      expect(e.state.exchanges, [
        [0, 5],
        [1, 4],
      ]);
      expect(n(e, 0), 9);
      expect(n(e, 5), 7);
      expect(act(e, 2, 'give', more: {'c': 'x'}), 'notYourTurn');
      expect(act(e, 0, 'give', more: {'c': e.state.players[0].hand.first.code}), isNull);
      expect(e.tick(15000), isTrue);
      expect(e.state.phase, Phase.turn);
      expect(e.state.players.every((p) => p.hand.length == 8), isTrue);
    });

    test('survie : un éliminé par manche', () {
      final e = GameEngine.start(RulesConfig.preset(GameMode.survival, seats: 3), ['a', 'b', 'c'], Random(3), 0);
      e.tick(900 * 1000);
      expect(e.state.phase, Phase.roundEnd);
      e.startRound(0);
      expect(e.state.players.where((p) => p.hand.isNotEmpty).length, 2);
      e.tick(900 * 1000);
      expect(e.state.phase, Phase.gameEnd);
    });

    test('équipes : classement collectif', () {
      final o = GameEngine.finalRanking(
        config: RulesConfig.preset(GameMode.teams),
        count: 4,
        points: (i) => [5, 2, 0, 4][i],
        firsts: (_) => 0,
        lastRank: (i) => i,
        eliminated: (_) => 0,
        team: (i) => i % 2,
      );
      expect(o, [3, 1, 0, 2]);
    });
  });

  group('Événements', () {
    test('chaque événement conserve le paquet et laisse la table jouable', () {
      for (final ev in ChaosEvent.values) {
        final e = table(['r5 r6 A', 'b1 b2 B', 'g1 g2 C']);
        e.fireEvent(ev);
        expect(e.state.allCards.map((c) => c.id).toSet().length, 80, reason: ev.name);
        expect(e.state.players.every((p) => p.hand.isNotEmpty), isTrue);
      }
    });

    test('Silence avec des pouvoirs seulement : passer est permis et le Silence est levé', () {
      final e = table(['A B', 'C D', 'S V']);
      e.fireEvent(ChaosEvent.silence);
      expect(play(e, 0, 'A'), 'silence');
      for (var i = 0; i < 3; i++) {
        expect(act(e, i, 'pass'), isNull);
      }
      expect(e.state.silence, isFalse);
      expect(play(e, 0, 'A'), isNull);
    });

    test('Double pouvoir : +6 puis retour à la normale', () {
      final e = table(['A r1 r2', 'b1 b2', 'g1 g2']);
      e.fireEvent(ChaosEvent.doublePower);
      play(e, 0, 'A');
      expect(n(e, 1), 8);
      expect(e.state.doublePower, isFalse);
    });
  });

  group('Configuration', () {
    test('préréglages valides et sérialisables', () {
      for (final m in GameMode.values) {
        final c = RulesConfig.preset(m);
        expect(c.validate(), isEmpty, reason: m.name);
        expect(jsonEncode(RulesConfig.fromJson(jsonDecode(jsonEncode(c.toJson())) as Map).toJson()), jsonEncode(c.toJson()));
      }
    });

    test('configurations impossibles refusées', () {
      expect(const RulesConfig(seats: 9).validate(), contains('seats'));
      expect(const RulesConfig(seats: 8, handSize: 15).validate(), contains('deckTooSmall'));
      expect(const RulesConfig(teams: true, seats: 5).validate(), contains('teamSeats'));
      expect(const RulesConfig(matchColor: false, matchHigher: false).validate(), contains('matching'));
      expect(const RulesConfig(values: [1, 2]).validate(), contains('values'));
      expect(() => GameEngine.start(const RulesConfig(handSize: 40), ['a', 'b'], Random(1), 0), throwsArgumentError);
    });
  });

  group('Confidentialité', () {
    test('la vue ne contient aucune carte adverse ni de la pioche', () {
      final e = GameEngine.start(const RulesConfig(seats: 4), ['a', 'b', 'c', 'd'], Random(5), 0);
      final text = jsonEncode(e.state.viewFor('a', 0));
      for (final c in [...e.state.players.skip(1).expand((p) => p.hand), ...e.state.draw]) {
        expect(text.contains('"${c.code}"'), isFalse);
      }
      expect(jsonEncode(e.state.viewFor(null, 0)).contains('"${e.state.players[0].hand.first.code}"'), isFalse);
    });

    test('les cartes piochées ne sont révélées qu’au joueur concerné', () {
      final ev = GameEvent('draw', player: 1, n: 1, private: [GameCard.parse('r1.1')], privateTo: {1});
      expect(ev.toJson(1)['x'], isNotNull);
      expect(ev.toJson(0)['x'], isNull);
      expect(ev.toJson(-1)['x'], isNull);
    });

    test('sauvegarde et restauration identiques', () {
      final e = GameEngine.start(const RulesConfig(seats: 3), ['a', 'b', 'c'], Random(5), 0);
      final j = jsonEncode(e.state.toJson());
      expect(jsonEncode(GameState.fromJson(jsonDecode(j) as Map).toJson()), j);
    });
  });

  group('Progression', () {
    test('niveaux, récompenses, succès et anti-abus', () {
      final p = Profile(), now = DateTime.utc(2026, 12, 16);
      const r = GameReport(mode: 'classic', rank: 1, players: 4, online: true, won: true, opponents: ['x']);
      final first = p.apply(r, now);
      expect(first.achievements, containsAll(['firstGame', 'firstWin']));
      expect(p.online['games'], 1);
      expect(p.offline['games'], isNull);
      for (var i = 0; i < 11; i++) {
        p.apply(r, now);
      }
      final late = p.apply(r, now);
      expect(late.coins, lessThan(first.coins ~/ 4));
      expect(Profile.fromJson(jsonDecode(jsonEncode(p.toJson())) as Map).toJson().toString(), p.toJson().toString());
    });

    test('boutique : solde, niveau, doublon', () {
      final p = Profile()..coins = 400;
      final neon = cosmeticByKey('back.neon')!;
      expect(p.equip(neon, 0), isFalse);
      expect(p.buy(neon, 0), isNull);
      expect(p.coins, 100);
      expect(p.buy(neon, 0), 'owned');
      expect(p.buy(cosmeticByKey('back.carbon')!, 0), 'coins');
      expect(p.buy(cosmeticByKey('back.gold')!, 0), 'level');
      expect(p.equip(neon, 0), isTrue);
    });

    test('récompense quotidienne une fois par jour, série', () {
      final p = Profile();
      expect(p.claimDaily(DateTime.utc(2026, 12, 16)), 40);
      expect(p.claimDaily(DateTime.utc(2026, 12, 16)), 0);
      expect(p.claimDaily(DateTime.utc(2026, 12, 17)), 50);
      expect(p.claimDaily(DateTime.utc(2026, 12, 20)), 40);
    });

    test('catalogue : identifiants uniques et courts, offres du jour', () {
      final keys = {for (final c in cosmetics) c.key};
      expect(keys.length, cosmetics.length);
      expect(cosmetics.every((c) => c.id.length <= 16), isTrue);
      final offers = dailyOffers(DateTime.utc(2026, 12, 18));
      expect(offers.length, 4);
      expect(offers.every((c) => c.price > 0), isTrue);
      expect(dailyOffers(DateTime.utc(2026, 12, 18)).map((c) => c.key), offers.map((c) => c.key));
      final p = Profile()
        ..coins = offerPrice(offers.first)
        ..xp = 1 << 24;
      expect(p.buy(offers.first, 0, price: offerPrice(offers.first)), isNull);
      expect(p.coins, 0);
    });

    test('défis : uniques, statistiques par jeu, défis du mois', () {
      final ids = [for (final c in [...dailyPool, ...weeklyPool, ...monthlyPool]) c.id];
      expect(ids.toSet().length, ids.length);
      expect({for (final a in achievements) a.id}.length, achievements.length);
      expect(dailyChallenges(DateTime.utc(2026, 12, 18)).length, 5);
      expect(monthlyChallenges(DateTime.utc(2026, 12, 18)).length, 4);
      final p = Profile(), now = DateTime.utc(2026, 12, 18);
      p.apply(const GameReport(mode: 'pres', rank: 1, players: 4, won: true, ranked: true), now);
      expect(p.offline['g.president'], 1);
      expect(p.offline['v.president'], 1);
      expect(p.offline['podiums'], 1);
      expect(p.monthStats['rankedWins'], 1);
      p.apply(const GameReport(mode: 'turbo', rank: 4, players: 4), now);
      expect(p.offline['g.chaos'], isNull);
      expect(p.offline['g.quinze'], 1);
      expect(p.offline['podiums'], 1);
      p.apply(const GameReport(mode: 'yams', rank: 1, players: 3, won: true), now);
      expect(p.offline['v.yams'], 1);
      expect(Profile.fromJson(jsonDecode(jsonEncode(p.toJson())) as Map).monthStats, p.monthStats);
      p.refreshPeriods(DateTime.utc(2027, 1, 2));
      expect(p.monthStats, isEmpty);
    });
  });

  group('Classement', () {
    test('gagner monte, perdre descend, l’exploit rapporte plus', () {
      const eq = [RatingInput(rating: 1000, rank: 1), RatingInput(rating: 1000, rank: 2), RatingInput(rating: 1000, rank: 3)];
      final d = ratingDeltas(eq);
      expect(d[0], greaterThan(0));
      expect(d[1], 0);
      expect(d[2], -d[0]);
      final up = ratingDeltas(const [RatingInput(rating: 1000, rank: 1), RatingInput(rating: 1400, rank: 2)]);
      final fav = ratingDeltas(const [RatingInput(rating: 1400, rank: 1), RatingInput(rating: 1000, rank: 2)]);
      expect(up[0], greaterThan(fav[0]));
    });

    test('abandon pénalisé, jamais sous zéro, divisions', () {
      final d = ratingDeltas(const [RatingInput(rating: 1000, rank: 1, abandoned: true), RatingInput(rating: 1000, rank: 2)]);
      expect(d[0], lessThan(-20));
      expect(d[1], greaterThan(0));
      expect(ratingDeltas(const [RatingInput(rating: 5, rank: 2), RatingInput(rating: 5, rank: 1)])[0], -5);
      expect(Division.of(1000), Division.silver);
      expect(Division.of(1850), Division.legend);
    });
  });
}
