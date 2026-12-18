part of '../engine.dart';

/// Puissance 4 : deux joueurs, sept colonnes, le premier qui aligne quatre jetons gagne.
/// La grille est dans [GameState.horses] (0 vide, 1 et 2 pour les sièges 0 et 1).
class Puissance4Engine extends TableGame {
  Puissance4Engine(super.state, super.rng);

  @override
  void _setup(List<int> prev, int now) {
    final s = state;
    s.horses = [for (var r = 0; r < p4Rows; r++) List.filled(p4Cols, 0)];
    // Le perdant de la manche précédente commence.
    final first = prev.length == 2 ? prev.last : rng.nextInt(2);
    s.info['st'] = first;
    _beginTurn(first, now);
  }

  @override
  String? _act(int p, Map<dynamic, dynamic> a, int now) {
    final g = _guardTurn(p, a);
    if (g != null) return g;
    if (a['a'] != 'drop') return 'unknownAction';
    final k = a['k'];
    if (k is! int) return 'badTarget';
    if (p4Drop(state.horses, k) < 0) return 'columnFull';
    state.players[p].timeouts = 0;
    _dropIn(p, k, now);
    return null;
  }

  void _dropIn(int p, int k, int now) {
    final s = state, r = p4Drop(s.horses, k);
    s.horses[r][k] = p + 1;
    s.lastPlayer = p;
    s.players[p].bump('played');
    _emit(GameEvent('drop', player: p, target: r, n: k));
    final line = p4Line(s.horses, r, k);
    if (line.isNotEmpty) {
      for (var i = 0; i < line.length; i++) {
        s.info['ln$i'] = line[i].$1 * p4Cols + line[i].$2;
      }
      s.players[p].bump('fours');
      _emit(GameEvent('line', player: p, n: line.length));
      _end(p);
      return;
    }
    if (s.horses.first.every((x) => x != 0)) {
      // Grille pleine : avantage à celui qui jouait en second.
      _emit(GameEvent('event', key: 'full'));
      _end(1 - (s.info['st'] ?? 0));
      return;
    }
    _beginTurn(1 - p, now);
  }

  void _end(int winner) {
    _win(winner);
    _win(1 - winner);
    _close();
  }

  @override
  void _finishByTime() => _end(1 - (state.info['st'] ?? 0));

  @override
  void _timeout(int now) {
    final s = state, p = s.current, missed = s.players[p].timeouts + 1;
    _emit(GameEvent('timeout', player: p));
    final cols = [for (final c in const [3, 2, 4, 1, 5, 0, 6]) if (p4Drop(s.horses, c) >= 0) c];
    _dropIn(p, cols.first, now);
    s.players[p].timeouts = missed;
  }

  @override
  String? _drawAction(int p, Map<dynamic, dynamic> a, int now) => 'drawDisabled';

  @override
  String? _pass(int p, Map<dynamic, dynamic> a, int now) => 'cannotPass';
}
