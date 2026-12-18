part of 'game_screen.dart';

/// Dames, Reversi, Morpion, Bataille navale et Yams : plateaux, boutons et mise en scène.
const _boardGames = {Game.dames, Game.reversi, Game.morpion, Game.navale, Game.yams};

const Color _ivory = Color(0xFFF3E6C8), _ebony = Color(0xFF2B1F1A);
const Color _crossK = Color(0xFFFF3B5C), _noughtK = Color(0xFF3BA8FF);

/// Couleur des pièces de chacun, pour les puces et les bannières.
Color _pieceColor(Game g, int seat) => switch (g) {
  Game.dames => seat == 0 ? _ivory : const Color(0xFF8A6A58),
  Game.reversi => seat == 0 ? const Color(0xFF9AA3B8) : Colors.white,
  Game.morpion => seat == 0 ? _crossK : _noughtK,
  _ => seat == 0 ? C.red : C.blue,
};

String _yamsCat(int k) => switch (k) {
  0 => tr('As', 'Ones'),
  1 => tr('Deux', 'Twos'),
  2 => tr('Trois', 'Threes'),
  3 => tr('Quatre', 'Fours'),
  4 => tr('Cinq', 'Fives'),
  5 => tr('Six', 'Sixes'),
  6 => tr('Brelan', '3 of a kind'),
  7 => tr('Carré', '4 of a kind'),
  8 => 'Full',
  9 => tr('Petite suite', 'Sm. straight'),
  10 => tr('Grande suite', 'Lg. straight'),
  11 => 'Yams',
  _ => 'Chance',
};

String _shipName(int id) => switch (id) {
  1 => tr('PORTE-AVIONS', 'CARRIER'),
  2 => tr('CROISEUR', 'BATTLESHIP'),
  3 => tr('CONTRE-TORPILLEUR', 'DESTROYER'),
  4 => tr('SOUS-MARIN', 'SUBMARINE'),
  _ => tr('TORPILLEUR', 'PATROL BOAT'),
};

extension _BoardTables on GameScreenState {
  /// Plateau affiché : la copie locale animée si elle a la bonne forme, sinon la vue.
  List<List<int>> _grid(GameView v) => _horses.length == v.horses.length && (_horses.isEmpty || _horses.first.length == v.horses.first.length) ? _horses : v.horses;

  /// Siège dont on voit la flotte en petit (Bataille navale) : soi, ou le siège 0 pour un spectateur.
  int _viewer(GameView v) => max(v.me, 0);

  bool get _flipped => _v?.game == Game.dames && _v?.me == 1;

  /// Case affichée ↔ case du plateau : aux Dames, le siège 1 voit le plateau retourné.
  int _shown(int k, int n) => _flipped ? n * n - 1 - k : k;

  Rect _cell(Rect b, int n, int k) {
    final u = b.width / n, d = _shown(k, n);
    return Rect.fromLTWH(b.left + (d % n) * u, b.top + (d ~/ n) * u, u, u);
  }

  int? _hit(Rect b, int n, Offset local) {
    final u = b.width / n, c = local.dx ~/ u, r = local.dy ~/ u;
    if (c < 0 || c >= n || r < 0 || r >= n) return null;
    return _shown(r * n + c, n);
  }

  // ------------------------------------------------------------ Événements

