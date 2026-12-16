/// Classement compétitif multijoueur : Elo généralisé par paires.
///
/// Chaque joueur est comparé à tous les autres : 1 s'il finit devant, 0 derrière.
/// La variation est la moyenne des écarts au résultat attendu, multipliée par K.
/// K diminue avec l'expérience (régularité) et un abandon compte comme une dernière place aggravée.
library;

import 'dart:math';

const int startRating = 1000;

class RatingInput {
  const RatingInput({required this.rating, required this.rank, this.games = 0, this.abandoned = false});
  final int rating, rank, games;
  final bool abandoned;
}

List<int> ratingDeltas(List<RatingInput> players) {
  final n = players.length;
  if (n < 2) return List.filled(n, 0);
  return [
    for (var i = 0; i < n; i++) _delta(players, i),
  ];
}

int _delta(List<RatingInput> ps, int i) {
  final me = ps[i];
  var diff = 0.0;
  for (var j = 0; j < ps.length; j++) {
    if (j == i) continue;
    final o = ps[j];
    final expected = 1 / (1 + pow(10, (o.rating - me.rating) / 400));
    final score = me.abandoned && !o.abandoned
        ? 0.0
        : o.abandoned && !me.abandoned
        ? 1.0
        : me.rank < o.rank
        ? 1.0
        : me.rank == o.rank
        ? 0.5
        : 0.0;
    diff += score - expected;
  }
  final k = me.games < 10 ? 56 : me.games < 40 ? 36 : 24;
  // Plus la table est grande, plus le résultat est significatif.
  final size = 0.85 + 0.05 * min(ps.length, 8);
  var d = k * size * diff / (ps.length - 1);
  if (me.abandoned) d -= 10;
  final r = d.round();
  return me.rating + r < 0 ? -me.rating : r;
}

enum Division {
  bronze(0),
  silver(900),
  gold(1050),
  platinum(1200),
  diamond(1350),
  master(1500),
  grandmaster(1650),
  legend(1850);

  const Division(this.min);
  final int min;

  static Division of(int rating) => values.lastWhere((d) => rating >= d.min);
}
