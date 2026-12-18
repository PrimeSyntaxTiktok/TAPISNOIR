/// Belote, Dame de pique, Rami et Puissance 4.
library;

import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:test/test.dart';

const spade = 0, heart = 1, club = 2, diamond = 3;

/// `h12` → dame de cœur (numéro de carte arbitraire mais unique).
int _id = 1000;
GameCard f(String s) => GameCard.french(_id++, Pip.values.firstWhere((p) => p.code == s[0]), int.parse(s.substring(1)));
List<GameCard> fs(String s) => [for (final x in s.split(' ')) f(x)];

/// Partie en cours, sans laisser passer le temps.
GameEngine start(GameMode m, {int seed = 1, int? seats}) {
  final c = RulesConfig.preset(m, seats: seats);
  return GameEngine.start(c, [for (var i = 0; i < c.seats; i++) 'p$i'], Random(seed), 0);
}

String? act(GameEngine e, int p, Map<String, dynamic> a) => e.apply('p$p', a, 0);

void main() {
  group('Belote', () {
    test('32 cartes, cinq chacun et une retournée, on enchérit à gauche du donneur', () {
      final e = start(GameMode.belote), s = e.state;
      expect(buildDeck(s.config).length, 32);
      expect([for (final p in s.players) p.hand.length], [5, 5, 5, 5]);
      expect(s.pile.single.length, 1);
      expect(s.info['bid'], 1);
      expect(s.current, (s.info['dealer']! + 1) % 4);
    });

    test('prendre : huit cartes chacun, la retournée chez le preneur', () {
      final e = start(GameMode.belote), s = e.state, up = s.pile.first.first, p = s.current;
      expect(act(e, p, {'a': 'bid', 's': (up.pip!.index + 1) % 4}), 'badSuit');
      expect(act(e, p, {'a': 'bid', 's': up.pip!.index}), isNull);
      expect([for (final x in s.players) x.hand.length], [8, 8, 8, 8]);
      expect(s.players[p].hand, contains(up));
      expect(s.info['tr'], up.pip!.index);
      expect(s.info['bid'], 0);
      expect(s.allCards.length, 32);
    });

    test('au second tour on choisit une autre couleur ; personne ne prend : on redistribue', () {
      final e = start(GameMode.belote), s = e.state, up = s.pile.first.first;
      final d = s.info['dealer']!;
      for (var k = 1; k <= 4; k++) {
        expect(act(e, (d + k) % 4, {'a': 'bid'}), isNull);
      }
      expect(s.info['bid'], 2);
      expect(act(e, (d + 1) % 4, {'a': 'bid', 's': up.pip!.index}), 'badSuit');
      for (var k = 1; k <= 4; k++) {
        act(e, (d + k) % 4, {'a': 'bid'});
      }
      expect(s.info['dealer'], (d + 1) % 4);
      expect(s.info['bid'], 1);
    });

    test('ordre et points : valet et neuf maîtres à l’atout, 152 points + dix de der', () {
      final deck = buildDeck(RulesConfig.preset(GameMode.belote));
      expect(deck.fold(0, (a, c) => a + belotePoints(c, heart)), 152);
      final t = fs('h14 h9 h11 h10');
      expect(trickWinner(t, heart, beloteRank), 2);
      expect(trickWinner(fs('s14 s10 h7 s13'), heart, beloteRank), 2);
      expect(trickWinner(fs('s9 s10 c14 s7'), heart, beloteRank), 1);
    });

    test('fournir, couper, surcouper, sauf si le partenaire est maître', () {
      final hand = fs('s7 h9 h8 c14');
      // Pique demandé : on fournit.
      expect(beloteLegal(hand, fs('s10'), heart).map((c) => c.code.split('.').first), ['s7']);
      final noSpade = fs('h9 h8 c14');
      // Pas de pique, adversaire maître : on coupe.
      expect(beloteLegal(noSpade, fs('s10'), heart).map((c) => c.code.split('.').first), ['h9', 'h8']);
      // Il a coupé du 10 : seul le 9 surcoupe.
      expect(beloteLegal(noSpade, fs('s10 h10'), heart).map((c) => c.code.split('.').first), ['h9']);
      // Le partenaire mène : libre.
      expect(beloteLegal(noSpade, fs('s14 s7'), heart).length, 3);
      // Atout demandé : on monte si on peut.
      expect(beloteLegal(fs('h7 h11 c8'), fs('h9'), heart).map((c) => c.code.split('.').first), ['h11']);
    });

    test('une donne jouée jusqu’au bout : 162 points distribués (ou 252 au capot)', () {
      final e = start(GameMode.belote, seed: 3), s = e.state;
      final brain = BotBrain(BotLevel.hard, Random(1));
      var now = 0;
      while (s.info['hold'] != 2 && s.phase == Phase.turn) {
        now += 100;
        if (e.awaited.isEmpty) {
          e.tick(now = s.deadline);
          continue;
        }
        final p = e.awaited.first;
        expect(e.apply('p$p', brain.decide(GameView.fromJson(jsonDecode(jsonEncode(s.viewFor('p$p', now))) as Map))!, now), isNull);
      }
      final sum = s.scores[0] + s.scores[1];
      expect(sum - (s.info['belN'] == 2 ? 20 : 0), anyOf(162, 252));
    });

    test('qui a la belote reste secret', () {
      final e = start(GameMode.belote), s = e.state;
      s.info['_bel'] = 2;
      final v = GameView.fromJson(jsonDecode(jsonEncode(s.viewFor('p0', 0))) as Map);
      expect(v.info.containsKey('_bel'), isFalse);
    });
  });

  group('Dame de pique', () {
    test('cartes passées : trois chacun, invisibles des autres', () {
      final e = start(GameMode.dame), s = e.state;
      expect(s.phase, Phase.exchange);
      expect([for (final p in s.players) p.hand.length], [13, 13, 13, 13]);
      final mine = GameCard.codes(s.players[0].hand.take(3));
      expect(act(e, 0, {'a': 'give', 'c': mine.take(2).toList()}), 'giveCount');
      expect(act(e, 0, {'a': 'give', 'c': mine}), isNull);
      final v = GameView.fromJson(jsonDecode(jsonEncode(s.viewFor('p2', 0))) as Map);
      expect(v.fronts[0], [null, null, null]);
      for (var p = 1; p < 4; p++) {
        act(e, p, {'a': 'give', 'c': GameCard.codes(s.players[p].hand.take(3))});
      }
      expect(s.phase, Phase.turn);
      expect([for (final p in s.players) p.hand.length], [13, 13, 13, 13]);
      expect(s.players[1].hand.map((c) => c.code), containsAll(mine));
      // Le 2 de trèfle entame.
      expect(s.players[s.current].hand.any((c) => c.pip == Pip.club && c.value == 2), isTrue);
    });

    test('à trois : 51 cartes, sans le 2 de carreau', () {
      final d = buildDeck(RulesConfig.preset(GameMode.dame, seats: 3));
      expect(d.length, 51);
      expect(d.any((c) => c.pip == Pip.diamond && c.value == 2), isFalse);
    });

    test('règles de pose : 2 de trèfle, pas de cœur avant qu’il soit ouvert, pas de points au premier pli', () {
      String codes(List<GameCard> l) => l.map((c) => c.code.split('.').first).join(' ');
      expect(codes(dameLegal(fs('c2 c9 h4'), const [], broken: false, first: true)), 'c2');
      expect(codes(dameLegal(fs('h3 s5 d9'), const [], broken: false, first: false)), 's5 d9');
      expect(codes(dameLegal(fs('h3 h5'), const [], broken: false, first: false)), 'h3 h5');
      expect(codes(dameLegal(fs('h3 s12 d9'), fs('c5'), broken: false, first: true)), 'd9');
      expect(codes(dameLegal(fs('h3 s12 c9'), fs('c5'), broken: false, first: false)), 'c9');
      expect(damePoints(f('s12')) + damePoints(f('h2')) + damePoints(f('s13')), 14);
    });
  });

  group('Rami', () {
    test('108 cartes, treize chacun, une carte visible', () {
      final e = start(GameMode.rami), s = e.state;
      expect(buildDeck(s.config).length, 108);
      expect(buildDeck(s.config).where(isJoker).length, 4);
      expect([for (final p in s.players) p.hand.length], [13, 13, 13, 13]);
      expect(s.discard.length, 1);
    });

    test('combinaisons : brelan, carré, suites (as haut ou bas), jokers', () {
      String? arr(String s) => arrangeMeld(fs(s))?.map((c) => c.code.split('.').first).join(' ');
      expect(arr('h7 s7 d7'), isNotNull);
      expect(arr('h7 h7 d7'), isNull, reason: 'deux fois la même enseigne');
      expect(arr('h5 h3 h4'), 'h3 h4 h5');
      expect(arr('h14 h2 h3'), 'h14 h2 h3');
      expect(arr('h12 h14 h13'), 'h12 h13 h14');
      expect(arr('h13 h14 h2'), isNull, reason: 'pas de tour du roi à deux');
      expect(arr('h5 s0 h7'), 'h5 s0 h7');
      expect(arr('h5 s0 c0'), isNull, reason: 'plus de jokers que de vraies cartes');
      expect(arr('h5 h6'), isNull);
      expect(meldScore(arrangeMeld(fs('h12 h13 h14'))!), 31);
      expect(meldScore(arrangeMeld(fs('h14 h2 h3'))!), 6);
    });

    test('piocher, ouvrir à 51, poser, défausser', () {
      final e = start(GameMode.rami), s = e.state, p = s.current, me = s.players[p];
      expect(act(e, p, {'a': 'play', 'c': [me.hand.first.code]}), 'mustDraw');
      me.hand = [...fs('h12 h13 h14 s10 c10 d10 h2 h3'), ...me.hand.take(5)];
      s.draw.addAll(fs('c5'));
      expect(act(e, p, {'a': 'draw'}), isNull);
      expect(act(e, p, {'a': 'draw'}), 'alreadyDrew');
      expect(act(e, p, {
        'a': 'meld',
        'm': [GameCard.codes(me.hand.take(3))],
      }), 'openTooLow');
      expect(act(e, p, {
        'a': 'meld',
        'm': [GameCard.codes(me.hand.take(3)), GameCard.codes(me.hand.skip(3).take(3))],
      }), isNull);
      expect(s.pile.length, 2);
      expect(s.info['o$p'], 1);
      expect(act(e, p, {'a': 'add', 'k': 0, 'c': [me.hand.firstWhere((c) => c.code.startsWith('h2.')).code]}), 'badMeld');
      final before = me.hand.length;
      expect(act(e, p, {'a': 'play', 'c': [me.hand.last.code]}), isNull);
      expect(me.hand.length, before - 1);
      expect(s.current, (p + 1) % 4);
    });

    test('vider sa main : premier, les autres classés par pénalité', () {
      final e = start(GameMode.rami), s = e.state, p = s.current;
      s.players[p].hand = fs('h7 s7 d7 c9');
      s.info['o$p'] = 1;
      act(e, p, {'a': 'draw'});
      final drawn = s.players[p].hand.last;
      s.players[p].hand = [...fs('h7 s7 d7'), drawn];
      expect(act(e, p, {
        'a': 'meld',
        'm': [GameCard.codes(s.players[p].hand.take(3))],
      }), isNull);
      expect(act(e, p, {'a': 'play', 'c': [drawn.code]}), isNull);
      expect(s.players[p].rank, 1);
      expect(s.phase, isNot(Phase.turn));
    });
  });

  group('Puissance 4', () {
    test('quatre en ligne gagne', () {
      final e = start(GameMode.puissance4), s = e.state, a = s.current, b = 1 - a;
      for (final k in [0, 1, 0, 1, 0, 1]) {
        expect(act(e, s.current, {'a': 'drop', 'k': k}), isNull);
      }
      expect(act(e, b, {'a': 'drop', 'k': 0}), 'notYourTurn');
      expect(act(e, a, {'a': 'drop', 'k': 0}), isNull);
      expect(s.players[a].rank, 1);
      expect(s.phase, Phase.roundEnd);
      expect(p4Line(s.horses, 2, 0).length, 4);
    });

    test('colonne pleine refusée, diagonale reconnue', () {
      final g = [for (var r = 0; r < p4Rows; r++) List.filled(p4Cols, 0)];
      for (var r = 0; r < p4Rows; r++) {
        g[r][6] = 1;
      }
      expect(p4Drop(g, 6), -1);
      expect(p4Drop(g, 7), -1);
      for (var k = 0; k < 4; k++) {
        g[5 - k][k] = 2;
      }
      expect(p4Line(g, 3, 2).length, 4);
    });

    test('le bot gagne quand il peut et bloque sinon', () {
      final e = start(GameMode.puissance4), s = e.state, me = s.current;
      s.horses[5][0] = s.horses[5][1] = s.horses[5][2] = me + 1;
      var v = GameView.fromJson(jsonDecode(jsonEncode(s.viewFor('p$me', 0))) as Map);
      expect(BotBrain(BotLevel.hard, Random(1)).decide(v)!['k'], 3);
      s.horses[5][0] = s.horses[5][1] = s.horses[5][2] = 2 - me;
      v = GameView.fromJson(jsonDecode(jsonEncode(s.viewFor('p$me', 0))) as Map);
      expect(BotBrain(BotLevel.hard, Random(1)).decide(v)!['k'], 3);
    });
  });
}