  Future<bool> _boardEvent(GameEvent e, GameView next, void Function() commit) async {
    final g = _geo!, p = e.player;
    void sync() => _set(() => _horses = [for (final h in next.horses) List.of(h)]);
    switch (e.type) {
      case 'move':
        final b = _grid(_v!), from = e.n, to = e.target, x = b[from ~/ damesN][from % damesN];
        audio.play('play');
        _set(() {
          _horses = [for (final h in b) List.of(h)];
          _horses[from ~/ damesN][from % damesN] = 0;
          _slide = (from, to, x);
        });
        await _wait(300);
        // Pièces prises : elles disparaissent une à une.
        final taken = [
          for (var k = 0; k < damesN * damesN; k++)
            if (damesOwner(b[k ~/ damesN][k % damesN]) == 1 - p && next.horses[k ~/ damesN][k % damesN] == 0) k,
        ];
        for (final k in taken) {
          fx.burst(_cell(g.board, damesN, k).center, _pieceColor(Game.dames, 1 - p), n: 14, size: 4, kind: Bit.spark);
        }
        _set(() => _slide = null);
        sync();
      case 'take':
        audio
          ..play('attack')
          ..buzz(p == next.me ? 1 : 0);
        _tag(p, e.n > 1 ? '${tr('RAFLE', 'MULTI')} ×${e.n}' : tr('PRISE', 'CAPTURE'), C.gold);
        await _wait(250);
      case 'crown':
        audio.play('reward');
        fx.burst(_cell(g.board, damesN, e.target).center, C.gold, n: 30, kind: Bit.star, size: 5);
        _say(_Banner(tr('DAME !', 'KING!'), C.gold, sub: _name(p)), 1200);
        await _wait(500);
      case 'drop' when next.game == Game.reversi:
        final b = _grid(_v!), k = e.target;
        audio.play('play');
        _set(() {
          _horses = [for (final h in b) List.of(h)];
          _horses[k ~/ reversiN][k % reversiN] = p + 1;
        });
        await _wait(220);
        audio.play('flip', volume: .8);
        sync();
        if (e.n >= 5) _tag(p, '×${e.n}', C.gold);
        await _wait(320);
      case 'drop' when next.game == Game.morpion:
        audio.play('play');
        _set(() {
          _horses = [for (final h in _grid(_v!)) List.of(h)];
          _horses[e.target ~/ morpionN][e.target % morpionN] = p + 1;
        });
        await _wait(220);
      case 'line' when next.game == Game.morpion:
        audio.play('victory');
        for (var i = 0; i < 9; i++) {
          if (next.info['ln$i'] case final x?) fx.burst(_cell(g.board, morpionN, x).center, C.gold, n: 14, kind: Bit.star, size: 4);
        }
        _say(_Banner(tr('CINQ !', 'FIVE!'), _pieceColor(Game.morpion, p), big: true, sub: _name(p)), 1500);
        sync();
        await _wait(900);
      case 'pass' when next.game == Game.reversi:
        _say(_Banner(tr('AUCUN COUP', 'NO MOVE'), C.grey, sub: _name(p)), 1200);
        await _wait(600);
      case 'miss' || 'hit' || 'sunk':
        final fleet = 1 - p, rect = fleet == _viewer(next) ? g.board2 : g.board;
        final at = _cell(rect, navaleN, e.target).center;
        sync();
        if (e.type == 'miss') {
          audio.play('pass');
          fx.burst(at, const Color(0xFF9FD8FF), n: 16, kind: Bit.bubble, size: 4, speed: 140);
          await _wait(320);
        } else if (e.type == 'hit') {
          audio.play('attack');
          fx
            ..burst(at, const Color(0xFFFF8A1F), n: 22, kind: Bit.ember, size: 5)
            ..jolt(fleet == next.me ? .35 : .15);
          if (fleet == next.me) audio.buzz(1);
          _tag(p, tr('TOUCHÉ', 'HIT'), const Color(0xFFFF8A1F));
          await _wait(420);
        } else {
          audio.play('domination');
          fx
            ..burst(at, C.red, n: 40, kind: Bit.ember, size: 6)
            ..ring(at, C.red, rect.width * .25);
          _say(_Banner(tr('COULÉ !', 'SUNK!'), C.red, big: true, sub: _shipName(e.n)), 1500);
          await _wait(800);
        }
      case 'roll':
        audio.play('dice');
        _set(() => _tumble = true);
        await _wait(560);
        _set(() {
          _tumble = false;
          _held = next.info['hd'] ?? 0;
        });
      case 'score':
        final yams = e.target == 11 && e.n > 0;
        audio.play(yams ? 'victory' : 'select');
        if (yams) {
          fx.burst(g.board2.center, C.gold, n: 60, kind: Bit.star, size: 6);
          _say(_Banner('YAMS !', C.gold, big: true, sub: _name(p)), 1800);
        } else {
          _tag(p, '${_yamsCat(e.target).toUpperCase()} ${e.n}', e.n > 0 ? C.gold : C.grey);
        }
        _set(() => _held = 0);
        sync();
        await _wait(yams ? 1000 : 450);
      case 'event' when e.key == 'quiet':
        _say(_Banner(tr('PARTIE BLOQUÉE', 'STALEMATE'), C.grey, sub: tr('Au matériel', 'On material')), 1600);
        await _wait(700);
      case 'event' when e.key == 'full':
        _say(_Banner(tr('GRILLE PLEINE', 'BOARD FULL'), C.grey), 1400);
        await _wait(600);
      default:
        return false;
    }
    commit();
    return true;
  }

  // ------------------------------------------------------------ Puces et boutons

  List<(String, Color)> _boardChips(GameView v) {
    final b = _grid(v), n = v.players.length;
    String who(int i) => _name(i).toUpperCase();
    switch (v.game) {
      case Game.dames:
        if (b.length != damesN) return const [];
        return [for (var i = 0; i < n; i++) ('${who(i)} ${b.expand((r) => r).where((x) => damesOwner(x) == i).length}', _pieceColor(Game.dames, i))];
      case Game.reversi:
        if (b.length != reversiN) return const [];
        return [for (var i = 0; i < n; i++) ('${who(i)} ${reversiCount(b, i + 1)}', _pieceColor(Game.reversi, i))];
      case Game.morpion:
        return [for (var i = 0; i < n; i++) (who(i), _pieceColor(Game.morpion, i))];
      case Game.navale:
        if (b.length != 2) return const [];
        int afloat(List<int> f) => [
          for (var id = 1; id <= navaleShips.length; id++)
            if (!f.contains(10 + id)) id,
        ].length;
        return [for (var i = 0; i < n; i++) ('${who(i)} ${afloat(b[i])}/${navaleShips.length}', i == v.me ? C.blue : C.red)];
      case Game.yams:
        if (b.length != n) return const [];
        return [for (var i = 0; i < n; i++) ('${who(i)} ${yamsTotal(b[i])}', i == v.me ? C.blue : const Color(0xFF8C98B4))];
      default:
        return const [];
    }
  }

