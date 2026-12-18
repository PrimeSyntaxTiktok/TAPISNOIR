part of '../engine.dart';

/// Socle des jeux de plateau à deux : chacun son tour, le perdant commence la manche suivante.
abstract class DuelGame extends TableGame {
  DuelGame(super.state, super.rng);

  /// Siège qui a commencé la manche.
  int get _starter => state.info['st'] ?? 0;

  void _startDuel(List<int> prev, int now) {
    final first = prev.length == 2 ? prev.last : rng.nextInt(2);
    state.info['st'] = first;
    _beginTurn(first, now);
  }

  void _end(int winner) {
    _win(winner);
    _win(1 - winner);
    _close();
  }

  /// Égalité : avantage à celui qui jouait en second.
  void _tie() => _end(1 - _starter);

  void _mark(int from, int to) {
    state.info['mf'] = from;
    state.info['mt'] = to;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) => 'drawDisabled';

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) => 'cannotPass';
}

// ---------------------------------------------------------------- Dames

/// Dames internationales : prise obligatoire et majoritaire, dames volantes.
/// Plateau dans [GameState.horses] (voir [damesStart]).
class DamesEngine extends DuelGame {
  DamesEngine(super.state, super.rng);

  /// Coups sans prise ni pion avancé avant de départager au matériel.
  static const int quietLimit = 50;

  @override
  void _setup(List<int> prev, int now) {
    state.horses = damesStart();
    state.info
      ..remove('mf')
      ..remove('mt')
      ..['q'] = 0;
    _startDuel(prev, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (a['a'] != 'move') return 'unknownAction';
    final raw = a['path'];
    if (raw is! List || raw.length < 2 || raw.any((x) => x is! int)) return 'badTarget';
    final path = raw.cast<int>();
    final legal = damesMoves(state.horses, p);
    final i = legal.indexWhere((m) => _same(m.path, path));
    if (i < 0) return legal.any((m) => m.taken.isNotEmpty) ? 'mustCapture' : 'badMove';
    state.players[p].timeouts = 0;
    _move(p, legal[i], now);
    return null;
  }

  static bool _same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _move(int p, DamesMove m, int now) {
    final s = state, b = s.horses, from = m.path.first, to = m.path.last;
    final man = !damesKing(b[from ~/ damesN][from % damesN]);
    damesApply(b, m);
    s.lastPlayer = p;
    _mark(from, to);
    s.players[p].bump('played');
    _emit(GameEvent('move', player: p, target: to, n: from));
    if (m.taken.isNotEmpty) {
      s.players[p].bump('jumps', m.taken.length);
      _emit(GameEvent('take', player: p, n: m.taken.length));
    }
    if (man && damesKing(b[to ~/ damesN][to % damesN])) {
      s.players[p].bump('kings');
      _emit(GameEvent('crown', player: p, target: to));
    }
    s.info['q'] = m.taken.isNotEmpty || man ? 0 : (s.info['q'] ?? 0) + 1;
    if (damesMoves(b, 1 - p).isEmpty) {
      _end(p);
      return;
    }
    if (s.info['q']! >= quietLimit) {
      _emit(GameEvent('event', key: 'quiet'));
      _byMaterial();
      return;
    }
    _beginTurn(1 - p, now);
  }

  void _byMaterial() {
    final a = damesMaterial(state.horses, 0), b = damesMaterial(state.horses, 1);
    a == b ? _tie() : _end(a > b ? 0 : 1);
  }

  @override
  void _finishByTime() => _byMaterial();

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final l = damesMoves(s.horses, p);
    _move(p, l[rng.nextInt(l.length)], now);
    s.players[p].timeouts = missed;
  }
}

// ---------------------------------------------------------------- Reversi

/// Reversi : on encadre les pions adverses pour les retourner ; le plus de pions gagne.
class ReversiEngine extends DuelGame {
  ReversiEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    state.horses = reversiStart();
    state.info
      ..remove('mf')
      ..remove('mt');
    _startDuel(prev, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (a['a'] != 'drop') return 'unknownAction';
    final k = a['k'];
    if (k is! int || k < 0 || k >= reversiN * reversiN) return 'badTarget';
    if (reversiFlips(state.horses, k ~/ reversiN, k % reversiN, p + 1).isEmpty) return 'badMove';
    state.players[p].timeouts = 0;
    _put(p, k, now);
    return null;
  }

