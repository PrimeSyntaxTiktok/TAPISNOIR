/// Règles de pose, partagées par l'arbitre, les bots et l'interface.
library;

import 'dart:math';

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
    case Game.menteur || Game.bataille || Game.chevaux || Game.belote || Game.dame || Game.rami || Game.puissance4 || Game.dames || Game.reversi || Game.morpion || Game.navale || Game.yams:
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
  if (cards.length > 1) {
    // +15 : plusieurs fois le même chiffre, toutes couleurs, d'un coup.
    if (t.config.game != Game.quinze) return 'oneCard';
    if (cards.any((x) => x.special != null || x.pip != null || x.value != cards.first.value)) return 'sameNumber';
    return cards.any((x) => _checkMatch(t, [x]) == null) ? null : 'notPlayable';
  }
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
  if (t.config.game == Game.quinze) {
    // Tous les mêmes chiffres d'un coup, une carte qui passe en premier.
    final groups = <int, List<GameCard>>{};
    for (final c in hand.where((c) => c.special == null && c.pip == null)) {
      (groups[c.value] ??= []).add(c);
    }
    for (final g in groups.values.where((g) => g.length > 1)) {
      final k = g.indexWhere((x) => checkPlay(t, [x]) == null);
      if (k >= 0) add([g[k], for (final (i, x) in g.indexed) if (i != k) x]);
    }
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

// ---------------------------------------------------------------- Plis (Belote, Dame de pique)

/// Force croissante des valeurs à la Belote, hors atout puis à l'atout.
const List<int> _belotePlain = [7, 8, 9, 11, 12, 13, 10, 14];
const List<int> _beloteTrump = [7, 8, 12, 13, 10, 14, 9, 11];

int beloteRank(GameCard c, int trump) => c.pip!.index == trump ? 100 + _beloteTrump.indexOf(c.value) : _belotePlain.indexOf(c.value);
int dameRank(GameCard c, int trump) => c.value;

/// Points d'une carte à la Belote (162 par donne avec le dix de der).
int belotePoints(GameCard c, int trump) {
  final t = c.pip!.index == trump;
  return switch (c.value) {
    11 => t ? 20 : 2,
    9 => t ? 14 : 0,
    14 => 11,
    10 => 10,
    13 => 4,
    12 => 3,
    _ => 0,
  };
}

/// Points de pénalité à la Dame de pique : 1 par cœur, 13 pour la dame de pique.
int damePoints(GameCard c) => c.pip == Pip.heart ? 1 : (c.pip == Pip.spade && c.value == 12 ? 13 : 0);

/// Position, dans l'ordre joué, de la carte qui emporte le pli.
int trickWinner(List<GameCard> played, int trump, int Function(GameCard, int) rank) {
  final lead = played.first.pip!.index;
  int score(GameCard c) => c.pip!.index == trump ? 1000 + rank(c, trump) : (c.pip!.index == lead ? rank(c, trump) : -1);
  var best = 0;
  for (var i = 1; i < played.length; i++) {
    if (score(played[i]) > score(played[best])) best = i;
  }
  return best;
}

/// Cartes jouables à la Belote : fournir, couper, surcouper ; libre si le partenaire est maître.
List<GameCard> beloteLegal(List<GameCard> hand, List<GameCard> played, int trump) {
  if (played.isEmpty || trump < 0) return hand;
  final lead = played.first.pip!.index;
  final follow = [
    for (final c in hand)
      if (c.pip!.index == lead) c,
  ];
  final trumps = [
    for (final c in hand)
      if (c.pip!.index == trump) c,
  ];
  var top = -1;
  for (final c in played) {
    if (c.pip!.index == trump) top = max(top, beloteRank(c, trump));
  }
  List<GameCard> over(List<GameCard> l) {
    final o = [
      for (final c in l)
        if (beloteRank(c, trump) > top) c,
    ];
    return o.isEmpty ? l : o;
  }

  if (lead == trump) return follow.isEmpty ? hand : over(follow);
  if (follow.isNotEmpty) return follow;
  final partnerWins = played.length >= 2 && trickWinner(played, trump, beloteRank) == played.length - 2;
  if (partnerWins || trumps.isEmpty) return hand;
  return over(trumps);
}

/// Cartes jouables à la Dame de pique.
List<GameCard> dameLegal(List<GameCard> hand, List<GameCard> played, {required bool broken, required bool first}) {
  bool safe(GameCard c) => damePoints(c) == 0;
  if (played.isEmpty) {
    if (first) {
      final two = [
        for (final c in hand)
          if (c.pip == Pip.club && c.value == 2) c,
      ];
      if (two.isNotEmpty) return two;
    }
    if (!broken) {
      final l = [
        for (final c in hand)
          if (c.pip != Pip.heart) c,
      ];
      if (l.isNotEmpty) return l;
    }
    return hand;
  }
  final follow = [
    for (final c in hand)
      if (c.pip == played.first.pip) c,
  ];
  if (follow.isNotEmpty) return follow;
  if (first && hand.any(safe)) return hand.where(safe).toList();
  return hand;
}

// ---------------------------------------------------------------- Rami

/// Joker du Rami : valeur 0.
bool isJoker(GameCard c) => c.pip != null && c.value == 0;

/// Valeur de chaque carte d'une combinaison rangée par [arrangeMeld] (as bas = 1).
List<int> meldValues(List<GameCard> m) {
  final nat = [
    for (final c in m)
      if (!isJoker(c)) c,
  ];
  if (nat.isEmpty) return [for (final _ in m) 0];
  if (nat.every((c) => c.value == nat.first.value)) return [for (final _ in m) nat.first.value];
  final k = m.indexWhere((c) => !isJoker(c) && c.value != 14), start = m[k].value - k;
  return [for (var i = 0; i < m.length; i++) start + i];
}

/// Points d'une carte au Rami.
int ramiPoints(int value) => value == 1 ? 1 : (value == 14 ? 11 : (value >= 10 ? 10 : value));

/// Pénalité d'une carte restée en main.
int ramiPenalty(GameCard c) => isJoker(c) ? 25 : ramiPoints(c.value);

/// Range une combinaison (brelan, carré ou suite d'au moins 3 cartes, jokers compris).
/// Renvoie `null` si elle n'est pas valide.
List<GameCard>? arrangeMeld(List<GameCard> cards) {
  if (cards.length < 3 || cards.length > 14) return null;
  final jokers = [
    for (final c in cards)
      if (isJoker(c)) c,
  ];
  final nat = [
    for (final c in cards)
      if (!isJoker(c)) c,
  ];
  if (nat.length < 2 || jokers.length > nat.length) return null;
  // Brelan ou carré : même valeur, enseignes différentes.
  if (cards.length <= 4 && nat.every((c) => c.value == nat.first.value)) {
    if (nat.map((c) => c.pip).toSet().length != nat.length) return null;
    return [...nat, ...jokers];
  }
  // Suite : même enseigne, valeurs qui se suivent, l'as en bas ou en haut.
  if (!nat.every((c) => c.pip == nat.first.pip)) return null;
  for (final low in [false, true]) {
    if (low && !nat.any((c) => c.value == 14)) continue;
    int v(GameCard c) => low && c.value == 14 ? 1 : c.value;
    final l = List.of(nat)..sort((a, b) => v(a).compareTo(v(b)));
    if (l.map(v).toSet().length != l.length) continue;
    final gaps = v(l.last) - v(l.first) + 1 - l.length;
    if (gaps > jokers.length) continue;
    var extra = jokers.length - gaps, lo = v(l.first), hi = v(l.last);
    final up = min(extra, (low ? 13 : 14) - hi);
    hi += up;
    extra -= up;
    lo -= extra;
    if (lo < 1) continue;
    final out = <GameCard>[];
    var j = 0;
    for (var x = lo; x <= hi; x++) {
      out.add(l.where((c) => v(c) == x).firstOrNull ?? jokers[j++]);
    }
    return out;
  }
  return null;
}

/// Somme des points d'une combinaison posée.
int meldScore(List<GameCard> m) => meldValues(m).fold(0, (a, v) => a + ramiPoints(v));

// ---------------------------------------------------------------- Puissance 4

const int p4Rows = 6, p4Cols = 7;

/// Ligne où tombe un jeton dans la colonne [col] (0 = en haut), ou −1 si elle est pleine.
int p4Drop(List<List<int>> g, int col) {
  if (col < 0 || col >= p4Cols) return -1;
  for (var r = p4Rows - 1; r >= 0; r--) {
    if (g[r][col] == 0) return r;
  }
  return -1;
}

/// Cases alignées si le jeton posé en ([r], [c]) gagne, sinon une liste vide.
List<(int, int)> p4Line(List<List<int>> g, int r, int c) {
  final who = g[r][c];
  if (who == 0) return const [];
  for (final (dr, dc) in const [(0, 1), (1, 0), (1, 1), (1, -1)]) {
    final l = [(r, c)];
    for (final s in const [1, -1]) {
      var y = r + dr * s, x = c + dc * s;
      while (y >= 0 && y < p4Rows && x >= 0 && x < p4Cols && g[y][x] == who) {
        l.add((y, x));
        y += dr * s;
        x += dc * s;
      }
    }
    if (l.length >= 4) return l;
  }
  return const [];
}
