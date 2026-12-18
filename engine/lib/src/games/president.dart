part of '../engine.dart';

/// Le Président, avec un jeu de 52 cartes : monter, fermer le pli, finir premier.
class PresidentEngine extends TableGame {
  PresidentEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    final s = state, n = s.players.length;
    _dealAll(s.draw);
    if (s.config.hierarchy && prev.length == n) {
      // Le dernier ouvre, après avoir payé : 2 cartes, puis 1 pour l'avant-dernier.
      _tax(prev.first, prev.last, n >= 4 ? 2 : 1);
      if (n >= 4) _tax(prev[1], prev[n - 2], 1);
      s
        ..current = prev.last
        ..phase = Phase.exchange
        ..deadline = now + 25000;
      return;
    }
    // Première manche : la dame de cœur ouvre.
    s.current = s.players.indexWhere((p) => p.hand.any((c) => c.pip == Pip.heart && c.value == 12));
    _beginTurn(s.current, now);
  }

  int _force(GameCard c) => c.value == 2 ? 15 : c.value;

  void _tax(int high, int low, int n) {
    final hand = state.players[low].hand..sort((a, b) => _force(a).compareTo(_force(b)));
    final best = hand.sublist(hand.length - n);
    hand.removeRange(hand.length - n, hand.length);
    state.players[high].hand.addAll(best);
    state.exchanges.add([high, low, n]);
    _emit(GameEvent('tribute', player: low, target: high, n: n, private: best, privateTo: {low, high}));
  }

  @override
  String? _give(int p, Map<dynamic, dynamic> a, int now) {
    final s = state;
    if (s.phase != Phase.exchange) return 'wrongPhase';
    final i = s.exchanges.indexWhere((e) => e[0] == p);
    if (i < 0) return 'notYourTurn';
    final raw = a['c'];
    final cards = _pick(p, raw is String ? [raw] : raw);
    if (cards == null) return 'notInHand';
    if (cards.length != s.exchanges[i][2]) return 'giveCount';
    _return(i, cards, now);
    return null;
  }

  void _return(int i, List<GameCard> cards, int now) {
    final s = state, e = s.exchanges.removeAt(i);
    s.players[e[0]].hand.removeWhere(cards.contains);
    s.players[e[1]].hand.addAll(cards);
    _emit(GameEvent('tribute', player: e[0], target: e[1], n: cards.length, private: cards, privateTo: {e[0], e[1]}));
    if (s.exchanges.isEmpty) _beginTurn(s.current, now);
  }

  @override
  void _exchangeTimeout(int now) {
    final e = state.exchanges.first;
    final hand = List.of(state.players[e[0]].hand)..sort((a, b) => _force(a).compareTo(_force(b)));
    _return(0, hand.take(e[2]).toList(), now);
  }

  @override
  String? _play(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state, me = s.players[p];
    final cards = _pick(p, a['c']);
    if (cards == null) return 'notInHand';
    final err = checkPlay(s.table(), cards);
    if (err != null) return err;
    final v = cards.first.value, best = s.table().strength(v) == 15;
    final equal = s.pile.isNotEmpty && s.pile.last.first.value == v;
    _drop(p, cards);
    s
      ..pile.add(cards)
      ..lastPlayer = p;
    if (!s.config.passLocksOut) s.passed = {};
    _emit(GameEvent('play', player: p, n: cards.length, cards: cards));
    if (cards.length == 4 && _rule(HouseRule.revolution)) {
      s.revolutionUntil = s.revolution ? 0 : 1 << 30;
      me.bump('revolutions');
      _emit(GameEvent('event', player: p, key: 'revolution'));
    }
    if (me.hand.isEmpty) {
      if (v == 2 && _rule(HouseRule.twoLoses)) {
        _fall(p, 'two');
      } else {
        _win(p);
      }
      if (_over()) return null;
    }
    // Quatre cartes identiques à la suite, ou la plus forte : le pli est fermé.
    var same = 0;
    for (final x in s.pile.reversed.takeWhile((x) => x.first.value == v)) {
      same += x.length;
    }
    if (best && _rule(HouseRule.twoCloses) || same == 4 && cards.length < 4) {
      _trick(now);
    } else {
      _onward(now, skip: equal && _rule(HouseRule.equalSkips));
    }
    return null;
  }

  /// Le pli revient au dernier joueur à avoir posé, qui ouvre le suivant.
  void _trick(int now) {
    final s = state, w = s.lastPlayer;
    _clearPile();
    final leader = s.players[w].active ? w : _next(w);
    _emit(GameEvent('pileWon', player: w, target: leader));
    _beginTurn(leader, now);
  }

  void _onward(int now, {bool skip = false}) {
    final s = state;
    final l = [
      for (final i in _rotationFrom(_next(s.current)))
        if (i != s.lastPlayer && !s.passed.contains(i)) i,
    ];
    if (skip && l.isNotEmpty) {
      _emit(GameEvent('blocked', player: s.current, target: l.removeAt(0)));
    }
    if (l.isEmpty) {
      _trick(now);
    } else {
      _beginTurn(l.first, now);
    }
  }

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (state.pile.isEmpty) return 'mustLead';
    state.players[p].timeouts = 0;
    state.passed.add(p);
    _emit(GameEvent('pass', player: p));
    _onward(now);
    return null;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) => 'drawDisabled';

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    if (_pass(p, const {}, now) != null) {
      final t = s.table();
      final low = s.players[p].hand.reduce((a, b) => t.strength(b.value) < t.strength(a.value) ? b : a);
      _play(p, {
        'c': [low.code],
      }, now);
    }
    s.players[p].timeouts = missed;
  }
}
