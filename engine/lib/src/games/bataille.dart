part of '../engine.dart';

/// La Bataille : chacun retourne sa carte, la plus forte emporte tout.
class BatailleEngine extends TableGame {
  BatailleEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    final s = state, n = s.players.length;
    // Paquets de même taille : les cartes en trop restent dans la boîte.
    final pool = s.draw.take(s.draw.length ~/ n * n).toList();
    s.draw = [];
    _dealAll(pool);
    _trick(now);
  }

  void _trick(int now) {
    final s = state;
    s
      ..turnNo += 1
      ..phase = Phase.turn
      ..fronts = [for (final _ in s.players) <GameCard>[]]
      ..faceDown = {}
      ..passed = {}
      ..waiting = s.activeSeats.toSet()
      ..current = s.activeSeats.first
      ..deadline = now + s.config.turnSeconds * 1000;
  }

  @override
  Set<int> get awaited => state.phase == Phase.turn ? state.waiting : const {};

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    if (a['a'] != 'flip') return 'unknownAction';
    if (state.phase != Phase.turn) return 'wrongPhase';
    if (!state.waiting.contains(p)) return 'notYourTurn';
    state.players[p].timeouts = 0;
    _flip(p, now);
    return null;
  }

  void _flip(int p, int now) {
    final s = state, hand = s.players[p].hand, front = s.fronts[p];
    if (front.isNotEmpty) {
      // Bataille : des cartes cachées d'abord, en gardant toujours une carte à retourner.
      for (var i = _rule(HouseRule.deepWar) ? 2 : 1; i > 0 && hand.length > 1; i--) {
        final c = hand.removeLast();
        front.add(c);
        s.faceDown.add(c.id);
      }
    }
    final c = hand.removeLast();
    front.add(c);
    s.waiting.remove(p);
    s.players[p].bump('played');
    _emit(GameEvent('flip', player: p, n: front.length, cards: [c]));
    if (s.waiting.isEmpty) _compare(now);
  }

  /// [GameState.passed] retient les joueurs écartés de la bataille en cours.
  void _compare(int now) {
    final s = state;
    final inIt = [
      for (final i in s.activeSeats)
        if (!s.passed.contains(i)) i,
    ];
    final best = inIt.map((i) => s.fronts[i].last.value).reduce(max);
    final top = inIt.where((i) => s.fronts[i].last.value == best).toList();
    if (top.length == 1) return _take(top.first, now);
    final able = top.where((i) => s.players[i].hand.isNotEmpty).toSet();
    if (able.length < 2) return _take(able.firstOrNull ?? top[rng.nextInt(top.length)], now);
    s
      ..waiting = able
      ..passed = {
        for (final i in s.activeSeats)
          if (!able.contains(i)) i,
      }
      ..deadline = now + s.config.turnSeconds * 1000;
    for (final i in able) {
      s.players[i].bump('wars');
    }
    _emit(GameEvent('war', n: best));
  }

  void _take(int w, int now) {
    final s = state;
    final won = [for (final f in s.fronts) ...f]..shuffle(rng);
    s.players[w].hand.insertAll(0, won);
    s
      ..fronts = []
      ..faceDown = {}
      ..passed = {};
    _emit(GameEvent('take', player: w, n: won.length));
    for (final i in s.activeSeats.toList()) {
      if (s.players[i].hand.isEmpty) _fall(i, 'empty');
    }
    if (!_over()) _trick(now);
  }

  @override
  int _timeScore(int i) => -state.players[i].hand.length - (state.fronts.isEmpty ? 0 : state.fronts[i].length);

  @override
  void _timeout(int now) {
    for (final p in state.waiting.toList()) {
      final missed = state.players[p].timeouts + 1;
      _emit(GameEvent('timeout', player: p));
      _flip(p, now);
      state.players[p].timeouts = missed;
    }
  }
}
