/// Cartes et paquet. Une carte est immuable et identifiée par [id] dans un paquet donné.
library;

import 'config.dart';

enum Suit {
  red('r'),
  blue('b'),
  green('g'),
  yellow('y');

  const Suit(this.code);
  final String code;
}

enum Power {
  attack('A'),
  swap('S'),
  reverse('R'),
  block('B'),
  domination('D'),
  shield('H'),
  chaos('C'),
  steal('V');

  const Power(this.code);
  final String code;

  /// Pouvoirs qui exigent de désigner un adversaire.
  bool get needsTarget => this == swap || this == steal;
}

/// Cartes à effet du +15. Sans couleur, la carte est noire et laisse choisir la couleur.
enum Special {
  skip('X'),
  turn('Q'),
  plus('+'),
  wild('*');

  const Special(this.code);
  final String code;
}

/// Enseignes du jeu de 52 cartes.
enum Pip {
  spade('s'),
  heart('h'),
  club('c'),
  diamond('d');

  const Pip(this.code);
  final String code;
  bool get red => this == heart || this == diamond;
}

class GameCard {
  const GameCard.number(this.id, Suit this.suit, this.value)
    : power = null,
      special = null,
      pip = null;
  const GameCard.power(this.id, Power this.power)
    : suit = null,
      special = null,
      pip = null,
      value = 0;

  /// [value] : nombre de cartes à piocher pour [Special.plus].
  const GameCard.special(this.id, Special this.special, {this.suit, this.value = 0})
    : power = null,
      pip = null;

  /// [value] de 2 à 14 : valet 11, dame 12, roi 13, as 14.
  const GameCard.french(this.id, Pip this.pip, this.value)
    : suit = null,
      power = null,
      special = null;

  final int id;
  final Suit? suit;
  final int value;
  final Power? power;
  final Special? special;
  final Pip? pip;

  /// Carte noire du +15 : se pose sur tout et impose une couleur.
  bool get black => special != null && suit == null;

  bool get isPower => power != null;

  /// Valeur utilisée pour départager en fin de temps : un pouvoir pèse plus qu'un 12.
  int get weight => black
      ? 50
      : special != null
      ? 20
      : isPower
      ? 15
      : value;

  /// Forme compacte : `r7.12` (rouge 7, carte n° 12), `A.50`, `r+2.90`, `n+15.99`, `h12.4`.
  String get code {
    if (isPower) return '${power!.code}.$id';
    if (pip != null) return '${pip!.code}$value.$id';
    if (special != null) return '${suit?.code ?? 'n'}${special!.code}${value == 0 ? '' : value}.$id';
    return '${suit!.code}$value.$id';
  }

  static final Map<String, GameCard> _cache = {};

  static GameCard parse(String code) => _cache[code] ??= _parse(code);

  static GameCard _parse(String code) {
    final dot = code.indexOf('.');
    if (dot < 1) throw FormatException('Carte invalide', code);
    final id = int.parse(code.substring(dot + 1));
    final head = code.substring(0, dot);
    for (final p in Power.values) {
      if (p.code == head) return GameCard.power(id, p);
    }
    for (final p in Pip.values) {
      if (p.code == head[0]) return GameCard.french(id, p, int.parse(head.substring(1)));
    }
    final suit = Suit.values.where((s) => s.code == head[0]).firstOrNull;
    if (suit == null && head[0] != 'n') throw FormatException('Couleur invalide', code);
    for (final s in Special.values) {
      if (head.length > 1 && s.code == head[1]) {
        return GameCard.special(id, s, suit: suit, value: head.length > 2 ? int.parse(head.substring(2)) : 0);
      }
    }
    if (suit == null) throw FormatException('Carte invalide', code);
    return GameCard.number(id, suit, int.parse(head.substring(1)));
  }

  static List<GameCard> parseAll(dynamic list) => [
    for (final c in (list as List? ?? const [])) parse(c as String),
  ];

  static List<String> codes(Iterable<GameCard> cards) => [
    for (final c in cards) c.code,
  ];

  @override
  bool operator ==(Object other) =>
      other is GameCard &&
      other.id == id &&
      other.suit == suit &&
      other.value == value &&
      other.power == power &&
      other.special == special &&
      other.pip == pip;

  @override
  int get hashCode => Object.hash(id, suit, value, power, special, pip);

  @override
  String toString() => code;
}

/// Construit le paquet décrit par la configuration (80 cartes en classique).
List<GameCard> buildDeck(RulesConfig c) {
  final deck = <GameCard>[];
  var id = 0;
  switch (c.mode.game) {
    case Game.chaos:
      break;
    case Game.quinze:
      for (final s in Suit.values) {
        for (var v = 0; v <= 9; v++) {
          deck.add(GameCard.number(id++, s, v));
          if (v > 0) deck.add(GameCard.number(id++, s, v));
        }
        for (var i = 0; i < 2; i++) {
          deck
            ..add(GameCard.special(id++, Special.skip, suit: s))
            ..add(GameCard.special(id++, Special.turn, suit: s))
            ..add(GameCard.special(id++, Special.plus, suit: s, value: 2));
        }
      }
      for (var i = 0; i < 4; i++) {
        deck.add(GameCard.special(id++, Special.wild));
      }
      for (final n in const [4, 4, 4, 4, 6, 6, 8, 8, 15]) {
        deck.add(GameCard.special(id++, Special.plus, value: n));
      }
      return deck;
    case Game.chevaux || Game.puissance4 || Game.dames || Game.reversi || Game.morpion || Game.navale || Game.yams:
      return deck;
    case Game.belote:
      for (final p in Pip.values) {
        for (var v = 7; v <= 14; v++) {
          deck.add(GameCard.french(id++, p, v));
        }
      }
      return deck;
    case Game.dame:
      for (final p in Pip.values) {
        for (var v = 2; v <= 14; v++) {
          // À trois, on retire le 2 de carreau.
          if (c.seats == 3 && p == Pip.diamond && v == 2) continue;
          deck.add(GameCard.french(id++, p, v));
        }
      }
      return deck;
    case Game.rami:
      for (var k = 0; k < 2; k++) {
        for (final p in Pip.values) {
          for (var v = 2; v <= 14; v++) {
            deck.add(GameCard.french(id++, p, v));
          }
        }
      }
      // Les quatre jokers : valeur 0.
      for (final p in Pip.values) {
        deck.add(GameCard.french(id++, p, 0));
      }
      return deck;
    case Game.president || Game.huit || Game.menteur || Game.bataille:
      for (var k = 0; k < c.decks; k++) {
        for (final p in Pip.values) {
          for (var v = 2; v <= 14; v++) {
            deck.add(GameCard.french(id++, p, v));
          }
        }
      }
      return deck;
  }
  for (var copy = 0; copy < c.copies; copy++) {
    for (final s in c.suits) {
      for (final v in c.values) {
        deck.add(GameCard.number(id++, s, v));
      }
    }
  }
  for (final p in Power.values) {
    for (var i = 0; i < (c.powers[p] ?? 0); i++) {
      deck.add(GameCard.power(id++, p));
    }
  }
  return deck;
}
