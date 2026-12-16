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
  });

  final RulesConfig config;

  /// Dernière pose sur la pile active (vide = ouverture).
  final List<GameCard> pile;
  final bool revolution, silence;

  /// Cartes piochées pendant ce tour : la pose doit en contenir au moins une.
  final Set<int>? drawn;

  bool get open => pile.isEmpty;
  int get size => pile.length;

  /// Force d'une valeur, inversée pendant une Révolution.
  int strength(int v) => revolution ? 13 - v : v;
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

/// Toutes les poses valides depuis [hand], combinaisons comprises.
List<List<GameCard>> legalPlays(TableContext t, List<GameCard> hand) {
  final out = <List<GameCard>>[];
  void add(List<GameCard> p) {
    if (checkPlay(t, p) == null) out.add(p);
  }

  for (final c in hand) {
    add([c]);
  }
  if (t.config.maxCombo > 1 && (t.open || t.size > 1)) {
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
