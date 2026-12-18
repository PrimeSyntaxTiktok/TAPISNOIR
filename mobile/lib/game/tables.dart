part of 'game_screen.dart';

/// Belote, Dame de pique, Rami et 4 en ligne : table, boutons et mise en scène.
const _newGames = {Game.belote, Game.dame, Game.rami, Game.puissance4};

extension _NewTables on GameScreenState {
  bool get _isTrick => _v?.game == Game.belote || _v?.game == Game.dame;

  Set<int> get _stagedIds => {for (final m in _staged) ...m.map((c) => c.id)};

  /// Ma carte posée devant moi, ou celle d'un adversaire devant lui.
  Future<void> _playTrick(GameEvent e, GameView next) async {
    final x = e.cards.first, p = e.player, me = p == next.me;
    if (me) _set(() => _gone = {..._gone, x.id});
    audio.play('play');
    await fx.fly(me ? _cardAt(x.id) : _at(p), _frontAt(p, 0, next), card: x, w0: _wAt(p), w1: _frontW, dur: .3 * _pace, turn: GameScreenState._tilt(x.id) * 1.5);
    _set(() {
      while (_fronts.length < next.players.length) {
        _fronts.add([]);
      }
      _fronts[p] = [x];
    });
  }

  /// Le pli part chez celui qui l'emporte.
  Future<void> _collectTrick(GameEvent e, GameView next) async {
    final cards = [
      for (final (s, f) in _fronts.indexed)
        for (final x in f) (s, x),
    ];
    audio.play('steal');
    _set(() => _fronts = [for (final _ in next.players) <GameCard?>[]]);
    await Future.wait([
      for (final (k, (s, x)) in cards.indexed) fx.fly(_frontAt(s, 0, next), _at(e.player), card: x, w0: _frontW, w1: _wAt(e.player) * .6, dur: .3 * _pace, delay: k * .04 * _pace, turn: 1.2),
    ]);
  }

