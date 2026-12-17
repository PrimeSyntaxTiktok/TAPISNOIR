/// Règles de pose, partagées par l'arbitre, les bots et l'interface.
library;

import 'cards.dart';
import 'config.dart';

/// Ce qu'il faut savoir de la table pour juger une pose.
class TableContext {
  const TableContext({
    required this.config,
    required this.pile,
    this.revolution = false,
    this.silence = false,
    this.drawn,
    this.asked = -1,
    this.debt = 0,
  });

  final RulesConfig config;

  /// Dernière pose sur la pile active (vide = ouverture).
  final List<GameCard> pile;
  final bool revolution, silence;

  /// Cartes piochées pendant ce tour : la pose doit en contenir au moins une.
  final Set<int>? drawn;

  /// Couleur imposée (−1 = aucune) et valeur du +N en attente (0 = aucun).
  final int asked, debt;

  bool get open => pile.isEmpty;
  int get size => pile.length;

  /// Force d'une valeur, inversée pendant une Révolution.
  int strength(int v) {
    if (config.game != Game.president) return revolution ? 13 - v : v;
    // Président : 3 < 4 … < roi < as < 2, renversé par une révolution.
    final s = v == 2 ? 15 : v;
    return revolution ? 18 - s : s;
  }
}

/// Renvoie `null` si la pose est valide, sinon la clé de l'erreur.
String? checkPlay(TableContext t, List<GameCard> cards) {
  if (cards.isEmpty) return 'empty';
  if (cards.map((c) => c.id).toSet().length != cards.length) return 'duplicate';
  final drawn = t.drawn;
  if (drawn != null && drawn.isNotEmpty && !cards.any((c) => drawn.contains(c.id))) {
    return 'mustUseDrawn';
  }
  final c = t.config;
  switch (c.game) {
    case Game.quinze || Game.huit:
      return _checkMatch(t, cards);
    case Game.president:
      return _checkTrick(t, cards);
    case Game.menteur || Game.bataille || Game.chevaux:
      return 'notPlayable';
    case Game.chaos:
      break;
  }
  final first = cards.first;
  if (cards.any((x) => x.isPower)) {
    if (cards.length > 1) return 'powerAlone';
    if (t.silence) return 'silence';
    if (t.size > 1 && !c.powersInCombos) return 'powerInCombo';
    return null;
  }
  if (cards.length > c.maxCombo) return 'comboTooBig';
  if (cards.any((x) => x.value != first.value)) return 'comboMixed';
  if (t.open) return null;
  if (cards.length != t.size) return 'comboSize';
  final top = t.pile.last;
  final higher = t.strength(first.value) > t.strength(top.value);
  if (t.size > 1) return higher ? null : 'comboHigher';
  if (c.matchHigher && higher) return null;
  if (c.matchColor && first.suit == top.suit) return null;
  if (c.matchEqual && first.value == top.value) return null;
  return 'notPlayable';
}

/// Effet d'une carte au +15 et au 8 américain.
class CardEffect {
  const CardEffect({this.draw = 0, this.skip = false, this.turn = false, this.again = false, this.wild = false});
  final int draw;
  final bool skip, turn, again, wild;
}

CardEffect effectOf(GameCard c) {
  if (c.pip != null) {
    return switch (c.value) {
      2 => const CardEffect(draw: 2),
      7 => const CardEffect(skip: true),
      8 => const CardEffect(wild: true),
      10 => const CardEffect(again: true),
      14 => const CardEffect(turn: true),
      _ => const CardEffect(),
    };
  }
  return switch (c.special) {
    Special.skip => const CardEffect(skip: true),
    Special.turn => const CardEffect(turn: true),
    Special.plus => CardEffect(draw: c.value, wild: c.black),
    Special.wild => const CardEffect(wild: true),
    null => const CardEffect(),
  };
}

/// +15 et 8 américain : même couleur, même symbole, ou carte qui se pose sur tout.
String? _checkMatch(TableContext t, List<GameCard> cards) {
  if (cards.length > 1) return 'oneCard';
  final x = cards.first, e = effectOf(x);
  if (t.debt > 0) {
    if (e.draw == 0) return 'debt';
    if (e.draw != t.debt) return 'noMix';
    return t.config.house.contains(HouseRule.stack) ? null : 'debt';
  }
  if (t.open || e.wild) return null;
  final top = t.pile.last;
  if (t.asked >= 0) {
    if ((x.suit?.index ?? x.pip?.index) == t.asked) return null;
  } else if (x.suit == top.suit && x.pip == top.pip) {
    return null;
  }
  if (x.special == top.special && x.value == top.value) return null;
  return 'notPlayable';
}

/// Président : même nombre de cartes, valeur égale ou plus haute.
String? _checkTrick(TableContext t, List<GameCard> cards) {
  if (cards.length > 4) return 'comboTooBig';
  if (cards.any((x) => x.value != cards.first.value)) return 'comboMixed';
  if (t.open) return null;
  if (cards.length != t.size) return 'comboSize';
  return t.strength(cards.first.value) >= t.strength(t.pile.last.value) ? null : 'comboHigher';
}

/// Toutes les poses valides depuis [hand], combinaisons comprises.
List<List<GameCard>> legalPlays(TableContext t, List<GameCard> hand) {
  final out = <List<GameCard>>[];
  void add(List<GameCard> p) {
    if (checkPlay(t, p) == null) out.add(p);
  }

  for (final c in hand) {
    add([c]);
  }
  if (t.config.game != Game.quinze && t.config.game != Game.huit && t.config.maxCombo > 1 && (t.open || t.size > 1)) {
    final groups = <int, List<GameCard>>{};
    for (final c in hand.where((c) => !c.isPower)) {
      (groups[c.value] ??= []).add(c);
    }
    for (final g in groups.values) {
      final sizes = t.open ? [for (var k = 2; k <= t.config.maxCombo; k++) k] : [t.size];
      for (final k in sizes) {
        if (k <= g.length) _choose(g, k, 0, [], add);
      }
    }
  }
  return out;
}

bool hasLegalPlay(TableContext t, List<GameCard> hand) => legalPlays(t, hand).isNotEmpty;

void _choose(List<GameCard> g, int k, int from, List<GameCard> acc, void Function(List<GameCard>) f) {
  if (acc.length == k) {
    f(List.of(acc));
    return;
  }
  for (var i = from; i < g.length; i++) {
    acc.add(g[i]);
    _choose(g, k, i + 1, acc, f);
    acc.removeLast();
  }
}

/// Titres de la hiérarchie (0 = Empereur … 7 = Déchu), adaptés au nombre de joueurs.
const List<String> titleKeys = [
  'emperor', 'king', 'prince', 'noble', 'citizen', 'servant', 'jester', 'fallen', //
];

const Map<int, List<int>> _titleTable = {
  1: [0],
  2: [0, 7],
  3: [0, 4, 7],
  4: [0, 1, 6, 7],
  5: [0, 1, 4, 6, 7],
  6: [0, 1, 2, 5, 6, 7],
  7: [0, 1, 2, 4, 5, 6, 7],
  8: [0, 1, 2, 3, 4, 5, 6, 7],
};

int titleIndex(int rank, int players) {
  final t = _titleTable[players.clamp(1, 8)]!;
  return t[(rank - 1).clamp(0, t.length - 1)];
}

/// Points d'une manche : n−rang, +1 au vainqueur.
int roundPoints(int rank, int players) => players - rank + (rank == 1 ? 1 : 0);