  List<Widget>? _boardActions(GameView v) {
    if (!_boardGames.contains(v.game)) return null;
    if (v.game != Game.yams) return const [];
    final rl = v.info['rl'] ?? 0, my = _canAct && v.myTurn && !_tumble;
    final can = my && rl < 3 && (rl == 0 || _held != 31);
    return [
      Btn(
        rl == 0 ? tr('LANCER', 'ROLL') : '${tr('RELANCER', 'REROLL')} ${3 - rl}',
        can ? () => _do({'a': 'roll', 'h': rl == 0 ? 0 : _held, 'tn': v.turnNo}) : null,
        color: C.blue,
        icon: Icons.casino_rounded,
      ),
    ];
  }

  /// Clavier : chiffres pour garder les dés, Espace pour lancer.
  bool _boardKey(GameView v, int digit, bool go) {
    if (v.game != Game.yams || !_canAct || !v.myTurn) return false;
    final rl = v.info['rl'] ?? 0;
    if (digit >= 0 && digit < 5 && rl > 0 && rl < 3) {
      _set(() => _held ^= 1 << digit);
      audio.play('select');
      return true;
    }
    if (go && rl < 3 && (rl == 0 || _held != 31)) {
      _do({'a': 'roll', 'h': rl == 0 ? 0 : _held, 'tn': v.turnNo});
      return true;
    }
    return false;
  }

  // ------------------------------------------------------------ Plateaux

  List<Widget> _boardTable(TableGeo g, GameView v) => switch (v.game) {
    Game.dames => _damesBoard(g, v),
    Game.reversi => _reversiBoard(g, v),
    Game.morpion => _morpionBoard(g, v),
    Game.navale => _navaleBoards(g, v),
    Game.yams => _yamsTable(g, v),
    _ => const [],
  };

