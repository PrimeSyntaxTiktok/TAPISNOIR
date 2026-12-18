part of '../bots.dart';

/// Bots des jeux de plateau et de dés.
extension BoardBots on BotBrain {
  // ------------------------------------------------------------ Dames

  Map<String, dynamic> _damesTurn(GameView v) {
    final b = [for (final r in v.horses) List.of(r)], me = v.me;
    final moves = damesMoves(b, me)..sort((x, y) => y.taken.length.compareTo(x.taken.length));
    if (moves.length == 1 || _chance(30, 8, 0, 0)) return {'a': 'move', 'path': moves[rng.nextInt(moves.length)].path};
    final depth = const [1, 2, 3, 4][level.index];
    var best = moves.first, bestS = -1 << 30;
    for (final m in moves) {
      final c = [for (final r in b) List.of(r)];
      damesApply(c, m);
      final s = -_damesSearch(c, 1 - me, depth - 1, -(1 << 30), 1 << 30) + (_blur * 4).round();
      if (s > bestS) {
        best = m;
        bestS = s;
      }
    }
    return {'a': 'move', 'path': best.path};
  }

  int _damesSearch(List<List<int>> b, int who, int depth, int alpha, int beta) {
    final moves = damesMoves(b, who);
    if (moves.isEmpty) return -(1 << 20) - depth;
    if (depth <= 0) return _damesEval(b, who);
    var best = -1 << 30;
    for (final m in moves) {
      final c = [for (final r in b) List.of(r)];
      damesApply(c, m);
      final s = -_damesSearch(c, 1 - who, depth - 1, -beta, -alpha);
      if (s > best) best = s;
      if (best > alpha) alpha = best;
      if (alpha >= beta) break;
    }
    return best;
  }

  /// Matériel, avance des pions, centre et dernière rangée gardée.
  int _damesEval(List<List<int>> b, int who) {
    var s = 0;
    for (var r = 0; r < damesN; r++) {
      for (var c = 0; c < damesN; c++) {
        final x = b[r][c], o = damesOwner(x);
        if (o < 0) continue;
        var v = damesKing(x) ? 320 : 100;
        if (!damesKing(x)) {
          final adv = o == 0 ? 9 - r : r;
          v += adv * 4 + (adv == 0 ? 6 : 0);
        }
        if (c >= 3 && c <= 6 && r >= 3 && r <= 6) v += 6;
        s += o == who ? v : -v;
      }
    }
    return s;
  }

  // ------------------------------------------------------------ Reversi

  static const List<int> _reversiWeights = [
    120, -20, 20, 5, 5, 20, -20, 120, //
    -20, -40, -5, -5, -5, -5, -40, -20,
    20, -5, 15, 3, 3, 15, -5, 20,
    5, -5, 3, 3, 3, 3, -5, 5,
    5, -5, 3, 3, 3, 3, -5, 5,
    20, -5, 15, 3, 3, 15, -5, 20,
    -20, -40, -5, -5, -5, -5, -40, -20,
    120, -20, 20, 5, 5, 20, -20, 120,
  ];

  Map<String, dynamic> _reversiTurn(GameView v) {
    final b = [for (final r in v.horses) List.of(r)], me = v.me + 1;
    final moves = reversiMoves(b, me);
    if (moves.length == 1 || _chance(35, 10, 0, 0)) return {'a': 'drop', 'k': moves[rng.nextInt(moves.length)]};
    final depth = const [1, 2, 2, 3][level.index];
    var best = moves.first, bestS = -1 << 30;
    for (final k in moves) {
      final c = _reversiPlay(b, k, me);
      final s = -_reversiSearch(c, 3 - me, depth - 1, -(1 << 30), 1 << 30) + (_blur * 3).round();
      if (s > bestS) {
        best = k;
        bestS = s;
      }
    }
    return {'a': 'drop', 'k': best};
  }

  List<List<int>> _reversiPlay(List<List<int>> b, int k, int who) {
    final c = [for (final r in b) List.of(r)];
    for (final f in reversiFlips(c, k ~/ reversiN, k % reversiN, who)) {
      c[f ~/ reversiN][f % reversiN] = who;
    }
    c[k ~/ reversiN][k % reversiN] = who;
    return c;
  }

  int _reversiSearch(List<List<int>> b, int who, int depth, int alpha, int beta) {
    final moves = reversiMoves(b, who);
    if (depth <= 0 || moves.isEmpty) return _reversiEval(b, who, moves.length);
    var best = -1 << 30;
    for (final k in moves) {
      final s = -_reversiSearch(_reversiPlay(b, k, who), 3 - who, depth - 1, -beta, -alpha);
      if (s > best) best = s;
      if (best > alpha) alpha = best;
      if (alpha >= beta) break;
    }
    return best;
  }

  int _reversiEval(List<List<int>> b, int who, int mobility) {
    var s = 0, empty = 0;
    for (var k = 0; k < reversiN * reversiN; k++) {
      final x = b[k ~/ reversiN][k % reversiN];
      if (x == 0) empty++;
      if (x == who) s += _reversiWeights[k];
      if (x == 3 - who) s -= _reversiWeights[k];
    }
    // En fin de partie, seul le compte des pions importe.
    if (empty < 10) s += (reversiCount(b, who) - reversiCount(b, 3 - who)) * 12;
    return s + mobility * 6;
  }

  // ------------------------------------------------------------ Morpion

