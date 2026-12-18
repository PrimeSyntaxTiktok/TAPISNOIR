part of '../engine.dart';

/// Le +15 et le 8 américain : même couleur ou même symbole, effets et cartes qui se cumulent.
class MatchEngine extends TableGame {
  MatchEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    final s = state, seats = s.activeSeats.toList();
    for (var i = 0; i < s.config.handSize; i++) {
      for (final p in seats) {
        s.players[p].hand.add(s.draw.removeLast());
      }
    }
    _emit(GameEvent('deal', n: s.config.handSize));
    // La première carte retournée est toujours une carte sans effet.
    final k = s.draw.lastIndexWhere((c) {
      final e = effectOf(c);
      return c.special == null && e.draw == 0 && !e.skip && !e.turn && !e.again && !e.wild;
    });
    final first = s.draw.removeAt(k);
    s.pile = [
      [first],
    ];
    _emit(GameEvent('flipFirst', cards: [first]));
    _turn(seats[rng.nextInt(seats.length)], now);
  }

  bool _canAnswer(int p) => _rule(HouseRule.stack) && state.players[p].hand.any((c) => effectOf(c).draw == state.debtValue);

  /// Tour de [p] ; une dette sans réponse possible se paie tout de suite.
  void _turn(int p, int now) {
    _beginTurn(p, now);
    if (state.debt > 0 && !_canAnswer(p)) _pay(now);
  }

  void _pay(int now) {
    final s = state, p = s.current, n = s.debt, two = s.config.game == Game.quinze && s.debtValue == 2;
    s
      ..debt = 0
      ..debtValue = 0;
    _draw(p, n);
    _emit(GameEvent('attackHit', player: s.lastPlayer, target: p, n: n));
    // +15 : après un +2, on joue quand même (ou on passe). Après un +4 et plus, le tour est perdu.
    if (two && hasLegalPlay(s.table(), s.players[p].hand)) {
      _beginTurn(p, now);
      s.drawnIds = {for (final c in s.players[p].hand) c.id};
      return;
    }
    _turn(_next(p), now);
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
    // La carte qui passe sur la table part en premier ; la dernière posée donne la couleur.
    final k = cards.indexWhere((y) => checkPlay(s.table(), [y]) == null);
    if (k > 0) cards.insert(0, cards.removeAt(k));
    final x = cards.first, e = effectOf(x);
    final suit = a['s'], chosen = suit is int && suit >= 0 && suit <= 3;
    if (e.wild && !chosen && me.hand.length > 1) return 'needSuit';
    if (a['call'] == true && me.hand.length - cards.length == 1) _call(p, now);
    _drop(p, cards);
    s
      ..pile.add(cards)
      ..asked = e.wild ? (chosen ? suit : rng.nextInt(4)) : -1
      ..lastPlayer = p;
    while (s.pile.length > 5) {
      s.discard.addAll(s.pile.removeAt(0));
    }
    if (e.draw > 0) me.bump('attacks');
    if (e.draw > 0 && s.debt > 0) me.bump('stacks');
    if (e.draw >= 6) me.bump('bigPlus');
    if (e.draw >= 15) me.bump('plus15');
    if (e.draw > 0 || e.skip || e.turn || e.wild || e.again) me.bump('powers');
    _emit(GameEvent('play', player: p, n: cards.length, cards: cards, key: e.wild ? '${s.asked}' : null));
    if (e.draw > 0) {
      s
        ..debt += e.draw
        ..debtValue = e.draw;
    }
    if (me.hand.isEmpty) {
      if (x.black && _rule(HouseRule.blackLoses)) {
        _fall(p, 'black');
      } else {
        _win(p);
      }
      if (_over()) return null;
    }
    _openWindow(p, now);
    if (e.turn) {
      s.direction = -s.direction;
      _emit(GameEvent('reverse', player: p, n: s.direction));
    }
    if (e.draw > 0) _emit(GameEvent('attack', player: p, target: _next(p), n: s.debt));
    if (me.active && (e.again || (e.turn && s.activeSeats.length == 2))) {
      _turn(p, now);
    } else if (e.skip) {
      final victim = _next(p);
      _emit(GameEvent('blocked', player: p, target: victim));
      _turn(_next(victim), now);
    } else {
      _turn(_next(p), now);
    }
    return null;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state, me = s.players[p];
    if (s.drawnIds.isNotEmpty) return 'alreadyDrew';
    me.timeouts = 0;
    if (s.debt > 0) {
      _pay(now);
      return null;
    }
    final tries = _rule(HouseRule.keepDrawing) ? 10 : 1;
    for (var i = 0; i < tries; i++) {
      if (_draw(p, 1) == 0) break;
      s.drawnIds = {me.hand.last.id};
      if (hasLegalPlay(s.table(), me.hand)) return null;
    }
    _emit(GameEvent('pass', player: p, key: 'drew'));
    _turn(_next(p), now);
    return null;
  }

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (state.drawnIds.isEmpty) return 'mustDraw';
    state.players[p].timeouts = 0;
    _emit(GameEvent('pass', player: p));
    _turn(_next(p), now);
    return null;
  }

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1, turn = s.turnNo;
    _emit(GameEvent('timeout', player: p));
    if (s.drawnIds.isEmpty) _drawAction(p, const {}, now);
    if (s.phase == Phase.turn && s.turnNo == turn) _pass(p, const {}, now);
    s.players[p].timeouts = missed;
  }
}