  /// Vrai si l'événement est traité ici.
  Future<bool> _newEvent(GameEvent e, GameView next, void Function() commit) async {
    final g = _geo!, p = e.player;
    switch (e.type) {
      case 'play' when _isTrick:
        await _playTrick(e, next);
        commit();
      case 'play':
        final x = e.cards.first, me = p == next.me;
        if (me) _set(() => _gone = {..._gone, x.id});
        audio.play('play');
        await fx.fly(me ? _cardAt(x.id) : _at(p), g.pile.center, card: x, w0: _wAt(p), w1: g.pileW, dur: .3 * _pace, turn: GameScreenState._tilt(x.id));
        commit();
      case 'collect':
        await _collectTrick(e, next);
        commit();
      case 'trickWon':
        audio.play('select');
        fx.ring(_frontAt(p, 0, next), C.gold, _frontW * 1.4);
        _tag(p, tr('PLI', 'TRICK'), C.gold);
        await _wait(260);
      case 'trump':
        final x = e.cards.first, k = Pip.values[e.n].red ? const Color(0xFFE5304E) : const Color(0xFFDDE4F8);
        _set(() => _pile = []);
        audio.play('domination');
        _say(_Banner('${tr('ATOUT', 'TRUMPS')} ${pipName(Pip.values[e.n]).toUpperCase()}', k, sub: _name(p), paint: (c, r) => _paintAsked(c, r, Game.huit, e.n)), 1400);
        await fx.fly(g.pile.center, p == next.me ? g.hand.center : _at(p), card: x, w0: g.pileW, w1: _wAt(p), dur: .4 * _pace, arc: 40);
      case 'redeal':
        _set(() => _pile = []);
        _say(_Banner(tr('PERSONNE NE PREND', 'NOBODY TAKES'), C.grey), 1200);
        await _wait(700);
      case 'dealEnd':
        audio.play('reward', volume: .7);
        if (next.game == Game.belote) {
          final my = next.me < 0 ? 0 : next.me % 2;
          final sub = '${tr('NOUS', 'US')} ${next.scores[my]} · ${tr('EUX', 'THEM')} ${next.scores[1 - my]}';
          _say(_Banner(e.n == 1 ? tr('CONTRAT RÉUSSI', 'CONTRACT MADE') : tr('DEDANS !', 'SET!'), e.n == 1 ? C.green : C.red, big: true, sub: sub), 2200);
        } else {
          _say(_Banner(tr('FIN DE LA DONNE', 'END OF THE HAND'), C.gold, sub: next.me < 0 ? null : '${tr('Toi', 'You')} : ${next.scores[next.me]}'), 2000);
        }
        await _wait(1200);
      case 'passCards':
        _say(_Banner(_passText(e.n), C.gold), 1400);
        await _wait(400);
      case 'event':
        switch (e.key) {
          case 'belote' || 'rebelote':
            audio.play('combo');
            _tag(p, e.key == 'belote' ? 'BELOTE' : 'REBELOTE', C.gold);
          case 'hearts':
            _say(_Banner(tr('CŒURS OUVERTS', 'HEARTS BROKEN'), const Color(0xFFE5304E)), 1000);
          case 'queen':
            audio
              ..play('attack')
              ..buzz(p == next.me ? 2 : 1);
            fx.jolt(.4);
            _tag(p, tr('DAME DE PIQUE', 'QUEEN OF SPADES'), C.red);
          case 'moon':
            audio.play('victory');
            fx.burst(g.table.center, C.gold, n: 50, kind: Bit.star, size: 5);
            _say(_Banner(tr('GRAND CHELEM', 'SHOT THE MOON'), C.gold, big: true, sub: _name(p)), 2200);
          case 'rami':
            audio.play('victory');
            _say(_Banner('RAMI !', C.gold, big: true, sub: _name(p)), 1800);
          case 'full':
            _say(_Banner(tr('GRILLE PLEINE', 'BOARD FULL'), C.grey), 1400);
        }
        await _wait(500);
      case 'meld' || 'layoff':
        final me = p == next.me;
        if (me) _set(() => _gone = {..._gone, ...e.cards.map((c) => c.id)});
        audio.play('combo');
        await Future.wait([for (final (i, x) in e.cards.indexed) fx.fly(me ? _cardAt(x.id) : _at(p), g.melds.center, card: x, w0: _wAt(p), w1: _meldW(g), dur: .34 * _pace, delay: i * .04 * _pace)]);
        if (e.key == 'open') _say(_Banner(tr('OUVERTURE', 'OPENING'), C.gold, sub: _name(p)), 1100);
      case 'pickDiscard':
        audio.play('draw');
        await fx.fly(g.pile.center, p == next.me ? g.hand.center : _at(p), card: e.cards.first, w0: g.pileW, w1: _wAt(p), dur: .34 * _pace);
      case 'drop':
        audio.play('play');
        _set(() {
          if (_horses.length != p4Rows) _horses = [for (var r = 0; r < p4Rows; r++) List.filled(p4Cols, 0)];
          _horses[e.target][e.n] = p + 1;
        });
        await _wait(330);
      case 'line':
        audio.play('victory');
        final b = g.board, u = b.width / p4Cols;
        for (var i = 0; i < 4; i++) {
          if (next.info['ln$i'] case final x?) fx.burst(b.topLeft + Offset((x % p4Cols + .5) * u, (x ~/ p4Cols + .5) * u), C.gold, n: 16, kind: Bit.star, size: 4);
        }
        _say(_Banner(tr('QUATRE !', 'FOUR!'), _discColor(p), big: true, sub: _name(p)), 1500);
        await _wait(900);
      default:
        return false;
    }
    commit();
    return true;
  }

  String _passText(int dir) => switch (dir) {
    1 => tr('3 CARTES À GAUCHE', '3 CARDS LEFT'),
    -1 => tr('3 CARTES À DROITE', '3 CARDS RIGHT'),
    2 => tr('3 CARTES EN FACE', '3 CARDS ACROSS'),
    _ => '',
  };

  /// Sens du passage de la donne en cours (même calcul que le moteur).
  int _dameDir(GameView v) {
    final d = v.info['deal'] ?? 1;
    return v.players.length == 4 ? const [0, 1, -1, 2][d % 4] : const [0, 1, -1][d % 3];
  }