  void _put(int p, int k, int now) {
    final s = state, b = s.horses, flips = reversiFlips(b, k ~/ reversiN, k % reversiN, p + 1);
    b[k ~/ reversiN][k % reversiN] = p + 1;
    for (final f in flips) {
      b[f ~/ reversiN][f % reversiN] = p + 1;
    }
    s.lastPlayer = p;
    _mark(k, k);
    s.players[p]
      ..bump('played')
      ..bump('flips', flips.length);
    _emit(GameEvent('drop', player: p, target: k, n: flips.length));
    if (reversiMoves(b, 2 - p).isNotEmpty) {
      _beginTurn(1 - p, now);
    } else if (reversiMoves(b, p + 1).isNotEmpty) {
      _emit(GameEvent('pass', player: 1 - p));
      _beginTurn(p, now);
    } else {
      _byCount();
    }
  }

  void _byCount() {
    final a = reversiCount(state.horses, 1), b = reversiCount(state.horses, 2);
    if (a != b) {
      final w = a > b ? 0 : 1;
      if (reversiCount(state.horses, 2 - w) == 0) state.players[w].bump('wipeouts');
      _end(w);
    } else {
      _tie();
    }
  }

  @override
  void _finishByTime() => _byCount();

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final l = reversiMoves(s.horses, p + 1);
    _put(p, l[rng.nextInt(l.length)], now);
    s.players[p].timeouts = missed;
  }
}

// ---------------------------------------------------------------- Morpion

/// Morpion : grille 15 × 15, le premier qui aligne cinq pions gagne la manche.
class MorpionEngine extends DuelGame {
  MorpionEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    state.horses = [for (var r = 0; r < morpionN; r++) List.filled(morpionN, 0)];
    state.info.removeWhere((k, _) => k.startsWith('ln') || k == 'mf' || k == 'mt');
    _startDuel(prev, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (a['a'] != 'drop') return 'unknownAction';
    final k = a['k'];
    if (k is! int || k < 0 || k >= morpionN * morpionN) return 'badTarget';
    if (state.horses[k ~/ morpionN][k % morpionN] != 0) return 'taken';
    state.players[p].timeouts = 0;
    _put(p, k, now);
    return null;
  }

  void _put(int p, int k, int now) {
    final s = state, r = k ~/ morpionN, c = k % morpionN;
    s.horses[r][c] = p + 1;
    s.lastPlayer = p;
    _mark(k, k);
    s.players[p].bump('played');
    _emit(GameEvent('drop', player: p, target: k));
    final line = morpionLine(s.horses, r, c);
    if (line.isNotEmpty) {
      for (var i = 0; i < line.length; i++) {
        s.info['ln$i'] = line[i];
      }
      s.players[p].bump('fives');
      _emit(GameEvent('line', player: p, n: line.length));
      _end(p);
      return;
    }
    if (s.horses.every((row) => !row.contains(0))) {
      _emit(GameEvent('event', key: 'full'));
      _tie();
      return;
    }
    _beginTurn(1 - p, now);
  }

  @override
  void _finishByTime() => _tie();

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    _put(p, morpionFallback(s.horses, rng), now);
    s.players[p].timeouts = missed;
  }
}

/// Case libre près des pions déjà posés (ou le centre si la grille est vide).
int morpionFallback(List<List<int>> b, Random rng) {
  final near = <int>[], free = <int>[];
  for (var r = 0; r < morpionN; r++) {
    for (var c = 0; c < morpionN; c++) {
      if (b[r][c] != 0) continue;
      free.add(r * morpionN + c);
      var n = false;
      for (var y = r - 1; y <= r + 1 && !n; y++) {
        for (var x = c - 1; x <= c + 1 && !n; x++) {
          n = y >= 0 && y < morpionN && x >= 0 && x < morpionN && b[y][x] != 0;
        }
      }
      if (n) near.add(r * morpionN + c);
    }
  }
  if (free.length == morpionN * morpionN) return (morpionN ~/ 2) * morpionN + morpionN ~/ 2;
  final l = near.isEmpty ? free : near;
  return l[rng.nextInt(l.length)];
}

// ---------------------------------------------------------------- Bataille navale

/// Bataille navale : chacun tire sur la flotte adverse ; touché, on rejoue.
/// [GameState.horses] tient les deux flottes (une liste de 100 cases par siège).
class NavaleEngine extends DuelGame {
  NavaleEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    state.horses = [navalePlace(rng), navalePlace(rng)];
    state.info
      ..remove('mf')
      ..remove('mt');
    _startDuel(prev, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (a['a'] != 'fire') return 'unknownAction';
    final k = a['k'];
    if (k is! int || k < 0 || k >= navaleN * navaleN) return 'badTarget';
    if (state.horses[1 - p][k] >= 10) return 'taken';
    state.players[p].timeouts = 0;
    _fire(p, k, now);
    return null;
  }

