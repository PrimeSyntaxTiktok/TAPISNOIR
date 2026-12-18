part of '../engine.dart';

/// Socle des vrais jeux : classement avec perdants d'office, tours et temps écoulé.
abstract class TableGame extends GameEngine {
  TableGame(super.state, super.rng) : super._();

  bool _rule(HouseRule r) => state.config.house.contains(r);

  /// Le joueur termine : meilleur rang encore libre.
  void _win(int i) {
    state.roundOrder.add(i);
    _rank(i, state.roundOrder.length);
  }

  /// Le joueur perd d'office : plus mauvais rang encore libre. La manche continue sans lui.
  void _fall(int i, String why) {
    state.fallen.add(i);
    _emit(GameEvent('fall', player: i, key: why));
    _rank(i, state.players.length - state.fallen.length + 1);
  }

  void _rank(int i, int r) {
    state.players[i]
      ..rank = r
      ..windowUntil = 0;
    _emit(GameEvent('finish', player: i, n: r));
  }

  /// Termine la manche s'il ne reste qu'un joueur. Renvoie `true` si c'est fini.
  bool _over() {
    final rest = state.activeSeats.toList();
    if (rest.length > 1) return false;
    if (rest.length == 1) _win(rest.first);
    _close();
    return true;
  }

  void _close() {
    state
      ..roundOrder = [...state.roundOrder, ...state.fallen.reversed]
      ..debt = 0
      ..debtValue = 0
      ..waiting = {};
    _endRound();
  }

  /// Plus petit = mieux classé quand le temps est écoulé.
  int _timeScore(int i) => state.players[i].hand.length * 1000 + state.players[i].hand.fold(0, (a, c) => a + c.weight);

  @override
  void _finishByTime() {
    final order = _rotationFrom(state.current);
    final sorted = List.of(order)
      ..sort((a, b) {
        final r = _timeScore(a).compareTo(_timeScore(b));
        return r != 0 ? r : order.indexOf(a).compareTo(order.indexOf(b));
      });
    sorted.forEach(_win);
    _close();
  }

  /// Classe les sièges d'après [score] (plus petit = mieux) et termine la manche.
  void _rankBy(int Function(int) score) {
    final order = List.generate(state.players.length, (i) => i)
      ..sort((a, b) {
        final r = score(a).compareTo(score(b));
        return r != 0 ? r : a.compareTo(b);
      });
    order.forEach(_win);
    _close();
  }

  /// Distribue toutes les cartes [pool], une par une.
  void _dealAll(List<GameCard> pool) {
    final n = state.players.length, each = (pool.length / n).ceil();
    final first = rng.nextInt(n);
    for (var k = 0; pool.isNotEmpty; k++) {
      state.players[(first + k) % n].hand.add(pool.removeLast());
    }
    _emit(GameEvent('deal', n: each));
  }

  /// Cartes de la main désignées par leurs codes, ou `null`.
  List<GameCard>? _pick(int p, dynamic raw) {
    if (raw is! List || raw.isEmpty || raw.length > 8 || raw.toSet().length != raw.length) return null;
    final cards = <GameCard>[];
    for (final r in raw) {
      final i = state.players[p].hand.indexWhere((c) => c.code == r);
      if (i < 0) return null;
      cards.add(state.players[p].hand[i]);
    }
    return cards;
  }

  void _drop(int p, List<GameCard> cards) {
    state.players[p]
      ..hand.removeWhere(cards.contains)
      ..timeouts = 0
      ..bump('played', cards.length);
    if (cards.length > 1) state.players[p].bump('combos');
    if (cards.length == 4) state.players[p].bump('quads');
  }
}