  List<(String, Color)> _newChips(GameView v) {
    switch (v.game) {
      case Game.belote:
        final t = v.trump, my = v.me < 0 ? 0 : v.me % 2, sc = v.scores, dp = v.dealPts;
        String n(int team) => sc.length < 2 ? '0' : '${sc[team]}${dp.length == 2 && dp[team] > 0 ? ' +${dp[team]}' : ''}';
        return [
          if (t >= 0) ('${tr('ATOUT', 'TRUMPS')} ${pipName(Pip.values[t]).toUpperCase()}', Pip.values[t].red ? const Color(0xFFE5304E) : const Color(0xFFDDE4F8)),
          if ((v.info['tk'] ?? -1) >= 0) (_name(v.info['tk']!).toUpperCase(), C.gold),
          ('${tr('NOUS', 'US')} ${n(my)}', C.green),
          ('${tr('EUX', 'THEM')} ${n(1 - my)}', C.red),
        ];
      case Game.dame:
        return [
          if (v.phase == Phase.exchange) (_passText(_dameDir(v)), C.gold),
          for (var i = 0; i < v.players.length; i++)
            if (v.scores.length == v.players.length)
              ('${_name(i).toUpperCase()} ${v.scores[i]}${v.dealPts.length > i && v.dealPts[i] > 0 ? ' +${v.dealPts[i]}' : ''}', i == v.me ? C.blue : const Color(0xFF8C98B4)),
        ];
      case Game.rami:
        if (_staged.isEmpty) return const [];
        final pts = _staged.fold(0, (a, m) => a + meldScore(arrangeMeld(m) ?? m));
        return [('${_staged.length} ${tr('GROUPE', 'GROUP')}${_staged.length > 1 ? 'S' : ''} · $pts PTS', C.gold)];
      case Game.puissance4:
        // Couleur des jetons de chacun.
        return [for (var i = 0; i < v.players.length; i++) (_name(i).toUpperCase(), _discColor(i))];
      default:
        return const [];
    }
  }

  // ------------------------------------------------------------ Boutons

  List<Widget>? _newActions(TableGeo g, GameView v) {
    final ok = _canAct, my = ok && v.myTurn;
    switch (v.game) {
      case Game.belote when (v.info['bid'] ?? 0) > 0:
        final up = v.pile.isEmpty || v.pile.first.isEmpty ? null : v.pile.first.first;
        return [
          Btn(tr('PASSER', 'PASS'), my ? () => _do({'a': 'bid', 'tn': v.turnNo}) : null, color: C.panel2),
          if (up != null && v.info['bid'] == 1)
            Btn(tr('PRENDRE', 'TAKE'), my ? () => _do({'a': 'bid', 's': up.pip!.index, 'tn': v.turnNo}) : null, color: C.gold)
          else if (up != null)
            for (final p in Pip.values)
              if (p != up.pip) Btn(pipName(p).toUpperCase(), my ? () => _do({'a': 'bid', 's': p.index, 'tn': v.turnNo}) : null, color: p.red ? C.red : C.blue),
        ];
      case Game.belote || Game.dame:
        return [Btn(tr('JOUER', 'PLAY'), my && _sel.length == 1 ? _play : null, color: C.blue)];
      case Game.rami:
        if (!v.drew) {
          return [
            Btn(tr('PIOCHER', 'DRAW'), ok && v.canDraw ? () => _do({'a': 'draw', 'tn': v.turnNo}) : null, color: C.panel2),
            Btn(tr('PRENDRE', 'TAKE'), my && v.seen.isNotEmpty ? () => _do({'a': 'take', 'tn': v.turnNo}) : null, color: C.blue),
          ];
        }
        final opened = v.info['o${v.me}'] == 1, staged = _stagedIds;
        final sel = _selected.where((x) => !staged.contains(x.id)).toList();
        final valid = sel.length >= 3 && arrangeMeld(sel) != null;
        final groups = [..._staged, if (valid) sel];
        final pts = groups.fold(0, (a, m) => a + meldScore(arrangeMeld(m)!));
        return [
          if (!opened) Btn('+ ${tr('GROUPE', 'GROUP')}', my && valid ? () => _set(() => (_staged = [..._staged, sel], _sel = {})) : null, color: C.panel2),
          Btn(
            opened || groups.isEmpty ? tr('POSER', 'MELD') : '${tr('POSER', 'MELD')} $pts',
            my && groups.isNotEmpty && (opened || pts >= RamiEngine.openPoints) ? () => _meld(v, groups) : null,
            color: C.gold,
          ),
          Btn(tr('JETER', 'DISCARD'), my && sel.length == 1 && _staged.isEmpty ? () => _play(sel) : null, color: C.blue),
        ];
      case Game.puissance4:
        return const [];
      default:
        return null;
    }
  }