  void _fire(int p, int k, int now) {
    final s = state, b = s.horses[1 - p], ship = b[k];
    b[k] += 10;
    s.lastPlayer = p;
    _mark(1 - p, k);
    s.players[p].bump('played');
    if (ship == 0) {
      _emit(GameEvent('miss', player: p, target: k));
      _beginTurn(1 - p, now);
      return;
    }
    s.players[p].bump('hits');
    _emit(GameEvent('hit', player: p, target: k, n: ship));
    if (navaleSunk(b, ship)) {
      s.players[p].bump('sunk');
      _emit(GameEvent('sunk', player: p, target: k, n: ship));
    }
    if (!navaleAfloat(b)) {
      _end(p);
      return;
    }
    _beginTurn(p, now);
  }

  /// Le temps est écoulé : la flotte la moins touchée gagne.
  @override
  void _finishByTime() {
    int left(int i) => state.horses[i].where((x) => x > 0 && x < 10).length;
    final a = left(0), b = left(1);
    a == b ? _tie() : _end(a > b ? 0 : 1);
  }

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final free = [for (var k = 0; k < navaleN * navaleN; k++) if (s.horses[1 - p][k] < 10) k];
    _fire(p, free[rng.nextInt(free.length)], now);
    s.players[p].timeouts = missed;
  }
}

// ---------------------------------------------------------------- Yams

/// Yams : cinq dés, trois lancers par tour, treize cases à remplir chacun.
/// Feuilles dans [GameState.horses] (−1 = case vide), dés dans `info` (`d0`…`d4`, `rl` lancers faits).
class YamsEngine extends TableGame {
  YamsEngine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    final n = state.players.length;
    state.horses = [for (var i = 0; i < n; i++) List.filled(yamsCats, -1)];
    final first = prev.isNotEmpty ? prev.last : rng.nextInt(n);
    _turn(first, now);
  }

  void _turn(int p, int now) {
    for (var i = 0; i < 5; i++) {
      state.info['d$i'] = 0;
    }
    state.info['rl'] = 0;
    _beginTurn(p, now);
  }

  List<int> get _dice => [for (var i = 0; i < 5; i++) state.info['d$i'] ?? 0];

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    final rl = state.info['rl'] ?? 0;
    switch (a['a']) {
      case 'roll':
        if (rl >= 3) return 'noRollLeft';
        final keep = a['h'] is int ? a['h'] as int : 0;
        if (keep < 0 || keep > 31 || (rl > 0 && keep == 31)) return 'badTarget';
        state.players[p].timeouts = 0;
        _roll(p, rl == 0 ? 0 : keep);
        return null;
      case 'score':
        final k = a['k'];
        if (rl == 0) return 'mustRoll';
        if (k is! int || k < 0 || k >= yamsCats || state.horses[p][k] >= 0) return 'badTarget';
        state.players[p].timeouts = 0;
        _score(p, k, now);
        return null;
    }
    return 'unknownAction';
  }

  void _roll(int p, int keep) {
    final s = state;
    for (var i = 0; i < 5; i++) {
      if (keep & (1 << i) == 0) s.info['d$i'] = 1 + rng.nextInt(6);
    }
    s.info['rl'] = (s.info['rl'] ?? 0) + 1;
    s.info['hd'] = keep;
    _emit(GameEvent('roll', player: p, n: s.info['rl']!));
  }

  void _score(int p, int k, int now) {
    final s = state, pts = yamsScore(_dice, k), sheet = s.horses[p];
    final before = yamsUpper(sheet);
    sheet[k] = pts;
    s.lastPlayer = p;
    s.players[p].bump('played');
    if (k == 11 && pts > 0) s.players[p].bump('yams');
    if (before < yamsBonusAt && yamsUpper(sheet) >= yamsBonusAt) s.players[p].bump('bonus');
    _emit(GameEvent('score', player: p, target: k, n: pts));
    final n = s.players.length;
    if (s.horses.every((h) => !h.contains(-1))) {
      _byTotal();
      return;
    }
    _turn((p + 1) % n, now);
  }

  void _byTotal() => _rankBy((i) => -yamsTotal(state.horses[i]));

  @override
  void _finishByTime() => _byTotal();

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    if ((s.info['rl'] ?? 0) == 0) _roll(p, 0);
    _score(p, yamsBest(s.horses[p], _dice), now);
    s.players[p].timeouts = missed;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) => 'drawDisabled';

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) => 'cannotPass';
}