  Map<String, dynamic> _morpionTurn(GameView v) {
    final b = v.horses, me = v.me + 1;
    if (_chance(25, 6, 0, 0)) return {'a': 'drop', 'k': morpionFallback(b, rng)};
    var best = -1, bestS = -1.0;
    for (var r = 0; r < morpionN; r++) {
      for (var c = 0; c < morpionN; c++) {
        if (b[r][c] != 0) continue;
        final att = _morpionThreat(b, r, c, me), def = _morpionThreat(b, r, c, 3 - me);
        if (att == 0 && def == 0) continue;
        final s = att * 1.1 + def * const [.5, .8, .95, 1.0][level.index] + rng.nextDouble() * _noise;
        if (s > bestS) {
          best = r * morpionN + c;
          bestS = s;
        }
      }
    }
    return {'a': 'drop', 'k': best < 0 ? morpionFallback(b, rng) : best};
  }

  /// Force de la case pour [who] : longueur des lignes qu'elle prolonge et extrémités libres.
  double _morpionThreat(List<List<int>> b, int r, int c, int who) {
    var s = 0.0;
    for (final (dr, dc) in const [(0, 1), (1, 0), (1, 1), (1, -1)]) {
      var n = 1, open = 0;
      for (final d in const [1, -1]) {
        var y = r + dr * d, x = c + dc * d;
        while (y >= 0 && y < morpionN && x >= 0 && x < morpionN && b[y][x] == who) {
          n++;
          y += dr * d;
          x += dc * d;
        }
        if (y >= 0 && y < morpionN && x >= 0 && x < morpionN && b[y][x] == 0) open++;
      }
      if (n >= 5) {
        s += 100000;
      } else if (open > 0) {
        s += const [0, 1, 12, 120, 1500][n] * (open == 2 ? 4 : 1);
      }
    }
    return s;
  }

  // ------------------------------------------------------------ Bataille navale

  Map<String, dynamic> _navaleTurn(GameView v) {
    final b = v.horses[1 - v.me];
    final free = [for (var k = 0; k < navaleN * navaleN; k++) if (b[k] == 0) k];
    if (_chance(45, 12, 0, 0)) return {'a': 'fire', 'k': free[rng.nextInt(free.length)]};
    final heat = List.filled(navaleN * navaleN, 0.0);
    final hits = [for (var k = 0; k < b.length; k++) if (b[k] == 20) k];
    // Autour d'un navire coulé il n'y a que de l'eau.
    final banned = <int>{};
    for (var k = 0; k < b.length; k++) {
      if (b[k] > 10 && b[k] < 20) {
        for (var y = k ~/ navaleN - 1; y <= k ~/ navaleN + 1; y++) {
          for (var x = k % navaleN - 1; x <= k % navaleN + 1; x++) {
            if (y >= 0 && y < navaleN && x >= 0 && x < navaleN) banned.add(y * navaleN + x);
          }
        }
      }
    }
    for (var id = 1; id <= navaleShips.length; id++) {
      if (b.contains(10 + id)) continue;
      final len = navaleShips[id - 1];
      for (final down in const [false, true]) {
        for (var r = 0; r + (down ? len : 1) <= navaleN; r++) {
          for (var c = 0; c + (down ? 1 : len) <= navaleN; c++) {
            final cells = [for (var i = 0; i < len; i++) (r + (down ? i : 0)) * navaleN + c + (down ? 0 : i)];
            if (cells.any((x) => (b[x] != 0 && b[x] != 20) || (banned.contains(x) && b[x] == 0))) continue;
            final cover = cells.where((x) => b[x] == 20).length;
            if (hits.isNotEmpty && cover == 0) continue;
            for (final x in cells) {
              if (b[x] == 0) heat[x] += 1 + cover * 30;
            }
          }
        }
      }
    }
    var best = free.first, bestS = -1.0;
    for (final k in free) {
      final s = heat[k] + rng.nextDouble() * (_noise / 10);
      if (s > bestS) {
        best = k;
        bestS = s;
      }
    }
    return {'a': 'fire', 'k': best};
  }

  // ------------------------------------------------------------ Yams

  Map<String, dynamic> _yamsTurn(GameView v) {
    final sheet = v.horses[v.me], rl = v.info['rl'] ?? 0;
    final dice = [for (var i = 0; i < 5; i++) v.info['d$i'] ?? 0];
    if (rl == 0) return {'a': 'roll', 'h': 0};
    if (rl >= 3) return {'a': 'score', 'k': yamsBest(sheet, dice)};
    final sims = const [6, 16, 30, 48][level.index];
    var bestMask = 31, bestV = _yamsValue(sheet, dice) + const [8.0, 4.0, 2.0, 1.0][level.index];
    for (var mask = 0; mask < 31; mask++) {
      var total = 0.0;
      for (var t = 0; t < sims; t++) {
        final d = [for (var i = 0; i < 5; i++) mask & (1 << i) != 0 ? dice[i] : 1 + rng.nextInt(6)];
        total += _yamsValue(sheet, d);
      }
      final avg = total / sims + rng.nextDouble() * _noise / 4;
      if (avg > bestV) {
        bestV = avg;
        bestMask = mask;
      }
    }
    if (bestMask == 31) return {'a': 'score', 'k': yamsBest(sheet, dice)};
    return {'a': 'roll', 'h': bestMask};
  }

  double _yamsValue(List<int> sheet, List<int> d) {
    final k = yamsBest(sheet, d);
    final s = yamsScore(d, k);
    return (s * 4 - yamsPar[k] * 3 + (k < 6 && s >= (k + 1) * 3 ? 12 : 0)).toDouble();
  }
}