  void _meld(GameView v, List<List<GameCard>> groups) {
    c.act({
      'a': 'meld',
      'm': [for (final m in groups) GameCard.codes(m)],
      'tn': v.turnNo,
    });
    audio.tap();
    _set(() {
      _staged = [];
      _sel = {};
    });
  }

  /// Rami : un appui sur une carte d'un groupe en attente le défait.
  bool _unstage(GameCard x) {
    final i = _staged.indexWhere((m) => m.any((c) => c.id == x.id));
    if (i < 0) return false;
    audio.play('select');
    _set(() => _staged = [..._staged]..removeAt(i));
    return true;
  }

  // ------------------------------------------------------------ Rami

  double _meldW(TableGeo g) => (g.pileW * .62).clamp(30.0, 64.0);

  List<Widget> _ramiTable(TableGeo g, GameView v) {
    final w = _meldW(g), h = w / kCardRatio, step = w * .3;
    final opened = v.me >= 0 && v.info['o${v.me}'] == 1, staged = _stagedIds;
    final sel = _selected.where((x) => !staged.contains(x.id)).toList();
    bool fits(int k) => v.myTurn && v.drew && opened && sel.isNotEmpty && _canAct && arrangeMeld([...v.pile[k], ...sel]) != null;
    final take = v.myTurn && !v.drew && _canAct && v.seen.isNotEmpty;
    return [
      Positioned.fromRect(
        rect: g.melds,
        child: SingleChildScrollView(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final (k, m) in v.pile.indexed)
                GestureDetector(
                  onTap: fits(k)
                      ? () {
                          c.act({'a': 'add', 'k': k, 'c': GameCard.codes(sel), 'tn': v.turnNo});
                          audio.tap();
                          _set(() => _sel = {});
                        }
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(w * .14),
                      border: Border.all(color: fits(k) ? C.gold : Colors.transparent, width: 2),
                      boxShadow: fits(k) ? [BoxShadow(color: C.gold.withValues(alpha: .5), blurRadius: 12)] : const [],
                    ),
                    child: SizedBox(
                      width: w + step * (m.length - 1),
                      height: h,
                      child: Stack(
                        children: [
                          for (final (i, x) in m.indexed)
                            Positioned(
                              left: i * step,
                              child: CardView(card: x, width: w),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      Positioned.fromRect(
        rect: g.pile,
        child: GestureDetector(
          onTap: take ? () => _do({'a': 'take', 'tn': v.turnNo}) : null,
          child: v.seen.isEmpty
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(g.pileW * .1),
                    border: Border.all(color: Colors.white24, width: 2.5),
                  ),
                )
              : Transform.rotate(
                  angle: GameScreenState._tilt(v.seen.last.id),
                  child: CardView(card: v.seen.last, width: g.pileW, glow: take && app.settings.assist ? C.gold : null),
                ),
        ),
      ),
    ];
  }

  // ------------------------------------------------------------ 4 en ligne

  List<Widget> _p4Board(TableGeo g, GameView v) {
    final b = g.board, u = b.width / p4Cols, can = v.myTurn && _canAct && v.me >= 0;
    final grid = _horses.length == p4Rows ? _horses : v.horses;
    if (grid.length != p4Rows) return const [];
    final win = {for (var i = 0; i < 4; i++) ?v.info['ln$i']};
    return [
      Positioned.fromRect(
        rect: b.inflate(u * .12).shift(Offset(0, u * .12)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(u * .4),
            boxShadow: const [BoxShadow(color: Color(0xAA000000), blurRadius: 28, spreadRadius: 2)],
          ),
        ),
      ),
      Positioned.fromRect(
        rect: b,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(u * .3),
          child: const ColoredBox(color: Color(0xFF07112E)),
        ),
      ),
      for (var r = 0; r < p4Rows; r++)
        for (var k = 0; k < p4Cols; k++)
          if (grid[r][k] > 0)
            Positioned(
              key: ValueKey('d$r-$k-${grid[r][k]}'),
              left: b.left + k * u + u * .09,
              top: b.top + r * u + u * .09,
              child: _Disc(size: u * .82, color: _discColor(grid[r][k] - 1), fall: (r + 1) * u, win: win.contains(r * p4Cols + k)),
            ),
      Positioned.fromRect(
        rect: b,
        child: IgnorePointer(child: CustomPaint(painter: _GridFrame())),
      ),
      if (can && _col != null && p4Drop(grid, _col!) >= 0)
        Positioned(
          left: b.left + _col! * u + u * .12,
          top: b.top - u * .95,
          child: IgnorePointer(
            child: Opacity(
              opacity: .75,
              child: _Disc(size: u * .76, color: _discColor(v.me), fall: 0),
            ),
          ),
        ),
      for (var k = 0; k < p4Cols; k++)
        Positioned(
          left: b.left + k * u,
          top: b.top - u,
          width: u,
          height: b.height + u,
          child: MouseRegion(
            cursor: can && p4Drop(grid, k) >= 0 ? SystemMouseCursors.click : MouseCursor.defer,
            onEnter: (_) => _set(() => _col = k),
            onExit: (_) => _col == k ? _set(() => _col = null) : null,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: can && p4Drop(grid, k) >= 0 ? () => _do({'a': 'drop', 'k': k, 'tn': v.turnNo}) : null),
          ),
        ),
    ];
  }
}

