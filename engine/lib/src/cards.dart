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

class GameCard {
  const GameCard.number(this.id, Suit this.suit, this.value) : power = null;
  const GameCard.power(this.id, Power this.power)
    : suit = null,
      value = 0;

  final int id;
  final Suit? suit;
  final int value;
  final Power? power;

  bool get isPower => power != null;

  /// Valeur utilisée pour départager en fin de temps : un pouvoir pèse plus qu'un 12.
  int get weight => isPower ? 15 : value;

  /// Forme compacte : `r7.12` (rouge 7, carte n° 12) ou `A.50`.
  String get code => isPower ? '${power!.code}.$id' : '${suit!.code}$value.$id';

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
    final suit = Suit.values.firstWhere(
      (s) => s.code == head[0],
      orElse: () => throw FormatException('Couleur invalide', code),
    );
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
      other.power == power;

  @override
  int get hashCode => Object.hash(id, suit, value, power);

  @override
  String toString() => code;
}

/// Construit le paquet décrit par la configuration (80 cartes en classique).
List<GameCard> buildDeck(RulesConfig c) {
  final deck = <GameCard>[];
  var id = 0;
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