  Widget _shadowUnder(Rect b, double r) => Positioned.fromRect(
    rect: b,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 26, offset: Offset(0, 10))],
      ),
    ),
  );

  /// Zone de jeu : appui sur une case, survol au PC.
  Widget _taps(Rect b, int n, bool can, void Function(int) onCell) => Positioned.fromRect(
    rect: b,
    child: MouseRegion(
      cursor: can ? SystemMouseCursors.click : MouseCursor.defer,
      onHover: (h) {
        final k = _hit(b, n, h.localPosition);
        if (k != _col) _set(() => _col = k);
      },
      onExit: (_) => _set(() => _col = null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: can
            ? (d) {
                if (_hit(b, n, d.localPosition) case final k?) onCell(k);
              }
            : null,
      ),
    ),
  );

  // ---------------------------------------------------------------- Dames

  List<Widget> _damesBoard(TableGeo g, GameView v) {
    final b = g.board, grid = _grid(v), u = b.width / damesN;
    if (grid.length != damesN) return const [];
    final can = _canAct && v.myTurn && v.me >= 0 && _slide == null;
    final moves = can ? damesMoves(grid, v.me) : const <DamesMove>[];
    final from = _from != null && moves.any((m) => m.path.first == _from) ? _from : null;
    final targets = {
      for (final m in moves)
        if (m.path.first == from) m.path.last,
    };
    final movable = {for (final m in moves) m.path.first};
    final last = {?v.info['mf'], ?v.info['mt']};
    return [
      _shadowUnder(b, u * .3),
      Positioned.fromRect(
        rect: b,
        child: CustomPaint(
          painter: _CheckerPainter(
            last: {for (final k in last) _shown(k, damesN)},
            from: from == null ? null : _shown(from, damesN),
            targets: {for (final k in targets) _shown(k, damesN)},
            hover: _col == null ? null : _shown(_col!, damesN),
          ),
        ),
      ),
      for (var k = 0; k < damesN * damesN; k++)
        if (grid[k ~/ damesN][k % damesN] case final x when x > 0)
          Positioned.fromRect(
            key: ValueKey('m$k'),
            rect: _cell(b, damesN, k).deflate(u * .08),
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ManPainter(
                  damesOwner(x),
                  damesKing(x),
                  glow: app.settings.assist && from == null && movable.contains(k)
                      ? C.gold
                      : from == k
                      ? C.gold
                      : null,
                ),
              ),
            ),
          ),
      if (_slide case (final f, final t, final x))
        TweenAnimationBuilder<double>(
          key: ValueKey('slide$f-$t'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: (280 * _pace).round()),
          curve: Curves.easeInOutCubic,
          builder: (_, k, w) {
            final r = Rect.lerp(_cell(b, damesN, f), _cell(b, damesN, t), k)!.deflate(u * .08);
            return Positioned.fromRect(rect: r.inflate(sin(k * pi) * u * .12), child: w!);
          },
          child: IgnorePointer(child: CustomPaint(painter: _ManPainter(damesOwner(x), damesKing(x)))),
        ),
      _taps(b, damesN, can, (k) {
        if (from != null && targets.contains(k)) {
          final m = moves.firstWhere((m) => m.path.first == from && m.path.last == k);
          _set(() => _from = null);
          _do({'a': 'move', 'path': m.path, 'tn': v.turnNo});
        } else if (movable.contains(k)) {
          audio.play('select');
          _set(() => _from = k);
        } else if (damesOwner(grid[k ~/ damesN][k % damesN]) == v.me) {
          _set(() => _from = null);
          _fail(moves.any((m) => m.taken.isNotEmpty) ? 'mustCapture' : 'badMove');
        } else {
          _set(() => _from = null);
        }
      }),
    ];
  }

  // ---------------------------------------------------------------- Reversi

  List<Widget> _reversiBoard(TableGeo g, GameView v) {
    final b = g.board, grid = _grid(v), u = b.width / reversiN;
    if (grid.length != reversiN) return const [];
    final can = _canAct && v.myTurn && v.me >= 0;
    final moves = can ? reversiMoves(grid, v.me + 1).toSet() : const <int>{};
    return [
      _shadowUnder(b, u * .25),
      Positioned.fromRect(
        rect: b,
        child: CustomPaint(
          painter: _FeltPainter(hints: app.settings.assist ? moves : const {}, hover: moves.contains(_col) ? _col : null, last: v.info['mf'], seat: v.me),
        ),
      ),
      for (var k = 0; k < reversiN * reversiN; k++)
        if (grid[k ~/ reversiN][k % reversiN] case final x when x > 0)
          Positioned.fromRect(
            key: ValueKey('r$k'),
            rect: _cell(b, reversiN, k).deflate(u * .09),
            child: IgnorePointer(
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: (300 * _pace).round()),
                transitionBuilder: (w, a) => AnimatedBuilder(
                  animation: a,
                  builder: (_, c) => Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(a.value, 1, 1), child: c),
                  child: w,
                ),
                child: CustomPaint(key: ValueKey(x), size: Size.square(u * .82), painter: _StonePainter(x == 1)),
              ),
            ),
          ),
      _taps(b, reversiN, can, (k) {
        if (moves.contains(k)) {
          _do({'a': 'drop', 'k': k, 'tn': v.turnNo});
        } else {
          _fail('badMove');
        }
      }),
    ];
  }

  // ---------------------------------------------------------------- Morpion

  List<Widget> _morpionBoard(TableGeo g, GameView v) {
    final b = g.board, grid = _grid(v), u = b.width / morpionN;
    if (grid.length != morpionN) return const [];
    final can = _canAct && v.myTurn && v.me >= 0;
    final win = {for (var i = 0; i < 9; i++) ?v.info['ln$i']};
    final hover = can && _col != null && grid[_col! ~/ morpionN][_col! % morpionN] == 0 ? _col : null;
    return [
      _shadowUnder(b, u * .5),
      Positioned.fromRect(
        rect: b,
        child: CustomPaint(painter: _PaperPainter(last: v.info['mf'])),
      ),
      for (var k = 0; k < morpionN * morpionN; k++)
        if (grid[k ~/ morpionN][k % morpionN] case final x when x > 0)
          Positioned.fromRect(
            key: ValueKey('x$k'),
            rect: _cell(b, morpionN, k),
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: app.settings.reduceMotion ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                builder: (_, t, _) => CustomPaint(painter: _MarkPainter(x == 1, t, win: win.contains(k))),
              ),
            ),
          ),
      if (hover != null)
        Positioned.fromRect(
          rect: _cell(b, morpionN, hover),
          child: IgnorePointer(
            child: Opacity(opacity: .35, child: CustomPaint(painter: _MarkPainter(v.me == 0, 1))),
          ),
        ),
      _taps(b, morpionN, can, (k) {
        if (grid[k ~/ morpionN][k % morpionN] == 0) {
          _do({'a': 'drop', 'k': k, 'tn': v.turnNo});
        } else {
          _fail('taken');
        }
      }),
    ];
  }

  // ---------------------------------------------------------------- Bataille navale

  List<Widget> _navaleBoards(TableGeo g, GameView v) {
    final fleets = _grid(v);
    if (fleets.length != 2) return const [];
    final me = _viewer(v), target = fleets[1 - me], own = fleets[me];
    final can = _canAct && v.myTurn && v.me >= 0;
    final open = v.phase == Phase.roundEnd || v.phase == Phase.gameEnd;
    final hover = can && _col != null && target[_col!] < 10 ? _col : null;
    final shot = v.info['mf'] == null ? null : (v.info['mf']!, v.info['mt']!);
    return [
      _shadowUnder(g.board, 10),
      Positioned.fromRect(
        rect: g.board,
        child: CustomPaint(
          painter: _SeaPainter(target, mine: open, hover: hover, last: shot != null && shot.$1 == 1 - me ? shot.$2 : null, aim: can),
        ),
      ),
      _shadowUnder(g.board2, 8),
      Positioned.fromRect(
        rect: g.board2,
        child: CustomPaint(painter: _SeaPainter(own, mine: true, last: shot != null && shot.$1 == me ? shot.$2 : null)),
      ),
      _taps(g.board, navaleN, can, (k) {
        if (target[k] < 10) {
          _do({'a': 'fire', 'k': k, 'tn': v.turnNo});
        } else {
          _fail('taken');
        }
      }),
    ];
  }

  // ---------------------------------------------------------------- Yams

  List<Widget> _yamsTable(TableGeo g, GameView v) {
    final sheets = _grid(v), n = v.players.length;
    if (sheets.length != n) return const [];
    final rl = v.info['rl'] ?? 0, dice = [for (var i = 0; i < 5; i++) v.info['d$i'] ?? 0];
    final my = _canAct && v.myTurn && v.me >= 0 && !_tumble;
    final d = g.board2, du = min(d.width / 5.6, d.height * .8);
    return [
      // Piste de dés.
      Positioned.fromRect(
        rect: d,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(du * .3),
            gradient: const RadialGradient(colors: [Color(0xFF1C6B45), Color(0xFF0B3A25)], radius: 1.2),
            border: Border.all(color: const Color(0xFF6E4B2A), width: 4),
            boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 22)],
          ),
        ),
      ),
      for (var i = 0; i < 5; i++)
        Positioned(
          left: d.left + (d.width - du * 5.3) / 2 + i * du * 1.075,
          top: d.center.dy - du / 2,
          width: du,
          height: du,
          child: GestureDetector(
            onTap: my && rl > 0 && rl < 3
                ? () {
                    audio.play('select');
                    _set(() => _held ^= 1 << i);
                  }
                : null,
            child: _Die(face: dice[i], held: rl > 0 && _held & (1 << i) != 0, tumble: _tumble && _held & (1 << i) == 0, seed: i),
          ),
        ),
      Positioned.fromRect(rect: g.board, child: _sheet(g, v, sheets, dice, my && rl > 0)),
    ];
  }

  Widget _sheet(TableGeo g, GameView v, List<List<int>> sheets, List<int> dice, bool canScore) {
    final n = v.players.length;
    return LayoutBuilder(
      builder: (_, box) {
        final h = ((box.maxHeight - 16) / 16 - 2).clamp(8.0, 40.0), fs = (h * .48).clamp(9.0, 17.0), lw = min(box.maxWidth * .34, 150.0);
        final best = canScore && app.settings.assist ? yamsBest(sheets[v.me], dice) : -1;
        Widget cell(String t, {Color? k, Color? bg, VoidCallback? tap, bool bold = false, Color? border}) => Expanded(
          child: GestureDetector(
            onTap: tap,
            child: Container(
              height: h,
              margin: const EdgeInsets.all(1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(5),
                border: border == null ? null : Border.all(color: border, width: 1.6),
              ),
              child: Text(
                t,
                textScaler: TextScaler.noScaling,
                style: bold ? display(fs, color: k ?? C.white) : body(fs, color: k ?? C.white),
              ),
            ),
          ),
        );
        Widget label(String t, {bool bold = false}) => Container(
          width: lw,
          height: h,
          padding: EdgeInsets.only(left: h * .3),
          alignment: Alignment.centerLeft,
          child: Text(
            t,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
            style: bold ? display(fs, color: C.gold) : body(fs, color: C.grey),
          ),
        );
        Widget row(Widget head, List<Widget> cells) => Row(children: [head, ...cells]);
        Widget catRow(int k) => row(label(_yamsCat(k)), [
          for (var i = 0; i < n; i++)
            if (sheets[i][k] >= 0)
              cell('${sheets[i][k]}', k: sheets[i][k] == 0 ? C.grey : C.white, bg: i == v.current ? const Color(0x22FFFFFF) : null)
            else if (canScore && i == v.me)
              cell('${yamsScore(dice, k)}', k: shade(C.gold, .2), bg: const Color(0x33E9B949), border: k == best ? C.gold : null, bold: true, tap: () => _do({'a': 'score', 'k': k, 'tn': v.turnNo}))
            else
              cell('', bg: i == v.current ? const Color(0x22FFFFFF) : null),
        ]);
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xE60E1220),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x33FFFFFF)),
            boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 20)],
          ),
          child: Column(
            children: [
              row(label(''), [for (var i = 0; i < n; i++) cell(_name(i).toUpperCase(), k: i == v.me ? C.blue : C.white, bold: true, border: i == v.current ? C.gold : null)]),
              for (var k = 0; k < 6; k++) catRow(k),
              row(label('${tr('Prime', 'Bonus')} $yamsBonusAt'), [
                for (var i = 0; i < n; i++)
                  cell(
                    yamsUpper(sheets[i]) >= yamsBonusAt ? '+$yamsBonus' : '${yamsUpper(sheets[i])}',
                    k: yamsUpper(sheets[i]) >= yamsBonusAt ? C.green : C.grey,
                    bold: yamsUpper(sheets[i]) >= yamsBonusAt,
                  ),
              ]),
              for (var k = 6; k < yamsCats; k++) catRow(k),
              row(label('TOTAL', bold: true), [for (var i = 0; i < n; i++) cell('${yamsTotal(sheets[i])}', k: C.gold, bold: true, bg: const Color(0x22E9B949))]),
            ],
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------------ Peintres

/// Damier en bois : cases claires et foncées, dernier coup, cases visées.
class _CheckerPainter extends CustomPainter {
  _CheckerPainter({required this.last, required this.from, required this.targets, required this.hover});
  final Set<int> last, targets;
  final int? from, hover;

  @override
  void paint(Canvas c, Size s) {
    final u = s.width / damesN, box = Offset.zero & s;
    c
      ..drawRRect(RRect.fromRectXY(box.inflate(u * .28), u * .3, u * .3), grad(box.inflate(u * .28), const [Color(0xFF7A4E2D), Color(0xFF4A2C17), Color(0xFF2E1A0C)]))
      ..drawRect(box, fill(const Color(0xFFE9D3AE)));
    for (var k = 0; k < damesN * damesN; k++) {
      final r = Rect.fromLTWH((k % damesN) * u, (k ~/ damesN) * u, u, u);
      if ((k ~/ damesN + k % damesN).isOdd) c.drawRect(r, grad(r, const [Color(0xFF7B4B2A), Color(0xFF5E361C)]));
      if (last.contains(k)) c.drawRect(r, fill(const Color(0x55E9B949)));
      if (k == hover && (targets.contains(k))) c.drawRect(r, fill(const Color(0x3346E08A)));
      if (targets.contains(k)) {
        c
          ..drawCircle(r.center, u * .17, fill(const Color(0xAA46E08A)))
          ..drawCircle(r.center, u * .17, line(const Color(0xFF1C6B45), u * .03));
      }
    }
    c.drawRect(box, line(const Color(0xFF2E1A0C), 2));
  }

  @override
  bool shouldRepaint(_CheckerPainter o) => o.last != last || o.from != from || o.targets.length != targets.length || o.hover != hover || !o.targets.containsAll(targets);
}

/// Pion de dames : bois tourné, sillons ; la dame porte une couronne.
class _ManPainter extends CustomPainter {
  _ManPainter(this.seat, this.king, {this.glow});
  final int seat;
  final bool king;
  final Color? glow;

  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2, o = Offset(r, r), box = Rect.fromCircle(center: o, radius: r);
    final k = seat == 0 ? _ivory : _ebony;
    if (glow case final g?) {
      c.drawCircle(
        o,
        r * 1.02,
        Paint()
          ..color = g.withValues(alpha: .8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    c
      ..drawCircle(o + Offset(0, r * .12), r, fill(const Color(0x88000000)))
      ..drawCircle(o, r, grad(box, [shade(k, .35), k, shade(k, -.4)]))
      ..drawCircle(o, r * .78, line(shade(k, seat == 0 ? -.25 : .18), r * .07))
      ..drawCircle(o, r * .52, line(shade(k, seat == 0 ? -.2 : .14), r * .05))
      ..drawCircle(o - Offset(r * .3, r * .34), r * .18, fill(Colors.white.withValues(alpha: seat == 0 ? .5 : .18)));
    if (king) {
      final p = Path()
        ..moveTo(o.dx - r * .46, o.dy + r * .22)
        ..lineTo(o.dx - r * .52, o.dy - r * .3)
        ..lineTo(o.dx - r * .22, o.dy - r * .06)
        ..lineTo(o.dx, o.dy - r * .42)
        ..lineTo(o.dx + r * .22, o.dy - r * .06)
        ..lineTo(o.dx + r * .52, o.dy - r * .3)
        ..lineTo(o.dx + r * .46, o.dy + r * .22)
        ..close();
      c
        ..drawPath(p, grad(box, const [Color(0xFFFFF1C9), C.gold, Color(0xFFB9781A)]))
        ..drawPath(p, line(const Color(0xFF4A2C05), r * .06));
    }
  }

  @override
  bool shouldRepaint(_ManPainter o) => o.seat != seat || o.king != king || o.glow != glow;
}

/// Tapis vert du Reversi, quatre repères, coups possibles en pointillés.
class _FeltPainter extends CustomPainter {
  _FeltPainter({required this.hints, required this.hover, required this.last, required this.seat});
  final Set<int> hints;
  final int? hover, last;
  final int seat;

  @override
  void paint(Canvas c, Size s) {
    final u = s.width / reversiN, box = Offset.zero & s;
    c
      ..drawRRect(RRect.fromRectXY(box.inflate(u * .22), u * .25, u * .25), grad(box.inflate(u * .22), const [Color(0xFF3A2A1E), Color(0xFF1C130C)]))
      ..drawRect(box, grad(box, const [Color(0xFF15834F), Color(0xFF0E6B3E), Color(0xFF094A2B)]));
    final l = line(const Color(0xFF07391F), 1.4);
    for (var i = 0; i <= reversiN; i++) {
      c
        ..drawLine(Offset(i * u, 0), Offset(i * u, s.height), l)
        ..drawLine(Offset(0, i * u), Offset(s.width, i * u), l);
    }
    for (final (x, y) in const [(2, 2), (2, 6), (6, 2), (6, 6)]) {
      c.drawCircle(Offset(x * u, y * u), u * .07, fill(const Color(0xFF07391F)));
    }
    if (last case final k?) c.drawRect(Rect.fromLTWH((k % reversiN) * u, (k ~/ reversiN) * u, u, u).deflate(2), line(const Color(0xAAE9B949), 2.5));
    final dot = seat == 0 ? const Color(0x99111318) : const Color(0x99F4F4F0);
    for (final k in hints) {
      c.drawCircle(Offset((k % reversiN + .5) * u, (k ~/ reversiN + .5) * u), u * .12, fill(dot));
    }
    if (hover case final k?) c.drawCircle(Offset((k % reversiN + .5) * u, (k ~/ reversiN + .5) * u), u * .38, fill(seat == 0 ? const Color(0x66111318) : const Color(0x66F4F4F0)));
  }

  @override
  bool shouldRepaint(_FeltPainter o) => o.hover != hover || o.last != last || o.hints.length != hints.length || !o.hints.containsAll(hints);
}

/// Pion du Reversi : noir ou blanc, verni.
class _StonePainter extends CustomPainter {
  _StonePainter(this.dark);
  final bool dark;

  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2, o = Offset(r, r), box = Rect.fromCircle(center: o, radius: r);
    c
      ..drawCircle(o + Offset(0, r * .1), r, fill(const Color(0x88000000)))
      ..drawCircle(o, r, grad(box, dark ? const [Color(0xFF4A505E), Color(0xFF15171C), Color(0xFF050608)] : const [Colors.white, Color(0xFFF0EEE6), Color(0xFFBDB9AE)]))
      ..drawCircle(o, r * .82, line(dark ? const Color(0x33FFFFFF) : const Color(0x22000000), r * .05))
      ..drawCircle(o - Offset(r * .32, r * .36), r * .2, fill(Colors.white.withValues(alpha: dark ? .22 : .7)));
  }

  @override
  bool shouldRepaint(_StonePainter o) => o.dark != dark;
}

/// Grille du Morpion : papier sombre, lignes fines, repère du dernier coup.
class _PaperPainter extends CustomPainter {
  _PaperPainter({required this.last});
  final int? last;

  @override
  void paint(Canvas c, Size s) {
    final u = s.width / morpionN, box = Offset.zero & s;
    c.drawRRect(RRect.fromRectXY(box, u * .5, u * .5), grad(box, const [Color(0xFF1A2033), Color(0xFF10131D), Color(0xFF0A0C14)]));
    final l = line(const Color(0x30FFFFFF), 1);
    for (var i = 1; i < morpionN; i++) {
      c
        ..drawLine(Offset(i * u, u * .2), Offset(i * u, s.height - u * .2), l)
        ..drawLine(Offset(u * .2, i * u), Offset(s.width - u * .2, i * u), l);
    }
    c.drawCircle(box.center, u * .1, fill(const Color(0x55FFFFFF)));
    if (last case final k?) c.drawRRect(RRect.fromRectXY(Rect.fromLTWH((k % morpionN) * u, (k ~/ morpionN) * u, u, u).deflate(1.5), 4, 4), fill(const Color(0x22E9B949)));
    c.drawRRect(RRect.fromRectXY(box.deflate(1), u * .5, u * .5), line(const Color(0x40FFFFFF), 1.5));
  }

  @override
  bool shouldRepaint(_PaperPainter o) => o.last != last;
}

/// Croix ou rond lumineux, tracé à l'apparition.
class _MarkPainter extends CustomPainter {
  _MarkPainter(this.cross, this.t, {this.win = false});
  final bool cross, win;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final k = win ? C.gold : (cross ? _crossK : _noughtK), r = s.width * .3, o = s.center(Offset.zero), w = s.width * .13;
    if (win) c.drawRRect(RRect.fromRectXY((Offset.zero & s).deflate(1), 4, 4), fill(const Color(0x33E9B949)));
    final glow = Paint()
      ..color = k.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 1.8
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w);
    final pen = Paint()
      ..color = shade(k, .15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    final p = Path();
    if (cross) {
      final a = (t * 2).clamp(0.0, 1.0), b = (t * 2 - 1).clamp(0.0, 1.0);
      p
        ..moveTo(o.dx - r, o.dy - r)
        ..lineTo(o.dx - r + 2 * r * a, o.dy - r + 2 * r * a);
      if (b > 0) {
        p
          ..moveTo(o.dx + r, o.dy - r)
          ..lineTo(o.dx + r - 2 * r * b, o.dy - r + 2 * r * b);
      }
    } else {
      p.addArc(Rect.fromCircle(center: o, radius: r), -pi / 2, 2 * pi * t.clamp(0.0, 1.0));
    }
    c
      ..drawPath(p, glow)
      ..drawPath(p, pen);
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.t != t || o.cross != cross || o.win != win;
}

/// Mer de la Bataille navale. [mine] : les navires intacts sont visibles.
/// Cases : 0 eau, 1 à 5 navire, +10 visée ; vue adverse : 10 à l'eau, 20 touché, 11 à 15 coulé.
class _SeaPainter extends CustomPainter {
  _SeaPainter(this.cells, {required this.mine, this.hover, this.last, this.aim = false});
  final List<int> cells;
  final bool mine, aim;
  final int? hover, last;

  @override
  void paint(Canvas c, Size s) {
    final u = s.width / navaleN, box = Offset.zero & s;
    final frame = RRect.fromRectXY(box, u * .3, u * .3);
    c
      ..drawRRect(frame, grad(box, const [Color(0xFF0F4C78), Color(0xFF0A3557), Color(0xFF061F36)]))
      ..save()
      ..clipRRect(frame);
    final wave = line(const Color(0x1899D6FF), u * .05);
    for (var y = u * .35; y < s.height; y += u * .7) {
      final p = Path()..moveTo(0, y);
      for (var x = 0.0; x < s.width; x += u) {
        p.quadraticBezierTo(x + u * .25, y - u * .12, x + u * .5, y);
        p.quadraticBezierTo(x + u * .75, y + u * .12, x + u, y);
      }
      c.drawPath(p, wave);
    }
    final grid = line(const Color(0x3399D6FF), 1);
    for (var i = 1; i < navaleN; i++) {
      c
        ..drawLine(Offset(i * u, 0), Offset(i * u, s.height), grid)
        ..drawLine(Offset(0, i * u), Offset(s.width, i * u), grid);
    }
    // Navires : coque d'un seul tenant.
    for (var id = 1; id <= navaleShips.length; id++) {
      final at = [
        for (var k = 0; k < cells.length; k++)
          if (cells[k] % 10 == id && (mine ? cells[k] != 10 && cells[k] != 20 : cells[k] > 10 && cells[k] < 20) || (!mine && cells[k] == 10 + id)) k,
      ];
      if (at.isEmpty) continue;
      final sunk = !cells.contains(id) && (mine ? at.every((k) => cells[k] > 10) : true);
      var r = Rect.fromLTWH((at.first % navaleN) * u, (at.first ~/ navaleN) * u, u, u);
      for (final k in at) {
        r = r.expandToInclude(Rect.fromLTWH((k % navaleN) * u, (k ~/ navaleN) * u, u, u));
      }
      final hull = RRect.fromRectXY(r.deflate(u * .14), u * .36, u * .36);
      c
        ..drawRRect(hull.shift(Offset(0, u * .06)), fill(const Color(0x66000000)))
        ..drawRRect(hull, grad(hull.outerRect, sunk ? const [Color(0xFF5A4A4A), Color(0xFF2A2222)] : const [Color(0xFFB7C2D3), Color(0xFF7D8BA1), Color(0xFF4E5A6E)]))
        ..drawRRect(hull, line(sunk ? const Color(0xFF8A2E2E) : const Color(0xFF2C3442), u * .05));
      for (final k in at) {
        c.drawCircle(Offset((k % navaleN + .5) * u, (k ~/ navaleN + .5) * u), u * .09, fill(sunk ? const Color(0xFF3A2C2C) : const Color(0xFF3A4556)));
      }
    }
    for (var k = 0; k < cells.length; k++) {
      final x = cells[k], o = Offset((k % navaleN + .5) * u, (k ~/ navaleN + .5) * u);
      if (x == 10) {
        c
          ..drawCircle(o, u * .2, line(const Color(0xAADDF2FF), u * .05))
          ..drawCircle(o, u * .07, fill(const Color(0xDDDDF2FF)));
      } else if (x > 10) {
        c
          ..drawCircle(
            o,
            u * .34,
            Paint()
              ..color = const Color(0xCCFF6A1F)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, u * .12),
          )
          ..drawCircle(o, u * .2, grad(Rect.fromCircle(center: o, radius: u * .2), const [Color(0xFFFFF1A8), Color(0xFFFF8A1F), Color(0xFFD62E1F)]));
        final m = line(const Color(0xFF3A0A06), u * .06);
        c
          ..drawLine(o + Offset(-u * .12, -u * .12), o + Offset(u * .12, u * .12), m)
          ..drawLine(o + Offset(u * .12, -u * .12), o + Offset(-u * .12, u * .12), m);
      }
    }
    if (last case final k?) c.drawRect(Rect.fromLTWH((k % navaleN) * u, (k ~/ navaleN) * u, u, u).deflate(1.5), line(const Color(0xCCE9B949), 2));
    if (hover case final k?) {
      final o = Offset((k % navaleN + .5) * u, (k ~/ navaleN + .5) * u), p = line(const Color(0xFFFF4A5E), u * .06);
      c
        ..drawCircle(o, u * .32, p)
        ..drawLine(o - Offset(u * .46, 0), o - Offset(u * .16, 0), p)
        ..drawLine(o + Offset(u * .16, 0), o + Offset(u * .46, 0), p)
        ..drawLine(o - Offset(0, u * .46), o - Offset(0, u * .16), p)
        ..drawLine(o + Offset(0, u * .16), o + Offset(0, u * .46), p);
    }
    c
      ..restore()
      ..drawRRect(frame, line(aim ? const Color(0xFFE9B949) : const Color(0xFF5FA8D8), aim ? 2.5 : 1.5));
  }

  @override
  bool shouldRepaint(_SeaPainter o) => true;
}

/// Dé de Yams : gardé, il se soulève ; lancé, il roule.
class _Die extends StatelessWidget {
  const _Die({required this.face, required this.held, required this.tumble, required this.seed});
  final int face, seed;
  final bool held, tumble;

  @override
  Widget build(BuildContext context) {
    Widget die(int f, double a) => Transform.rotate(
      angle: a,
      child: CustomPaint(painter: _DiePainter(f, held)),
    );
    if (tumble && !app.settings.reduceMotion) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 540),
        builder: (_, t, _) =>
            Transform.translate(offset: Offset(sin(t * 9 + seed) * 6 * (1 - t), -sin(t * pi) * 18), child: die(1 + ((t * 14).floor() + seed * 2) % 6, (1 - t) * (seed.isEven ? 6 : -6))),
      );
    }
    return AnimatedSlide(offset: Offset(0, held ? -.14 : 0), duration: const Duration(milliseconds: 160), child: die(face, 0));
  }
}

class _DiePainter extends CustomPainter {
  _DiePainter(this.face, this.held);
  final int face;
  final bool held;

  @override
  void paint(Canvas c, Size s) {
    final box = Offset.zero & s;
    if (held) {
      c.drawRRect(
        RRect.fromRectXY(box.inflate(4), s.width * .24, s.width * .24),
        Paint()
          ..color = C.gold.withValues(alpha: .7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    paintDie(c, box, face);
    if (held) c.drawRRect(RRect.fromRectXY(box.deflate(s.width * .04), s.width * .2, s.width * .2), line(C.gold, 3));
  }

  @override
  bool shouldRepaint(_DiePainter o) => o.face != face || o.held != held;
}