Color _discColor(int seat) => seat == 0 ? const Color(0xFFE5304E) : const Color(0xFFF2C230);

/// Jeton : il tombe dans sa colonne à son apparition.
class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.color, required this.fall, this.win = false});
  final double size, fall;
  final Color color;
  final bool win;

  @override
  Widget build(BuildContext context) {
    final disc = CustomPaint(size: Size.square(size), painter: _DiscPainter(color, win));
    if (fall <= 0 || app.settings.reduceMotion) return win ? Pulse(child: disc) : disc;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: (260 + fall * .9).round().clamp(260, 620)),
      curve: Curves.bounceOut,
      builder: (_, t, w) => Transform.translate(offset: Offset(0, -(1 - t) * fall), child: w),
      child: win ? Pulse(child: disc) : disc,
    );
  }
}

class _DiscPainter extends CustomPainter {
  _DiscPainter(this.k, this.win);
  final Color k;
  final bool win;

  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2, o = Offset(r, r), box = Rect.fromCircle(center: o, radius: r);
    c
      ..drawCircle(o, r, grad(box, [shade(k, .45), k, shade(k, -.45)]))
      ..drawCircle(o, r * .72, line(shade(k, -.35), r * .08))
      ..drawCircle(o, r * .62, grad(box, [shade(k, .25), shade(k, -.2)]))
      ..drawCircle(o - Offset(r * .3, r * .35), r * .16, fill(Colors.white.withValues(alpha: .45)));
    if (win) c.drawCircle(o, r * .94, line(Colors.white, r * .12));
  }

  @override
  bool shouldRepaint(_DiscPainter o) => o.k != k || o.win != win;
}

/// Grille bleue percée de 42 trous.
class _GridFrame extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final u = s.width / p4Cols, box = Offset.zero & s;
    final holes = Path()..fillType = PathFillType.evenOdd;
    holes.addRRect(RRect.fromRectXY(box, u * .3, u * .3));
    for (var r = 0; r < p4Rows; r++) {
      for (var k = 0; k < p4Cols; k++) {
        holes.addOval(Rect.fromCircle(center: Offset((k + .5) * u, (r + .5) * u), radius: u * .41));
      }
    }
    c.drawPath(holes, grad(box, const [Color(0xFF3B78FF), Color(0xFF1F4FD8), Color(0xFF0E2A7A)]));
    for (var r = 0; r < p4Rows; r++) {
      for (var k = 0; k < p4Cols; k++) {
        final o = Offset((k + .5) * u, (r + .5) * u);
        c
          ..drawCircle(o, u * .41, line(const Color(0xFF0A1C55), u * .05))
          ..drawCircle(o + Offset(0, -u * .02), u * .44, line(Colors.white.withValues(alpha: .12), u * .03));
      }
    }
    c.drawRRect(RRect.fromRectXY(box.deflate(1), u * .3, u * .3), line(const Color(0xFF8FB2FF), 2));
  }

  @override
  bool shouldRepaint(_GridFrame o) => false;
}
