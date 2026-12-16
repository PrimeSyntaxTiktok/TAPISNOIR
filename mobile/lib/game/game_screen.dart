/// Écran de partie : table, main, actions et mise en scène des événements.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../core/native.dart';
import '../core/session.dart';
import '../screens/rules.dart';
import '../screens/settings.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/fx.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'geo.dart';
import 'parts.dart';
import 'results.dart';

class _Banner {
  const _Banner(this.text, this.color, {this.sub, this.paint, this.big = false});
  final String text;
  final String? sub;
  final Color color;
  final bool big;
  final void Function(Canvas, Rect)? paint;
}

class GameScreen extends StatefulWidget {
  const GameScreen(this.session, {super.key});
  final GameSession session;
  @override
  State<GameScreen> createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late final Fx fx = Fx(this);
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 9));
  final _scroll = ScrollController();
  final Queue<(List<GameEvent>, GameView)> _queue = Queue();
  GameSession get s => widget.session;
  RoomClient get c => s.client;

  GameView? _v;
  TableGeo? _geo;
  List<List<GameCard>> _pile = [];
  GameCard? _top;
  Set<int> _sel = {}, _incoming = {}, _gone = {};
  List<GameCard>? _targeting, _sent;
  GameCard? _drag;
  Offset _dragAt = Offset.zero;
  _Banner? _banner;
  Timer? _bannerOff;
  final Map<int, (String, Color)> _tags = {};
  final Map<int, String> _emotes = {}, _bubbles = {};
  int? _hover;
  int _chatSeen = 0, _unread = 0, _shake = 0, _tickAt = -1;
  bool _running = false, _menuOpen = false, _leaving = false, _celebrated = false;
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    if (!app.settings.reduceMotion) unawaited(_spin.repeat());
    audio.music('music_game');
    _chatSeen = c.chat.lastOrNull?.seq ?? 0;
    s.addListener(_onChange);
    if (Native.pc) HardwareKeyboard.instance.addHandler(_key);
    c
      ..onEvents = _onEvents
      ..onError = _onError
      ..onEmote = _onEmote;
    _v = c.view;
    _syncPile();
    _clock = Timer.periodic(const Duration(milliseconds: 250), (_) => _countdown());
    WidgetsBinding.instance.addPostFrameCallback((_) => _onChange());
  }

  @override
  void dispose() {
    if (Native.pc) HardwareKeyboard.instance.removeHandler(_key);
    _clock.cancel();
    _bannerOff?.cancel();
    if (!s.closed) {
      s.removeListener(_onChange);
      c
        ..onEvents = null
        ..onError = null
        ..onEmote = null;
    }
    fx.dispose();
    _spin.dispose();
    _scroll.dispose();
    audio.music('music_menu');
    super.dispose();
  }

  // ------------------------------------------------------------ Réception

  // Une animation peut finir après la fermeture de l'écran.
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  void _onChange() {
    if (!mounted || _leaving) return;
    if (c.bye != null || c.status == LinkStatus.closed) {
      toast(errText(c.bye ?? 'network'), color: C.red);
      unawaited(_quit());
      return;
    }
    if (s.kind != SessionKind.offline && c.room == RoomStatus.lobby) {
      _leaving = true;
      Navigator.of(context).popUntil((r) => r.settings.name == 'lobby' || r.isFirst);
      return;
    }
    if (s.paused && !_menuOpen) unawaited(_menu());
    if (!_running && _queue.isEmpty && c.view != null) {
      _v = c.view;
      _syncPile();
    }
    if (c.over == null) _celebrated = false;
    _readChat();
    setState(() {});
  }

  void _readChat() {
    for (final l in c.chat.where((l) => l.seq > _chatSeen)) {
      _chatSeen = l.seq;
      if (s.muted.contains(l.from) || app.cloud.blocked.containsKey(l.from)) continue;
      final seat = _v?.players.indexWhere((p) => p.id == l.from) ?? -1;
      if (l.from != c.myId) _unread++;
      if (seat < 0) continue;
      final t = _bubbles[seat] = l.quick != null ? quickText(l.quick!) : l.text ?? '';
      Timer(const Duration(milliseconds: 3600), () {
        if (mounted && _bubbles[seat] == t) setState(() => _bubbles.remove(seat));
      });
    }
  }

  void _onEmote(String from, String e) {
    final seat = _v?.players.indexWhere((p) => p.id == from) ?? -1;
    if (seat < 0 || !mounted || s.muted.contains(from) || app.cloud.blocked.containsKey(from)) return;
    setState(() => _emotes[seat] = e);
    Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _emotes.remove(seat));
    });
  }

  void _onError(String code) {
    if (!mounted) return;
    _sent = null;
    _fail(code);
  }

  void _fail(String code) {
    audio
      ..play('error')
      ..buzz(1);
    setState(() => _shake++);
    _say(_Banner(errText(code), C.red), 1300);
  }

  void _say(_Banner b, int ms) {
    _bannerOff?.cancel();
    if (!mounted) return;
    setState(() => _banner = b);
    _bannerOff = Timer(Duration(milliseconds: ms), () {
      if (mounted) setState(() => _banner = null);
    });
  }

  void _tag(int seat, String t, Color k) {
    if (!mounted) return;
    final v = _tags[seat] = (t, k);
    setState(() {});
    Timer(const Duration(milliseconds: 1100), () {
      if (mounted && _tags[seat] == v) setState(() => _tags.remove(seat));
    });
  }

  void _countdown() {
    final v = c.view;
    if (v == null || s.paused || !(v.myTurn || v.mustReact)) return;
    final n = c.leftMs() ~/ 1000;
    if (n < 5 && n >= 0 && n != _tickAt) audio.play('tick', volume: .7);
    _tickAt = n;
  }

  // ------------------------------------------------------------ Mise en scène

  /// Accélère quand les coups s'accumulent, pour rester calé sur la partie.
  double get _pace => app.settings.reduceMotion
      ? .45
      : _queue.length > 3
      ? .25
      : _queue.length > 1
      ? .55
      : 1;
  Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: (ms * _pace).round()));

  void _onEvents(List<GameEvent> e, GameView v) {
    _queue.add((e, v));
    if (!_running) unawaited(_run());
  }

  Future<void> _run() async {
    _running = true;
    while (_queue.isNotEmpty && mounted) {
      if (_queue.length > 7) {
        // Retour d'arrière-plan : on saute directement à l'état actuel.
        _queue.clear();
        if (c.view case final l?) _commit(l);
        break;
      }
      final (e, v) = _queue.removeFirst();
      await _batch(e, v);
    }
    _running = false;
    if (!mounted) return;
    _v = c.view ?? _v;
    _incoming = {};
    _gone = {};
    _syncPile();
    if (c.over != null && !_celebrated && _v!.me >= 0) {
      _celebrated = true;
      final won = (c.over!['ranks'] as List)[_v!.me] == 1;
      audio.play(won ? 'victory' : 'defeat');
      if (won) fx.victory(app.profile.equipped['effect']!, _geo!.size);
    }
    setState(() {});
  }

  void _syncPile() {
    final v = _v;
    if (v == null) return;
    _pile = List.of(v.pile);
    _top = v.topPower;
  }

  void _commit(GameView v) {
    if (!mounted) return;
    setState(() {
      _v = v;
      _sent = null;
      _gone = {};
      final ids = v.hand.map((c) => c.id).toSet();
      _sel = v.myTurn || v.mustExchange || _sel.length == 1 ? _sel.intersection(ids) : {};
      if (!v.myTurn) _targeting = null;
    });
  }

  String _back(int seat) => c.member(_v!.players[seat].id)?.back ?? 'classic';
  String _name(int seat) => seat == _v?.me ? tr('Toi', 'You') : c.member(_v!.players[seat].id)?.name ?? '?';
  Offset _at(int seat) => _geo!.seatCenter(seat);
  double _wAt(int seat) => seat == _v?.me ? _geo!.cardW : 34 * _geo!.scale;

  List<GameCard> get _hand => sortHand(_v!.hand, app.settings.sort);
  Offset _cardAt(int id) {
    final g = _geo!, h = _hand, i = h.indexWhere((c) => c.id == id), n = h.length;
    if (i < 0) return g.hand.center;
    final step = handStep(g.hand.width, g.cardW, n), total = step * (n - 1) + g.cardW;
    final x0 = total > g.hand.width - 18 ? 10 - (_scroll.hasClients ? _scroll.offset : 0) : (g.hand.width - total) / 2;
    return Offset(g.hand.left + x0 + i * step + g.cardW / 2, g.hand.bottom - g.cardW / kCardRatio / 2 - 2);
  }

  Future<void> _batch(List<GameEvent> events, GameView next) async {
    if (_geo == null || _v == null || _v!.players.length != next.players.length) {
      _commit(next);
      _syncPile();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _geo == null) return;
    }
    var committed = false;
    // Les cartes reçues restent cachées jusqu'à leur arrivée en main.
    final mine = {
      for (final e in events)
        if (e.type != 'steal' && e.type != 'tribute' && e.type != 'gift' || e.target == next.me) ...e.private.map((c) => c.id),
    };
    void commit() {
      if (committed) return;
      committed = true;
      _incoming = mine;
      _commit(next);
    }

    for (final e in events) {
      if (!mounted) return;
      final g = _geo!, size = g.size, p = e.player, t = e.target, pile = g.pile.center;
      switch (e.type) {
        case 'deal':
          _pile = [];
          _top = null;
          _incoming = next.hand.map((c) => c.id).toSet();
          committed = true;
          _commit(next);
          _say(_Banner('${tr('MANCHE', 'ROUND')} ${next.round}', C.gold, big: true, sub: next.config.rounds > 1 && !next.config.survival ? '${next.round} / ${next.config.rounds}' : null), 1300);
          await _deal(next);
          _incoming = {};
        case 'turn':
          commit();
          if (p == next.me && next.myTurn) {
            audio
              ..play('turn')
              ..buzz(1);
          }
        case 'play':
          await _playCards(e, next);
          commit();
          _pileUp(e);
          if (e.cards.length > 1) {
            final n = e.cards.length;
            audio.play('combo');
            fx.combo(pile, n, suitColor(e.cards.last.suit!));
            if (n > 2) _say(_Banner([tr('PAIRE', 'PAIR'), tr('BRELAN', 'TRIPLE'), tr('CARRÉ', 'QUAD')][n - 2], C.gold, big: n > 2), 800);
            await _wait(260);
          } else if (e.cards.first.isPower) {
            fx
              ..ring(pile, powerColor(e.cards.first.power!), g.pileW * 1.5)
              ..burst(pile, powerColor(e.cards.first.power!), n: 20);
          }
          await _wait(140);
        case 'attack':
          commit();
          audio.play('attack');
          if (t == next.me) audio.buzz(2);
          fx.attack(pile, _at(t), size);
          _tag(t, '+${e.n}', C.red);
          await _wait(520);
        case 'block':
          commit();
          audio.play('block');
          fx.block(_at(t));
          await _wait(420);
        case 'blocked':
          commit();
          _tag(t, tr('BLOQUÉ', 'BLOCKED'), const Color(0xFF7F90B8));
          await _wait(260);
        case 'shield':
          await _playCards(e, next);
          commit();
          _pileUp(e);
          audio
            ..play('shield')
            ..buzz(1);
          fx.shield(_at(p));
          await _wait(520);
        case 'reverse':
          commit();
          audio.play('reverse');
          fx.reverse(pile, g.pileW * 1.25, e.n);
          await _wait(420);
        case 'domination':
          commit();
          audio
            ..play('domination')
            ..buzz(2);
          fx.domination(pile, size.shortestSide * .75);
          await _wait(560);
        case 'swap':
          audio.play('swap');
          unawaited(_flyHands([(p, t), (t, p)]));
          _incoming = {..._incoming, if (p == next.me || t == next.me) ...next.hand.map((c) => c.id)};
          if (p == next.me || t == next.me) _gone = _v!.hand.map((c) => c.id).toSet();
          setState(() {});
          await _wait(460);
          mine.clear();
          commit();
        case 'chaos':
          audio
            ..play('chaos')
            ..buzz(2);
          _gone = _v!.hand.map((c) => c.id).toSet();
          setState(() {});
          fx.chaos(pile, size.shortestSide * .5);
          await _flyHands([for (final i in next.activeSeats) (i, -1)]);
          await _wait(320);
          committed = false;
          mine
            ..clear()
            ..addAll(next.hand.map((c) => c.id));
          commit();
          await _flyHands([for (final i in next.activeSeats) (-1, i)]);
          setState(() => _incoming = {});
        case 'steal' || 'gift' || 'tribute':
          audio.play('steal');
          final open = e.private;
          if (p == next.me) _gone = {..._gone, ...open.map((c) => c.id)};
          final from = p == next.me && open.isNotEmpty ? _cardAt(open.first.id) : _at(p);
          if (t == next.me) commit();
          setState(() {});
          if (e.type == 'tribute' && (p == next.me || t == next.me)) {
            _say(_Banner(p == next.me ? tr('Tu donnes à ${_name(t)}', 'You give to ${_name(t)}') : tr('${_name(p)} te donne', '${_name(p)} gives you'), C.gold), 1200);
          }
          await Future.wait([
            for (var i = 0; i < max(1, e.n); i++)
              fx.fly(
                from,
                t == next.me && i < open.length ? _cardAt(open[i].id) : _at(t),
                card: i < open.length ? open[i] : null,
                back: _back(p),
                w0: _wAt(p),
                w1: _wAt(t),
                dur: .5 * _pace,
                delay: i * .12 * _pace,
                turn: pi * 2,
                arc: 90,
              ),
          ]);
          setState(() => _incoming = _incoming.difference(open.map((c) => c.id).toSet()));
          commit();
        case 'draw':
          commit();
          if (e.key == 'penalty') _tag(p, '+${e.n}', C.red);
          await _drawCards(e, next);
        case 'pass':
          commit();
          audio.play('pass');
          _tag(p, tr('PASSE', 'PASS'), const Color(0xFF56617E));
          await _wait(220);
        case 'pileWon':
          if (_pile.isNotEmpty) {
            final won = [for (final l in _pile.reversed.take(2)) ...l];
            setState(() => _pile = []);
            audio.play('select');
            await Future.wait([for (var i = 0; i < min(5, won.length); i++) fx.fly(pile, _at(p), card: won[i], w0: g.pileW, w1: 10, dur: .34 * _pace, delay: i * .03, turn: 1.4)]);
          }
        case 'reshuffle':
          audio.play('deal');
          _say(_Banner(tr('Pioche remélangée', 'Deck reshuffled'), C.blue), 900);
        case 'called':
          commit();
          audio
            ..play('call')
            ..buzz(1);
          _tag(p, 'CHAOS !', C.violet);
          fx
            ..ring(_at(p), C.violet, 110)
            ..burst(_at(p), C.violet, n: 24);
          await _wait(240);
        case 'reported':
          commit();
          audio.play('error');
          _say(_Banner(tr('${_name(t)} a oublié CHAOS !', '${_name(t)} forgot CHAOS!'), C.red, sub: '+${e.n}'), 1400);
          await _wait(400);
        case 'event':
          final k = ChaosEvent.values.byName(e.key!);
          audio
            ..play('event')
            ..buzz(2);
          fx
            ..flash(size, eventColor(k), dur: .8)
            ..jolt(.6);
          _say(_Banner(eventName(k).toUpperCase(), eventColor(k), sub: eventText(k), big: true), 2300);
          await _wait(1300);
          if (k == ChaosEvent.reshuffle) {
            mine.addAll(next.hand.map((c) => c.id));
            _gone = _v!.hand.map((c) => c.id).toSet();
            committed = false;
            setState(() {});
            await _flyHands([for (final i in next.activeSeats) (i, -1)]);
            commit();
            await _flyHands([for (final i in next.activeSeats) (-1, i)]);
            setState(() => _incoming = {});
          }
        case 'timeout':
          commit();
          _tag(p, tr('TEMPS', 'TIME'), C.red);
        case 'timeUp':
          _say(_Banner(tr('TEMPS ÉCOULÉ', 'TIME UP'), C.red, big: true), 1300);
          await _wait(900);
        case 'finish':
          commit();
          final i = titleIndex(e.n, next.players.length);
          audio.play(e.n == 1 ? 'reward' : 'notify');
          fx.burst(_at(p), titleColors[i], n: 40, kind: Bit.star, size: 6, life: 1.1);
          _say(_Banner(titleNames(app.settings.lang)[i].toUpperCase(), titleColors[i], sub: _name(p), big: e.n == 1, paint: (c, r) => paintTitle(c, r, i)), 1300);
          await _wait(650);
        case 'roundEnd':
          await _wait(700);
      }
    }
    commit();
    if (mounted) setState(() => _incoming = {});
  }

  void _pileUp(GameEvent e) => setState(() {
    if (e.cards.first.isPower) {
      _top = e.cards.first;
      _pile = [];
    } else {
      _top = null;
      _pile = [..._pile, e.cards];
    }
  });

  Future<void> _playCards(GameEvent e, GameView next) async {
    final g = _geo!, me = e.player == next.me, n = e.cards.length;
    final from = [for (final c in e.cards) me ? _cardAt(c.id) - Offset(0, _sel.contains(c.id) ? 20 : 0) : _at(e.player)];
    if (me) setState(() => _gone = {..._gone, ...e.cards.map((c) => c.id)});
    audio.play('play');
    await Future.wait([
      for (var i = 0; i < n; i++)
        fx.fly(from[i], _pileSpot(i, n), card: e.cards[i], attack: next.config.attackCount, w0: _wAt(e.player), w1: g.pileW, dur: .3 * _pace, delay: i * .05 * _pace, turn: _tilt(e.cards[i].id)),
    ]);
  }

  Offset _pileSpot(int i, int n) => _geo!.pile.center + Offset((i - (n - 1) / 2) * _geo!.pileW * .27, 0);
  static double _tilt(int id) => ((id * 47) % 13 - 6) * .022;

  Future<void> _drawCards(GameEvent e, GameView next) async {
    final g = _geo!, me = e.player == next.me, n = min(e.n, 6);
    audio.play('draw');
    await Future.wait([
      for (var i = 0; i < n; i++)
        fx
            .fly(
              g.deck.center,
              me && i < e.private.length ? _cardAt(e.private[i].id) : _at(e.player),
              card: me && i < e.private.length ? e.private[i] : null,
              w0: g.deck.width,
              w1: _wAt(e.player),
              dur: .34 * _pace,
              delay: i * .11 * _pace,
            )
            .then((_) {
              if (!mounted || !me || i >= e.private.length) return;
              audio.play('select', volume: .5);
              setState(() => _incoming = {..._incoming}..remove(e.private[i].id));
            }),
    ]);
  }

  Future<void> _deal(GameView v) async {
    final g = _geo!, seats = v.activeSeats.toList(), n = min(7, v.config.handSize), hand = _hand;
    audio.play('deal');
    await Future.wait([
      for (var k = 0; k < n; k++)
        for (var i = 0; i < seats.length; i++)
          fx
              .fly(
                g.deck.center,
                seats[i] == v.me && k < hand.length ? _cardAt(hand[k].id) : _at(seats[i]),
                card: seats[i] == v.me && k < hand.length ? hand[k] : null,
                w0: g.deck.width,
                w1: _wAt(seats[i]),
                dur: .3 * _pace,
                delay: (k * .09 + i * .02) * _pace,
              )
              .then((_) {
                if (!mounted || seats[i] != v.me) return;
                setState(() => _incoming = k == n - 1 ? {} : ({..._incoming}..remove(hand[min(k, hand.length - 1)].id)));
              }),
    ]);
  }

  /// Mains entières qui se déplacent ; −1 désigne le centre. Toujours face cachée.
  Future<void> _flyHands(List<(int, int)> moves) => Future.wait([
    for (final (a, b) in moves)
      for (var i = 0; i < 4; i++)
        fx.fly(
          a < 0 ? _geo!.pile.center : _at(a) + Offset(i * 8 - 12, 0),
          b < 0 ? _geo!.pile.center : _at(b) + Offset(i * 8 - 12, 0),
          back: _back(a < 0 ? b : a),
          w0: a < 0 ? _geo!.pileW * .7 : _wAt(a) * .9,
          w1: b < 0 ? _geo!.pileW * .7 : _wAt(b) * .9,
          dur: .44 * _pace,
          delay: i * .04 * _pace,
          turn: pi * 2,
          arc: 60,
        ),
  ]);

  // ------------------------------------------------------------ Actions du joueur

  bool get _canAct => !_running && _sent == null && !s.paused && _v == c.view;

  List<GameCard> get _selected => [
    for (final x in _v!.hand)
      if (_sel.contains(x.id)) x,
  ];

  void _tapCard(GameCard x) {
    final v = _v!;
    audio
      ..play('select')
      ..buzz(0);
    setState(() {
      _targeting = null;
      _sel = nextSelection(v, _sel, x);
    });
  }

  void _play([List<GameCard>? cards]) {
    final v = c.view;
    if (v == null || !_canAct) return;
    if (!v.myTurn) return _fail('notYourTurn');
    final l = cards ?? _selected;
    final e = checkPlay(v.table, l);
    if (e != null) return _fail(e);
    final p = l.first.power;
    if (p != null && p.needsTarget) {
      final t = v.activeSeats.where((i) => i != v.me).toList();
      if (t.length == 1) {
        unawaited(_aim(l, t.first));
      } else {
        setState(() {
          _sel = {l.first.id};
          _targeting = l;
        });
      }
      return;
    }
    _emitPlay(l, null);
  }

  Future<void> _aim(List<GameCard> l, int seat) async {
    final v = c.view!;
    setState(() => _targeting = null);
    if (l.first.power == Power.swap && app.settings.confirmSwap) {
      final ok = await confirm(
        context,
        tr('Échanger avec ${_name(seat)} ?', 'Swap with ${_name(seat)}?'),
        tr('Échanger', 'Swap'),
        text: tr('Tes ${v.hand.length - 1} cartes contre ses ${v.players[seat].count}.', 'Your ${v.hand.length - 1} cards for their ${v.players[seat].count}.'),
        color: powerColor(Power.swap),
      );
      if (!ok || !mounted || c.view == null || !c.view!.myTurn) return;
    }
    _emitPlay(l, seat);
  }

  void _emitPlay(List<GameCard> l, int? target) {
    setState(() => _sent = l);
    c.act({'a': 'play', 'c': GameCard.codes(l), 'g': ?target, 'tn': c.view!.turnNo});
    // Si aucune réponse n'arrive, la main redevient utilisable.
    Timer(const Duration(seconds: 4), () {
      if (mounted && _sent == l) setState(() => _sent = null);
    });
  }

  void _do(Map<String, dynamic> a) {
    audio.tap();
    c.act(a);
  }

  static const _digits = [
    PhysicalKeyboardKey.digit1, PhysicalKeyboardKey.digit2, PhysicalKeyboardKey.digit3, PhysicalKeyboardKey.digit4, PhysicalKeyboardKey.digit5, //
    PhysicalKeyboardKey.digit6, PhysicalKeyboardKey.digit7, PhysicalKeyboardKey.digit8, PhysicalKeyboardKey.digit9, PhysicalKeyboardKey.digit0,
  ];

  /// Clavier du PC : mêmes actions que les boutons, mêmes contrôles.
  bool _key(KeyEvent e) {
    final v = _v;
    if (e is! KeyDownEvent || v == null || v.me < 0 || c.over != null || !mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    // Touche physique : sur un clavier français, les chiffres demandent Maj.
    final k = e.logicalKey, hand = _hand, n = _digits.indexOf(e.physicalKey), right = k == LogicalKeyboardKey.arrowRight;
    final enter = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter, space = k == LogicalKeyboardKey.space;
    if (n >= 0) {
      if (n < hand.length) _tapCard(hand[n]);
    } else if (right || k == LogicalKeyboardKey.arrowLeft) {
      if (hand.isEmpty) return true;
      final i = hand.indexWhere((x) => _sel.contains(x.id));
      _sel = {};
      _tapCard(hand[i < 0 ? (right ? 0 : hand.length - 1) : (i + (right ? 1 : -1)) % hand.length]);
    } else if (!_canAct) {
      return false;
    } else if (v.mustReact) {
      if (k == LogicalKeyboardKey.keyB && v.hand.any((x) => x.power == Power.shield)) {
        _do({'a': 'react', 'k': 'shield'});
      } else if (enter || space) {
        _do({'a': 'react', 'k': 'accept'});
      }
    } else if (enter) {
      if (v.mustExchange) {
        _give();
      } else if (v.myTurn && _sel.isNotEmpty) {
        _play();
      }
    } else if (space) {
      if (v.canDraw) {
        _do({'a': 'draw'});
      } else if (v.canPass) {
        _do({'a': 'pass'});
      }
    } else if (k == LogicalKeyboardKey.keyC) {
      if (v.players[v.me].windowOpen || (v.config.lastCardRule && v.myTurn && !v.preCalled && v.hand.length >= 2 && v.hand.length <= 3)) _do({'a': 'call'});
    } else {
      return false;
    }
    return true;
  }

  void _give() {
    final l = _selected;
    if (l.length == 1) _do({'a': 'give', 'c': l.first.code});
  }

  Future<void> _menu() async {
    if (_menuOpen) return;
    _menuOpen = true;
    s.pause();
    final solo = s.kind == SessionKind.offline;
    final r = await popup<String>(
      context,
      width: 340,
      (x) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(solo ? 'PAUSE' : modeName(c.config.mode), style: display(28)),
          if (c.code.length == 6) Text(c.code, style: display(18, color: C.grey, spacing: 3)),
          const SizedBox(height: 18),
          for (final (k, t, i, col) in [
            ('go', tr('Reprendre', 'Resume'), Icons.play_arrow_rounded, C.blue),
            ('rules', tr('Règles', 'Rules'), Icons.menu_book_rounded, C.panel2),
            ('settings', tr('Réglages', 'Settings'), Icons.tune_rounded, C.panel2),
            ('quit', tr('Quitter', 'Leave'), Icons.logout_rounded, C.red),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Btn(t, () => Navigator.pop(x, k), icon: i, color: col, height: 50),
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (r == 'rules') await go(context, RulesScreen(config: c.config));
    if (r == 'settings' && mounted) await go(context, const SettingsScreen());
    _menuOpen = false;
    if (!mounted) return;
    if (r == 'quit') {
      final risky = (!solo || s.cupStage) && c.over == null && c.room == RoomStatus.playing && (_v?.me ?? -1) >= 0;
      final ok =
          !risky ||
          await confirm(
            context,
            tr('Abandonner la partie ?', 'Abandon the game?'),
            tr('Abandonner', 'Abandon'),
            text: c.ranked
                ? tr('Tu perdras des points de classement.', 'You will lose rating points.')
                : s.cupStage
                ? tr('Tu quittes la coupe.', 'You leave the cup.')
                : tr('Un bot prendra ta place.', 'A bot will take your seat.'),
          );
      if (ok) return _quit();
    }
    if (solo) {
      _queue.clear();
      await s.unpause();
    }
    if (mounted) setState(() {});
  }

  Future<void> _quit() async {
    if (_leaving) return;
    _leaving = true;
    final nav = Navigator.of(context);
    s.removeListener(_onChange);
    await s.leave();
    nav.popUntil((r) => r.isFirst || r.settings.name == 'cup');
  }

  // ------------------------------------------------------------ Affichage

  @override
  Widget build(BuildContext context) => FullScreen(child: _page(context));

  Widget _page(BuildContext context) {
    final v = _v, pad = MediaQuery.paddingOf(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (did) return;
        if (_targeting != null) {
          setState(() => _targeting = null);
        } else {
          unawaited(_menu());
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            TableBackground(app.profile.equipped['table']!),
            if (v == null)
              const Center(child: CircularProgressIndicator())
            else
              LayoutBuilder(
                builder: (_, box) {
                  final g = _geo = TableGeo(box.biggest, seats: v.players.length, me: v.me, top: pad.top, bottom: max(6, pad.bottom), left: pad.left, right: pad.right);
                  return AnimatedBuilder(
                    animation: fx,
                    builder: (_, w) => fx.shake == 0 ? w! : Transform.translate(offset: Offset(sin(fx.shake * 41) * 7 * fx.shake, cos(fx.shake * 53) * 5 * fx.shake), child: w),
                    child: _table(g, v),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _table(TableGeo g, GameView v) {
    final spect = v.me < 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: g.table,
          child: CustomPaint(painter: _Direction(_spin, g.pile.center - g.table.topLeft - Offset(g.pileW * .57, 0), g.pileW * 1.42, v.direction, tableAccent(app.profile.equipped['table']!))),
        ),
        _topBar(g, v),
        _deck(g, v),
        ..._pileCards(g),
        _status(g, v),
        for (var i = 0; i < v.players.length; i++)
          if (i != v.me)
            Positioned.fromRect(
              rect: g.seatRects[i],
              child: SeatView(
                session: s,
                view: v,
                seat: i,
                scale: g.scale,
                tag: _tags[i],
                emote: _emotes[i],
                bubble: _bubbles[i],
                targetable: _targeting != null && v.players[i].active,
                onTap: () {
                  if (_targeting != null && v.players[i].active) {
                    unawaited(_aim(_targeting!, i));
                  } else if (c.member(v.players[i].id) case final m?) {
                    unawaited(openMember(context, s, m));
                  }
                },
                onReport: spect || (v.config.teams && v.players[i].team == v.players[v.me].team) ? null : () => _do({'a': 'report', 'g': i}),
              ),
            ),
        if (!spect) ...[
          _meBox(g, v),
          _handView(g, v),
          Positioned.fromRect(rect: g.actions, child: _actions(g, v)),
        ] else
          Positioned.fromRect(
            rect: g.hand,
            child: Center(
              child: Text(tr('SPECTATEUR', 'SPECTATOR'), style: display(22, color: C.grey)),
            ),
          ),
        Positioned.fill(child: FxLayer(fx)),
        if (_drag case final d?)
          Positioned(
            left: _dragAt.dx - g.cardW * .6,
            top: _dragAt.dy - g.cardW,
            child: IgnorePointer(
              child: CardView(card: d, width: g.cardW * 1.2, attack: v.config.attackCount),
            ),
          ),
        _bannerView(g),
        if (!spect && v.mustReact && _canAct) _reaction(g, v),
        if (!spect && v.players[v.me].windowOpen)
          Positioned(
            left: 0,
            right: 0,
            top: g.table.bottom - 64,
            child: Center(
              child: Pulse(
                child: SizedBox(width: 220, child: Btn('CHAOS !', () => _do({'a': 'call'}), color: C.violet, size: 30, height: 68)),
              ),
            ),
          ),
        if (c.status == LinkStatus.reconnecting) _notice(g, tr('Reconnexion…', 'Reconnecting…')),
        if (!_running && _queue.isEmpty && v.phase == Phase.roundEnd) RoundResults(s, v),
        if (!_running && _queue.isEmpty && c.over != null) GameResults(s, v, fx, onQuit: () => unawaited(_quit())),
      ],
    );
  }

  Widget _topBar(TableGeo g, GameView v) {
    final chat = Badged(
      _unread,
      IconBtn(
        Icons.chat_bubble_rounded,
        () async {
          _unread = 0;
          await openChat(context, s);
          if (mounted) setState(() => _unread = 0);
        },
        label: tr('Discussion', 'Chat'),
        size: 42,
      ),
    );
    final menu = IconBtn(Icons.menu_rounded, () => unawaited(_menu()), label: 'Menu', size: 42);
    final sort = Positioned.fromRect(
      rect: g.sort,
      child: IconBtn(
        switch (app.settings.sort) {
          'color' => Icons.palette_rounded,
          'value' => Icons.filter_9_plus_rounded,
          _ => Icons.shuffle_rounded,
        },
        () {
          app.settings.set('sort', switch (app.settings.sort) {
            'value' => 'color',
            'color' => 'none',
            _ => 'value',
          });
          setState(() {});
        },
        label: tr('Tri', 'Sort'),
        size: 42,
      ),
    );
    final info = Text(
      v.config.survival ? '${tr('Manche', 'Round')} ${v.round}' : '${tr('Manche', 'Round')} ${v.round}/${v.config.rounds}',
      textScaler: TextScaler.noScaling,
      style: display(17, color: Colors.white.withValues(alpha: .8)),
    );
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(left: g.left + 8, top: g.top + 6, child: menu),
          Positioned(right: g.right + 8, top: g.top + 6, child: chat),
          if (v.me >= 0) sort,
          if (!g.wide)
            Positioned(
              left: g.left + 60,
              right: g.right + 110,
              top: g.top + 17,
              child: Center(child: info),
            ),
        ],
      ),
    );
  }

  Widget _deck(TableGeo g, GameView v) {
    final can = v.canDraw && _canAct;
    return Positioned.fromRect(
      rect: g.deck,
      child: GestureDetector(
        onTap: v.me < 0
            ? null
            : () {
                if (can) {
                  _do({'a': 'draw'});
                } else if (v.myTurn && v.config.drawRule != DrawRule.none) {
                  _fail(v.drew ? 'mustUseDrawn' : 'canPlay');
                }
              },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            for (var i = min(3, (v.drawCount / 12).ceil()); i >= 0; i--)
              if (v.drawCount > 0)
                Positioned(
                  top: -i * 2.5,
                  child: CardView(width: g.deck.width, back: app.profile.equipped['back']!, glow: can && i == 0 && app.settings.assist ? C.gold : null),
                ),
            if (v.drawCount == 0)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
              ),
            Positioned(
              bottom: -9,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
                child: Text('${v.drawCount}', textScaler: TextScaler.noScaling, style: display(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _pileCards(TableGeo g) {
    final h = g.pileW / kCardRatio;
    Widget at(GameCard x, int i, int n, {double dim = 0}) => Positioned(
      key: ValueKey('p${x.id}'),
      left: _pileSpot(i, n).dx - g.pileW / 2,
      top: _pileSpot(i, n).dy - h / 2,
      child: GestureDetector(
        onLongPress: () => showCard(context, x, _v!.config),
        onSecondaryTap: () => showCard(context, x, _v!.config),
        child: Transform.rotate(
          angle: _tilt(x.id),
          child: CardView(card: x, width: g.pileW, dim: dim > 0, attack: _v!.config.attackCount),
        ),
      ),
    );
    if (_top != null && _pile.isEmpty) return [at(_top!, 0, 1)];
    return [
      if (_pile.length > 1)
        for (final (i, x) in _pile[_pile.length - 2].indexed) at(x, i, _pile[_pile.length - 2].length, dim: 1),
      if (_pile.isNotEmpty)
        for (final (i, x) in _pile.last.indexed) at(x, i, _pile.last.length),
      if (_pile.isEmpty)
        Positioned.fromRect(
          rect: g.pile,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(g.pileW * .1),
              border: Border.all(color: Colors.white24, width: 2.5),
            ),
          ),
        ),
    ];
  }

  /// Type de combinaison attendu et événements en cours, sous la pile.
  Widget _status(TableGeo g, GameView v) {
    final n = _pile.isEmpty ? 0 : _pile.last.length;
    final chips = [
      if (n > 1) ([tr('PAIRE', 'PAIR'), tr('BRELAN', 'TRIPLE'), tr('CARRÉ', 'QUAD')][n - 2], C.gold),
      if (v.revolution > 0) ('${eventName(ChaosEvent.revolution)} ${v.revolution}', C.red),
      if (v.silence > 0) ('${eventName(ChaosEvent.silence)} ${v.silence}', const Color(0xFF7F90B8)),
      if (v.rush > 0) ('${eventName(ChaosEvent.rush)} ${v.rush}', const Color(0xFFFF8A1F)),
      if (v.doublePower) ('×2', const Color(0xFFFF7A2E)),
    ];
    final top = g.pile.bottom + 12;
    return Positioned(
      left: g.table.left,
      right: g.size.width - g.table.right,
      top: min(top, g.table.bottom - 20),
      child: Center(
        child: Wrap(
          spacing: 6,
          children: [
            for (final (t, k) in chips)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xCC080B14),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: k, width: 1.5),
                ),
                child: Text(
                  t,
                  textScaler: TextScaler.noScaling,
                  style: display(13, color: shade(k, .3)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _meBox(TableGeo g, GameView v) {
    final p = v.players[v.me], m = c.member(p.id), active = v.myTurn || v.mustReact || v.mustExchange;
    final sz = g.meBox.width;
    return Positioned.fromRect(
      rect: g.meBox,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          if (active)
            Positioned(
              top: -5,
              child: TimerRing(s, size: sz, total: 1000 * (v.mustReact ? v.config.reactionSeconds : v.config.turnSeconds)),
            ),
          GestureDetector(
            onTap: () => openChat(context, s),
            child: AvatarView(m?.avatar ?? app.profile.equipped['avatar']!, frame: m?.frame ?? 'plain', size: sz - 10, grey: !p.active),
          ),
          if (p.rank > 0 || p.lastRank > 0 && v.config.hierarchy)
            Positioned(top: -14, left: -2, child: PaintBox(26, (c, r) => paintTitle(c, r, titleIndex(p.rank > 0 ? p.rank : p.lastRank, v.players.length)), id: 'me${p.rank}${p.lastRank}')),
          Positioned(
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: C.bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: v.config.teams ? [C.blue, C.red, C.green, C.gold][p.team % 4] : Colors.white24),
              ),
              child: Text(
                '${p.count}',
                textScaler: TextScaler.noScaling,
                style: display(15, color: p.count <= 2 ? C.gold : C.white),
              ),
            ),
          ),
          if (_tags[v.me] case final t?)
            Positioned(
              top: 10,
              child: Pop(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: t.$2, borderRadius: BorderRadius.circular(6)),
                  child: Text(t.$1, textScaler: TextScaler.noScaling, style: display(14)),
                ),
              ),
            ),
          if (_emotes[v.me] case final e?) Positioned(top: -44, child: PaintBox(62, (c, r) => paintEmote(c, r, e), id: e)),
          if (_bubbles[v.me] case final b?) Positioned(bottom: sz + 8, left: 0, child: Bubble(b)),
        ],
      ),
    );
  }

  Widget _handView(TableGeo g, GameView v) {
    final hand = [
      for (final x in _hand)
        if (!_gone.contains(x.id)) x,
    ];
    final n = hand.length, step = handStep(g.hand.width, g.cardW, n), h = g.cardW / kCardRatio;
    final total = n == 0 ? 0.0 : step * (n - 1) + g.cardW, wide = max(g.hand.width, total + 20), x0 = total > g.hand.width - 18 ? 10.0 : (g.hand.width - total) / 2;
    final playable = {for (final p in v.plays) ...p.map((x) => x.id)};
    final assist = app.settings.assist;
    return Positioned.fromRect(
      rect: g.hand,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_shake),
        tween: Tween(begin: _shake == 0 ? 0 : 1, end: 0),
        duration: const Duration(milliseconds: 320),
        builder: (_, t, w) => Transform.translate(offset: Offset(sin(t * 22) * 8 * t, 0), child: w),
        child: SingleChildScrollView(
          controller: _scroll,
          clipBehavior: Clip.none,
          scrollDirection: Axis.horizontal,
          physics: total > g.hand.width - 18 ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
          child: SizedBox(
            width: wide,
            height: g.hand.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < n; i++)
                  AnimatedPositioned(
                    key: ValueKey(hand[i].id),
                    duration: Duration(milliseconds: app.settings.reduceMotion ? 0 : 170),
                    curve: Curves.easeOut,
                    left: x0 + i * step,
                    top:
                        g.hand.height -
                        h -
                        2 -
                        (_sel.contains(hand[i].id)
                            ? 20
                            : _hover == hand[i].id
                            ? 9
                            : 0),
                    child: Opacity(
                      opacity: _incoming.contains(hand[i].id) || _drag == hand[i]
                          ? 0
                          : (_sent?.contains(hand[i]) ?? false)
                          ? .6
                          : 1,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hover = hand[i].id),
                        onExit: (_) => _hover == hand[i].id ? setState(() => _hover = null) : null,
                        child: GestureDetector(
                          onTap: () => _tapCard(hand[i]),
                          onLongPress: () => showCard(context, hand[i], v.config),
                          onSecondaryTap: () => showCard(context, hand[i], v.config),
                          onVerticalDragStart: (d) => setState(() {
                            _drag = hand[i];
                            _dragAt = d.globalPosition;
                          }),
                          onVerticalDragUpdate: (d) => setState(() => _dragAt = d.globalPosition),
                          onVerticalDragCancel: () => setState(() => _drag = null),
                          onVerticalDragEnd: (_) => _drop(g, hand[i]),
                          child: CardView(
                            card: hand[i],
                            width: g.cardW,
                            attack: v.config.attackCount,
                            dim: assist && v.myTurn && !playable.contains(hand[i].id),
                            glow: _sel.contains(hand[i].id)
                                ? C.white
                                : assist && v.myTurn && playable.contains(hand[i].id)
                                ? const Color(0xFF6FE0FF)
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _drop(TableGeo g, GameCard x) {
    final up = _dragAt.dy < g.hand.top - 8;
    setState(() => _drag = null);
    if (!up) return;
    if (_v!.mustExchange) {
      _do({'a': 'give', 'c': x.code});
      return;
    }
    final group = _sel.contains(x.id)
        ? _selected
        : [
            for (final y in _v!.hand)
              if (nextSelection(_v!, const {}, x).contains(y.id)) y,
          ];
    setState(() => _sel = group.map((y) => y.id).toSet());
    _play(group);
  }

  Widget _actions(TableGeo g, GameView v) {
    final ok = _canAct;
    final List<Widget> l;
    if ((s.client.member(s.client.myId)?.auto ?? false) && s.client.over == null) {
      // Un bot tient la place : un seul bouton, pour reprendre la main.
      l = [Btn(tr('REPRENDRE LA MAIN', 'TAKE OVER'), s.client.hello, color: C.gold, size: 17, icon: Icons.smart_toy_rounded)];
    } else if (_targeting != null) {
      l = [Btn(tr('Annuler', 'Cancel'), () => setState(() => _targeting = null), color: C.panel2)];
    } else if (v.mustExchange) {
      l = [Btn(tr('DONNER', 'GIVE'), _sel.length == 1 ? _give : null, color: C.gold)];
    } else {
      final call = v.config.lastCardRule && v.myTurn && !v.preCalled && v.hand.length >= 2 && v.hand.length <= 3;
      final pass = v.canPass && !(v.canDraw && !v.drew && !v.config.drawAnytime && v.plays.isEmpty);
      l = [
        if (v.canDraw) Btn(tr('PIOCHER', 'DRAW'), ok ? () => _do({'a': 'draw'}) : null, color: C.panel2),
        if (pass || !v.canDraw) Btn(tr('PASSER', 'PASS'), ok && v.canPass ? () => _do({'a': 'pass'}) : null, color: C.panel2),
        if (call) Btn('CHAOS !', ok ? () => _do({'a': 'call'}) : null, color: C.violet),
        Btn(tr('JOUER', 'PLAY'), ok && v.myTurn && _sel.isNotEmpty ? _play : null, color: C.blue),
      ];
    }
    final gap = g.wide ? 7.0 : 8.0;
    if (g.wide) {
      final h = min(g.size.height > 640 ? 62.0 : 52.0, (g.actions.height - gap * (l.length - 1)) / l.length);
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (final (i, b) in l.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child: SizedBox(
                height: h,
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox(width: g.actions.width * 54 / h, child: b),
                ),
              ),
            ),
        ],
      );
    }
    return Row(
      children: [
        for (final (i, b) in l.indexed)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : gap),
              child: b,
            ),
          ),
      ],
    );
  }

  Widget _reaction(TableGeo g, GameView v) {
    final x = v.pending!, attack = x.power == Power.attack;
    final shield = v.hand.any((c) => c.power == Power.shield);
    final stack = attack && v.config.stackAttacks && v.silence == 0 && v.hand.any((c) => c.power == Power.attack);
    return Positioned.fromRect(
      rect: g.table,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Pop(
            child: SizedBox(
              width: 310,
              child: Panel(
                border: C.red,
                color: const Color(0xFF2A1026),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            TimerRing(s, size: 66, total: v.config.reactionSeconds * 1000),
                            PaintBox(38, (c, r) => paintPower(c, r, x.power), id: 'react${x.power.name}'),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(attack ? '+${x.amount}' : tr('BLOCAGE', 'BLOCK'), style: display(32, color: C.red)),
                              Text(_name(x.from), style: body(14, color: C.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (shield)
                      Btn(
                        tr('BOUCLIER', 'SHIELD'),
                        () => _do({'a': 'react', 'k': 'shield'}),
                        color: powerColor(Power.shield),
                        paint: (c, r) => paintPower(c, r, Power.shield, color: Colors.white),
                      ),
                    if (stack)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Btn(tr('RENCHÉRIR', 'STACK'), () => _do({'a': 'react', 'k': 'stack'}), color: C.red),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Btn(tr('SUBIR', 'TAKE IT'), () => _do({'a': 'react', 'k': 'accept'}), color: C.panel2, height: 46),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bannerView(TableGeo g) {
    final v = _v!;
    final b =
        _banner ??
        (_targeting != null
            ? _Banner(tr('Choisis un adversaire', 'Choose an opponent'), C.gold)
            : v.mustExchange
            ? _Banner(tr('Choisis une carte à donner', 'Choose a card to give'), C.gold)
            : null);
    return Positioned(
      left: 12,
      right: 12,
      top: g.pile.top - (b?.big ?? false ? 8 : -g.pile.height * .22),
      child: IgnorePointer(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (w, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: .6, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
              child: w,
            ),
          ),
          child: b == null
              ? const SizedBox()
              : Center(
                  key: ValueKey('${b.text}${b.sub}'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [shade(b.color, -.55).withValues(alpha: .96), const Color(0xF2080B14)]),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: b.color, width: 2),
                      boxShadow: [BoxShadow(color: b.color.withValues(alpha: .45), blurRadius: 24)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (b.paint != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: PaintBox(46, b.paint!, id: b.text),
                          ),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(b.text, textAlign: TextAlign.center, style: display(b.big ? 30 : 18)),
                              if (b.sub != null)
                                Text(
                                  b.sub!,
                                  textAlign: TextAlign.center,
                                  style: body(14.5, color: const Color(0xFFDDE4F8)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _notice(TableGeo g, String t) => Positioned(
    left: 16,
    right: 16,
    top: g.table.top + g.seatSize.height + 4,
    child: Center(
      child: Panel(
        cut: 10,
        pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Text(t, style: body(14.5)),
      ),
    ),
  );
}

/// Flèches qui tournent autour de la pile dans le sens du jeu.
class _Direction extends CustomPainter {
  _Direction(this.t, this.o, this.r, this.dir, this.color) : super(repaint: t);
  final Animation<double> t;
  final Offset o;
  final double r;
  final int dir;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final k = color.withValues(alpha: .34), turn = t.value * 2 * pi * dir;
    for (var i = 0; i < 4; i++) {
      final a = turn + i * pi / 2;
      c.drawArc(Rect.fromCircle(center: o, radius: r), a, 1.1, false, line(k, 4));
      final tip = dir > 0 ? a + 1.16 : a - .06, q = o + Offset(cos(tip), sin(tip)) * r, d = tip + dir * pi / 2;
      c.drawPath(
        Path()..addPolygon([
          for (final (l, b) in const [(11.0, 0.0), (9.0, 2.3), (9.0, -2.3)]) q + Offset(cos(d + b), sin(d + b)) * l,
        ], true),
        fill(k),
      );
    }
  }

  @override
  bool shouldRepaint(_Direction o) => o.dir != dir || o.o != this.o || o.r != r;
}
