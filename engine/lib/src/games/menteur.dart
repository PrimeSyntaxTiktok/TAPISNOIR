part of '../engine.dart';

/// Le Menteur : on pose face cachée en annonçant tous la même valeur ; qui se fait prendre ramasse.
class MenteurEngine extends TableGame {
  MenteurEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    _dealAll(state.draw);
    for (var i = 0; i < state.players.length; i++) {
      _quads(i);
    }
    _beginTurn(rng.nextInt(state.players.length), now);
  }

  /// Les carrés sortent du jeu : leur valeur ne peut plus être annoncée.
  void _quads(int p) {
    final s = state, by = <int, List<GameCard>>{};
    for (final c in s.players[p].hand) {
      (by[c.value] ??= []).add(c);
    }
    for (final g in by.values.where((g) => g.length == 4)) {
      s.players[p].hand.removeWhere(g.contains);
      s
        ..discard.addAll(g)
        ..dead.add(g.first.value);
      _emit(GameEvent('quads', player: p, n: g.first.value, cards: g));
    }
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) => switch (a['a']) {
    'play' => _play(p, a, now),
    'doubt' => _doubt(p, a, now),
    _ => 'unknownAction',
  };

  @override
  String? _play(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state, l = s.lastPlayer;
    final cards = _pick(p, a['c']);
    if (cards == null) return 'notInHand';
    var rank = s.claim;
    if (rank == 0) {
      final r = a['r'];
      if (r is! int || r < 2 || r > 14) return 'needRank';
      if (s.dead.contains(r)) return 'deadRank';
      rank = r;
    }
    // La dernière pose n'a pas été contestée : son auteur sans carte a gagné.
    if (l >= 0 && s.players[l].active && s.players[l].hand.isEmpty) {
      _win(l);
      if (_over()) return null;
    }
    _drop(p, cards);
    s
      ..pile.add(cards)
      ..claim = rank
      ..lastPlayer = p;
    _emit(GameEvent('lay', player: p, n: cards.length, key: '$rank', private: cards, privateTo: {p}));
    _beginTurn(_next(p), now);
    return null;
  }

  String? _doubt(int p, Map<dynamic, dynamic> a, int now) {
    final s = state, l = s.lastPlayer;
    if (s.phase != Phase.turn) return 'wrongPhase';
    if (s.claim == 0 || l < 0) return 'nothingToDoubt';
    if (p == l || !s.players[p].active) return 'badTarget';
    if (a['v'] != null && a['v'] != s.pile.length) return 'stale';
    final shown = s.pile.last, lie = shown.any((c) => c.value != s.claim), loser = lie ? l : p;
    s.players[p]
      ..timeouts = 0
      ..bump(lie ? 'caught' : 'wrongDoubts');
    _emit(GameEvent('doubt', player: p, target: l, n: lie ? 1 : 0, cards: shown, key: '${s.claim}'));
    final all = [for (final x in s.pile) ...x];
    s
      ..pile = []
      ..claim = 0
      ..lastPlayer = -1;
    if (!lie && s.players[l].hand.isEmpty) _win(l);
    s.players[loser].hand.addAll(all);
    _emit(GameEvent('pickup', player: loser, n: all.length, private: all, privateTo: {loser}));
    _quads(loser);
    if (s.players[loser].hand.isEmpty) _win(loser);
    if (_over()) return null;
    // Celui qui avait raison rouvre le tas.
    final first = lie ? p : l;
    _beginTurn(s.players[first].active ? first : _next(first), now);
    return null;
  }

  @override
  void _timeout(int now) {
    final s = state, p = s.current, hand = s.players[p].hand, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final same = hand.where((c) => c.value == s.claim).firstOrNull;
    if (s.claim > 0 && same == null) {
      _doubt(p, const {}, now);
    } else {
      final c = same ?? hand.first;
      _play(p, {
        'c': [c.code],
        'r': c.value,
      }, now);
    }
    s.players[p].timeouts = missed;
  }
}
