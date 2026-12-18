part of '../engine.dart';

/// Le Rami : deux jeux et quatre jokers, treize cartes chacun. On pioche, on pose ses
/// combinaisons (51 points pour ouvrir), on défausse. Le premier à vider sa main gagne.
class RamiEngine extends TableGame {
  RamiEngine(super.state, super.rng);

  static const int openPoints = 51, handCards = 13;

  bool _opened(int p) => state.info['o$p'] == 1;
  bool get _drew => state.info['dr'] == 1;

  @override
  void _setup(List<int> prev, int now) {
    final s = state;
    for (var k = 0; k < handCards; k++) {
      for (final p in s.players) {
        p.hand.add(s.draw.removeLast());
      }
    }
    s.discard = [s.draw.removeLast()];
    _emit(GameEvent('deal', n: handCards));
    _turn(rng.nextInt(s.players.length), now);
  }

  void _turn(int p, int now) {
    state.info
      ..remove('dr')
      ..remove('tk');
    _beginTurn(p, now);
    state.deadline = now + state.config.turnSeconds * 1000;
  }

  GameCard? _fromDeck() {
    final s = state;
    if (s.draw.isEmpty) {
      if (s.discard.length < 2) return null;
      final top = s.discard.removeLast();
      s
        ..draw = (s.discard..shuffle(rng))
        ..discard = [top];
      _emit(GameEvent('reshuffle', n: s.draw.length));
    }
    return s.draw.removeLast();
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    return switch (a['a']) {
      'draw' => _pickUp(p, false, now),
      'take' => _pickUp(p, true, now),
      'meld' => _meld(p, a['m'], now),
      'add' => _add(p, a['k'], a['c'], now),
      'play' => _discard(p, a['c'], now),
      _ => 'unknownAction',
    };
  }

  String? _pickUp(int p, bool discard, int now) {
    final s = state;
    if (_drew) return 'alreadyDrew';
    final c = discard ? (s.discard.isEmpty ? null : s.discard.removeLast()) : _fromDeck();
    if (c == null) return 'emptyDraw';
    s.players[p]
      ..hand.add(c)
      ..timeouts = 0
      ..bump('drawn');
    s.drawnIds = {c.id};
    s.info['dr'] = 1;
    if (discard) s.info['tk'] = c.id;
    _emit(discard ? GameEvent('pickDiscard', player: p, cards: [c]) : GameEvent('draw', player: p, n: 1, private: [c], privateTo: {p}));
    return null;
  }

  String? _meld(int p, dynamic raw, int now) {
    final s = state, me = s.players[p];
    if (!_drew) return 'mustDraw';
    if (raw is! List || raw.isEmpty || raw.length > 6) return 'badMeld';
    final melds = <List<GameCard>>[], used = <int>{};
    for (final r in raw) {
      final cards = _pickMany(p, r);
      if (cards == null || cards.any((c) => !used.add(c.id))) return 'notInHand';
      final m = arrangeMeld(cards);
      if (m == null) return 'badMeld';
      melds.add(m);
    }
    if (!_opened(p) && melds.fold(0, (a, m) => a + meldScore(m)) < openPoints) return 'openTooLow';
    final first = !_opened(p);
    me
      ..hand.removeWhere((c) => used.contains(c.id))
      ..timeouts = 0
      ..bump('melds', melds.length);
    s
      ..pile.addAll(melds)
      ..info['o$p'] = 1;
    _emit(GameEvent('meld', player: p, n: melds.length, key: first ? 'open' : null, cards: [for (final m in melds) ...m]));
    _maybeOut(p, now, rami: first);
    return null;
  }

  String? _add(int p, dynamic k, dynamic raw, int now) {
    final s = state, me = s.players[p];
    if (!_drew) return 'mustDraw';
    if (!_opened(p)) return 'notOpened';
    if (k is! int || k < 0 || k >= s.pile.length) return 'badTarget';
    final cards = _pickMany(p, raw);
    if (cards == null) return 'notInHand';
    final m = arrangeMeld([...s.pile[k], ...cards]);
    if (m == null) return 'badMeld';
    me
      ..hand.removeWhere(cards.contains)
      ..timeouts = 0
      ..bump('layoffs', cards.length);
    s.pile[k] = m;
    _emit(GameEvent('layoff', player: p, target: k, n: cards.length, cards: cards));
    _maybeOut(p, now);
    return null;
  }

  String? _discard(int p, dynamic raw, int now) {
    final s = state, me = s.players[p];
    if (!_drew) return 'mustDraw';
    final cards = _pick(p, raw);
    if (cards == null || cards.length != 1) return 'notInHand';
    final c = cards.first;
    if (c.id == s.info['tk'] && me.hand.length > 1) return 'sameCard';
    me
      ..hand.remove(c)
      ..timeouts = 0
      ..bump('played');
    s.discard.add(c);
    _emit(GameEvent('play', player: p, n: 1, cards: [c]));
    if (_maybeOut(p, now)) return null;
    _turn((p + 1) % s.players.length, now);
    return null;
  }

  /// Comme [_pick], sans limite de nombre (une suite peut être longue).
  List<GameCard>? _pickMany(int p, dynamic raw) {
    if (raw is! List || raw.isEmpty || raw.length > 14 || raw.toSet().length != raw.length) return null;
    final hand = state.players[p].hand, out = <GameCard>[];
    for (final r in raw) {
      final i = hand.indexWhere((c) => c.code == r);
      if (i < 0) return null;
      out.add(hand[i]);
    }
    return out;
  }

  int _penalty(int i) => state.players[i].hand.fold(0, (a, c) => a + ramiPenalty(c));

  bool _maybeOut(int p, int now, {bool rami = false}) {
    final s = state;
    if (s.players[p].hand.isNotEmpty) return false;
    s.players[p].bump('outs');
    if (rami) {
      s.players[p].bump('ramis');
      _emit(GameEvent('event', player: p, key: 'rami'));
    }
    s.scores = [for (var i = 0; i < s.players.length; i++) _penalty(i)];
    _rankBy((i) => i == p ? -1 : s.scores[i]);
    return true;
  }

  @override
  void _finishByTime() {
    state.scores = [for (var i = 0; i < state.players.length; i++) _penalty(i)];
    _rankBy(_penalty);
  }

  @override
  void _timeout(int now) {
    final s = state, p = s.current, me = s.players[p], missed = me.timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    if (!_drew) _pickUp(p, false, now);
    final l = me.hand.where((c) => c.id != s.info['tk'] && !isJoker(c)).toList();
    final pool = l.isEmpty ? me.hand : l;
    final worst = pool.reduce((a, b) => ramiPenalty(b) > ramiPenalty(a) ? b : a);
    _discard(p, [worst.code], now);
    me.timeouts = missed;
  }
}
