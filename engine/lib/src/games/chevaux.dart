part of '../engine.dart';

/// Parcours : 56 cases communes, puis 6 marches jusqu'au centre.
const int horseLoop = 56, horseHome = 62;

/// Coin de départ de chaque siège (0 à 3) : à deux, on se fait face.
int horseCorner(int seat, int players) => players == 2 ? seat * 2 : seat;

/// Case commune occupée par un cheval, ou −1 à l'écurie et dans l'escalier.
int horseSquare(int seat, int players, int step) =>
    step < 1 || step > horseLoop ? -1 : (horseCorner(seat, players) * 14 + step - 1) % horseLoop;

/// Case d'arrivée du cheval avec ce dé, ou −1 si le coup est interdit.
int horseTarget(List<List<int>> horses, int seat, int horse, int die, {bool exact = true}) {
  final at = horses[seat][horse];
  if (at == horseHome) return -1;
  var to = at == 0 ? (die == 6 ? 1 : -1) : at + die;
  if (to > horseHome) to = exact ? -1 : horseHome;
  if (to < 0) return -1;
  // Deux chevaux de la même écurie ne partagent jamais une case.
  for (var i = 0; i < horses[seat].length; i++) {
    if (i != horse && to != horseHome && horses[seat][i] == to) return -1;
  }
  return to;
}

/// Chevaux jouables avec le dé lancé.
List<int> horseMoves(List<List<int>> horses, int seat, int die, {bool exact = true}) => [
  for (var i = 0; i < horses[seat].length; i++)
    if (horseTarget(horses, seat, i, die, exact: exact) > 0) i,
];

/// Les Petits chevaux.
class ChevauxEngine extends TableGame {
  ChevauxEngine(super.state, super.rng);

  bool get _exact => _rule(HouseRule.exactHome);

  @override
  void _setup(List<int> prev, int now) {
    state.horses = [for (final _ in state.players) List.filled(state.config.handSize, 0)];
    _fresh(rng.nextInt(state.players.length), now);
  }

  void _fresh(int p, int now) {
    state.die = 0;
    _beginTurn(p, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final s = state;
    switch (a['a']) {
      case 'roll':
        if (s.die > 0) return 'alreadyRolled';
        s.players[p].timeouts = 0;
        _roll(p, now);
        return null;
      case 'move':
        if (s.die == 0) return 'mustRoll';
        final h = a['h'];
        if (h is! int || h < 0 || h >= s.horses[p].length) return 'badTarget';
        final to = horseTarget(s.horses, p, h, s.die, exact: _exact);
        if (to < 0) return 'cannotMove';
        s.players[p].timeouts = 0;
        _move(p, h, to, now);
        return null;
    }
    return 'unknownAction';
  }

  void _roll(int p, int now) {
    final s = state;
    s.die = 1 + rng.nextInt(6);
    _emit(GameEvent('roll', player: p, n: s.die));
    if (s.die == 6) s.players[p].bump('sixes');
    final moves = horseMoves(s.horses, p, s.die, exact: _exact);
    if (moves.isEmpty) {
      _emit(GameEvent('pass', player: p, key: 'stuck'));
      _after(p, now);
    } else if ({for (final m in moves) s.horses[p][m]}.length == 1) {
      // Un seul choix (ou plusieurs chevaux à l'écurie) : il avance tout seul.
      _move(p, moves.first, horseTarget(s.horses, p, moves.first, s.die, exact: _exact), now);
    } else {
      s.deadline = now + s.config.turnSeconds * 1000;
    }
  }

  void _move(int p, int h, int to, int now) {
    final s = state, n = s.players.length, from = s.horses[p][h];
    s.horses[p][h] = to;
    s.players[p].bump('played');
    _emit(GameEvent('move', player: p, target: h, n: to, key: '$from'));
    final square = horseSquare(p, n, to);
    for (var o = 0; o < n && square >= 0; o++) {
      if (o == p) continue;
      for (var i = 0; i < s.horses[o].length; i++) {
        if (horseSquare(o, n, s.horses[o][i]) != square) continue;
        _emit(GameEvent('capture', player: p, target: o, n: i, key: '${s.horses[o][i]}'));
        s.horses[o][i] = 0;
        s.players[p].bump('captures');
      }
    }
    if (to == horseHome) {
      _emit(GameEvent('home', player: p, n: h));
      if (s.horses[p].every((x) => x == horseHome)) {
        _win(p);
        if (_over()) return;
      }
    }
    _after(p, now);
  }

  /// Un six rejoue.
  void _after(int p, int now) => _fresh(state.die == 6 && state.players[p].active ? p : _next(p), now);

  @override
  int _timeScore(int i) => -state.horses[i].fold(0, (a, b) => a + b);

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1, turn = s.turnNo;
    _emit(GameEvent('timeout', player: p));
    if (s.die == 0) _roll(p, now);
    if (s.phase == Phase.turn && s.turnNo == turn && s.die > 0) {
      final h = horseMoves(s.horses, p, s.die, exact: _exact).first;
      _move(p, h, horseTarget(s.horses, p, h, s.die, exact: _exact), now);
    }
    s.players[p].timeouts = missed;
  }
}
