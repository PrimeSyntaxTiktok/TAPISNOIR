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
import '../ui/deck.dart';
import '../ui/fx.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'board.dart';
import 'geo.dart';
import 'parts.dart';
import 'results.dart';

part 'boards.dart';
part 'tables.dart';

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

  // Vrais jeux : choix demandé avant de poser, tas du Menteur, cartes de la Bataille, chevaux et dé.
  List<GameCard>? _asking;
  List<GameCard>? _shown;
  bool _lie = false;
  int _heap = 0, _rolls = 0, _face = 0;
  List<List<GameCard?>> _fronts = [];
  List<List<int>> _horses = [];
  List<List<GameCard>> _staged = [];
  int? _col, _from;
  int _held = 0;
  (int, int, int)? _slide;
  bool _tumble = false;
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
    quinzeFaces = c.config.game != Game.chaos;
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
    quinzeFaces = true;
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

  void _set(VoidCallback f) => setState(f);

  void _onEvents(List<GameEvent> e, GameView v) {
    if (c.isHost && session?.kind == SessionKind.online) {
      for (final t in e) {
        if (t.type == 'turn') app.cloud.push.turn(c, v, t.player);
      }
    }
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
    _heap = v.sizes.fold(0, (a, b) => a + b);
    _fronts = [for (final f in v.fronts) List.of(f)];
    _horses = [for (final h in v.horses) List.of(h)];
    if (v.die > 0) _face = v.die;
    _shown = null;
  }

  void _commit(GameView v) {
    if (!mounted) return;
    setState(() {
      _v = v;
      _sent = null;
      _gone = {};
      final ids = v.hand.map((c) => c.id).toSet();
      _sel = v.myTurn || v.mustExchange || _sel.length == 1 || v.game == Game.menteur ? _sel.intersection(ids) : {};
      if (!v.myTurn) _targeting = _asking = null;
      _staged = v.myTurn && v.drew
          ? [
              for (final m in _staged)
                if (m.every((x) => ids.contains(x.id))) m,
            ]
          : [];
    });
  }

  String _back(int seat) => c.member(_v!.players[seat].id)?.back ?? 'classic';
  String _name(int seat) => seat == _v?.me ? tr('Toi', 'You') : c.member(_v!.players[seat].id)?.name ?? '?';
  Offset _at(int seat) => _geo!.seatCenter(seat);
  double _wAt(int seat) => seat == _v?.me ? _geo!.cardW : 34 * _geo!.scale;

  List<GameCard> get _hand => sortHand(_v!.hand, app.settings.sort, _v!.game);
  Offset _cardAt(int id) {
    final g = _geo!, h = _hand, i = h.indexWhere((c) => c.id == id), n = h.length;
    if (i < 0) return g.hand.center;
    final step = handStep(g.hand.width, g.cardW, n, tight: _tight), total = step * (n - 1) + g.cardW;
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
      if (_boardGames.contains(next.game) && await _boardEvent(e, next, commit)) continue;
      if (_newGames.contains(next.game) && await _newEvent(e, next, commit)) continue;
      switch (e.type) {
        case 'deal':
          _pile = [];
          _top = null;
          _incoming = next.hand.map((c) => c.id).toSet();
          committed = true;
          _commit(next);
          if (next.config.rounds > 1 || next.game == Game.chaos) {
            _say(_Banner('${tr('MANCHE', 'ROUND')} ${next.round}', C.gold, big: true, sub: next.config.rounds > 1 && !next.config.survival ? '${next.round} / ${next.config.rounds}' : null), 1300);
          }
          await _deal(next);
          _incoming = {};
        case 'turn':
          commit();
          if (p == next.me && next.myTurn) {
            audio
              ..play('turn')
              ..buzz(1);
          }
        case 'flipFirst':
          audio.play('flip');
          await fx.fly(g.deck.center, pile, card: e.cards.first, w0: g.deck.width, w1: g.pileW, dur: .4 * _pace, turn: pi);
          commit();
          _pileUp(e);
        case 'play':
          await _playCards(e, next);
          commit();
          _pileUp(e);
          final x = e.cards.first;
          if (e.key != null) {
            // Couleur annoncée avec une carte noire ou un 8.
            final i = int.parse(e.key!), k = _askedColor(next.game, i);
            fx
              ..ring(pile, k, g.pileW * 1.6, width: 22)
              ..burst(pile, k, n: 30);
            _say(_Banner(next.game == Game.huit ? pipName(Pip.values[i]).toUpperCase() : suitName(Suit.values[i]).toUpperCase(), k, paint: (c, r) => _paintAsked(c, r, next.game, i)), 1100);
            audio.play(x.black ? 'domination' : 'chaos');
            await _wait(380);
          } else if (x.special != null || (next.game == Game.huit && effectOf(x).draw + (effectOf(x).skip ? 1 : 0) + (effectOf(x).again ? 1 : 0) > 0)) {
            fx
              ..ring(pile, _tint(x), g.pileW * 1.4)
              ..burst(pile, _tint(x), n: 18);
          }
          if (e.cards.length > 1) {
            final n = e.cards.length;
            audio.play('combo');
            fx.combo(pile, n, _tint(e.cards.last));
            if (n > 2) _say(_Banner(_comboName(n), C.gold, big: n > 2), 800);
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
          if (next.game != Game.chaos && e.n >= 8) fx.jolt(min(1, e.n / 16));
          await _wait(520);
        case 'attackHit':
          commit();
          if (t == next.me) audio.buzz(2);
          _tag(t, '+${e.n}', C.red);
          await _wait(200);
        case 'fall':
          commit();
          audio
            ..play('defeat', volume: .6)
            ..buzz(2);
          fx
            ..flash(size, C.red, dur: .6, alpha: .3)
            ..jolt(.5);
          _say(
            _Banner(
              tr('PERDU D’OFFICE', 'AUTOMATIC LOSS'),
              C.red,
              big: true,
              sub:
                  '${_name(p)} · ${switch (e.key) {
                    'black' => tr('Fini sur une carte noire', 'Ended on a black card'),
                    'two' => tr('Fini sur un 2', 'Ended on a 2'),
                    _ => tr('Plus de cartes', 'Out of cards'),
                  }}',
            ),
            1900,
          );
          await _wait(1200);
        case 'lay':
          await _lay(e, next);
          commit();
          _tag(p, '${e.n} × ${rankName(int.parse(e.key!), many: e.n > 1).toUpperCase()}', const Color(0xFF6A3FB5));
          await _wait(120);
        case 'doubt':
          commit();
          audio
            ..play('call')
            ..buzz(1);
          _tag(p, tr('MENTEUR !', 'LIAR!'), C.red);
          await _wait(450);
          audio.play('flip');
          setState(() {
            _shown = e.cards;
            _lie = e.n == 1;
          });
          await _wait(700);
          audio.play(e.n == 1 ? 'attack' : 'block');
          _say(_Banner(e.n == 1 ? tr('MENSONGE !', 'A LIE!') : tr('C’ÉTAIT VRAI', 'IT WAS TRUE'), e.n == 1 ? C.red : C.green, sub: _name(e.n == 1 ? t : p), big: true), 1500);
          await _wait(1300);
        case 'pickup':
          audio.play('steal');
          setState(() {
            _heap = 0;
            _shown = null;
          });
          await Future.wait([
            for (var i = 0; i < min(e.n, 8); i++)
              fx.fly(
                pile,
                p == next.me && i < e.private.length ? _cardAt(e.private[i].id) : _at(p),
                back: 'classic',
                w0: g.pileW * .8,
                w1: _wAt(p),
                dur: .42 * _pace,
                delay: i * .05 * _pace,
                turn: pi,
                arc: 50,
              ),
          ]);
          commit();
        case 'quads':
          audio.play('combo');
          if (p == next.me) _gone = {..._gone, ...e.cards.map((c) => c.id)};
          await Future.wait([
            for (final (i, x) in e.cards.indexed)
              fx.fly(p == next.me ? _cardAt(x.id) : _at(p), pile + Offset((i - 1.5) * g.pileW * .3, 0), card: x, w0: _wAt(p), w1: g.pileW * .8, dur: .4 * _pace, delay: i * .06),
          ]);
          commit();
          _say(_Banner('${tr('CARRÉ', 'FOUR')} ${rankName(e.n, many: true).toUpperCase()}', C.gold, sub: _name(p)), 1200);
          await _wait(700);
        case 'flip':
          audio.play('flip');
          final at = _frontAt(p, e.n - 1, next);
          if (p == next.me) _gone = {};
          await fx.fly(p == next.me ? _geo!.hand.center : _at(p), at, card: e.cards.first, back: _back(p), w0: _wAt(p), w1: _frontW, dur: .32 * _pace, turn: pi);
          setState(() {
            while (_fronts.length < next.players.length) {
              _fronts.add([]);
            }
            final f = _fronts[p];
            while (f.length < e.n - 1) {
              f.add(null);
            }
            f.add(e.cards.first);
          });
          commit();
        case 'war':
          audio
            ..play('attack')
            ..buzz(2);
          fx
            ..jolt(.8)
            ..flash(size, C.red, dur: .5, alpha: .25);
          _say(_Banner(tr('BATAILLE !', 'WAR!'), C.red, big: true, sub: rankName(e.n, many: true).toUpperCase()), 1500);
          await _wait(1100);
        case 'take':
          await _wait(500);
          audio.play('steal');
          final cards = [
            for (final (s, f) in _fronts.indexed)
              for (final (i, x) in f.indexed) (s, i, x),
          ];
          setState(() => _fronts = []);
          await Future.wait([
            for (final (k, (s, i, x)) in cards.indexed) fx.fly(_frontAt(s, i, next), _at(p), card: x, back: _back(s), w0: _frontW, w1: _wAt(p) * .7, dur: .36 * _pace, delay: k * .03 * _pace),
          ]);
          commit();
          _tag(p, '+${e.n}', C.green);
        case 'roll':
          commit();
          audio.play('dice');
          setState(() {
            _rolls++;
            _face = e.n;
          });
          await _wait(700);
          if (e.n == 6) _tag(p, '6 !', C.gold);
        case 'move':
          final h = e.target, from = int.parse(e.key!), to = e.n;
          final steps = from == 0 ? [to] : [for (var s = from + 1; s <= to; s++) s];
          for (final s in steps) {
            if (!mounted || _horses.length <= p) break;
            audio.play('hoof', volume: .8);
            setState(() => _horses[p][h] = s);
            await _wait(steps.length > 8 ? 90 : 140);
          }
          commit();
        case 'capture':
          final o = horseAt(g, t, e.n, int.parse(e.key!));
          audio
            ..play('attack')
            ..buzz(t == next.me ? 2 : 1);
          fx
            ..burst(o, horseColor(t, next.players.length), n: 30)
            ..ring(o, C.red, g.board.width * .08);
          if (_horses.length > t) setState(() => _horses[t][e.n] = 0);
          _tag(t, tr('MANGÉ', 'CAPTURED'), C.red);
          await _wait(500);
          commit();
        case 'home':
          final o = horseAt(g, p, e.n, horseHome);
          audio.play('reward', volume: .7);
          fx.burst(o, C.gold, n: 34, kind: Bit.star, size: 5);
          await _wait(300);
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
          _tag(p, e.key == 'stuck' ? tr('BLOQUÉ', 'STUCK') : tr('PASSE', 'PASS'), const Color(0xFF56617E));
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
          _tag(p, callWord(next.config), C.violet);
          fx
            ..ring(_at(p), C.violet, 110)
            ..burst(_at(p), C.violet, n: 24);
          await _wait(240);
        case 'reported':
          commit();
          audio.play('error');
          _say(_Banner(tr('${_name(t)} a oublié ${callWord(next.config)}', '${_name(t)} forgot ${callWord(next.config)}'), C.red, sub: '+${e.n}'), 1400);
          await _wait(400);
        case 'event' when next.game != Game.chaos:
          audio
            ..play('event')
            ..buzz(2);
          fx
            ..flash(size, C.red, dur: .8)
            ..jolt(.6);
          _say(
            _Banner(
              tr('RÉVOLUTION', 'REVOLUTION'),
              C.red,
              sub: next.revolution > 0 ? tr('Le 3 devient la plus forte', 'The 3 is now the highest') : tr('Retour à l’ordre', 'Back to normal'),
              big: true,
            ),
            2000,
          );
          await _wait(1100);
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
          final i = titleOf(next.config, e.n, next.players.length);
          audio.play(e.n == 1 ? 'reward' : 'notify');
          fx.burst(_at(p), titleColors[i], n: 40, kind: Bit.star, size: 6, life: 1.1);
          _say(_Banner(placeName(next.config, e.n, next.players.length).toUpperCase(), titleColors[i], sub: _name(p), big: e.n == 1, paint: (c, r) => paintTitle(c, r, i)), 1300);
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

  /// Couleur d'une carte, pour les effets.
  Color _tint(GameCard x) => x.pip != null
      ? (x.pip!.red ? const Color(0xFFE5304E) : const Color(0xFFB9C3DA))
      : x.black
      ? C.gold
      : x.suit != null
      ? suitColor(x.suit!)
      : powerColor(x.power!);

  Color _askedColor(Game g, int i) => g == Game.huit ? (Pip.values[i].red ? const Color(0xFFE5304E) : const Color(0xFFDDE4F8)) : quinzeColors[i];

  void _paintAsked(Canvas c, Rect r, Game g, int i) {
    if (g == Game.huit) {
      c.drawCircle(r.center, r.width / 2, fill(const Color(0xFFFFFBF1)));
      paintPip(c, r.deflate(r.width * .22), Pip.values[i]);
    } else {
      c.drawCircle(r.center, r.width / 2, fill(quinzeColors[i]));
      paintSuit(c, r.deflate(r.width * .2), Suit.values[i], detail: false);
    }
  }

  /// Menteur : les cartes partent face cachée sur le tas.
  Future<void> _lay(GameEvent e, GameView next) async {
    final g = _geo!, me = e.player == next.me, l = me && e.private.isNotEmpty ? e.private : null;
    if (l != null) setState(() => _gone = {..._gone, ...l.map((c) => c.id)});
    audio.play('play');
    await Future.wait([
      for (var i = 0; i < e.n; i++)
        fx.fly(
          l != null ? _cardAt(l[i].id) : _at(e.player),
          _heapAt(_heap + i),
          back: _back(e.player),
          w0: _wAt(e.player),
          w1: g.pileW * .8,
          dur: .3 * _pace,
          delay: i * .06 * _pace,
          turn: _tilt(_heap + i) * 3,
        ),
    ]);
    setState(() => _heap += e.n);
  }

  Offset _heapAt(int i) => _geo!.pile.center + Offset(((i * 37) % 11 - 5) * _geo!.pileW * .025, ((i * 53) % 9 - 4) * _geo!.pileW * .02 - min(i, 40) * .6);

  double get _frontW => _geo!.pileW * (_geo!.wide ? .78 : .7);

  /// Bataille : cartes sorties par un joueur, entre la pile et sa place.
  Offset _frontAt(int seat, int i, GameView v) {
    final g = _geo!, me = seat == v.me, n = v.players.length;
    final base = Offset.lerp(g.pile.center, me ? Offset(g.pile.center.dx, g.hand.top) : g.seatCenter(seat), me ? .5 : (n == 2 ? .56 : .5))!;
    return base + Offset(i * _frontW * .2 - (me ? 0 : _frontW * .1), 0);
  }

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
    final g = _geo!, seats = v.activeSeats.toList(), n = v.config.dealsHand ? min(7, v.config.handSize) : 6, hand = _hand;
    audio.play('deal');
    await Future.wait([
      for (var k = 0; k < n; k++)
        for (var i = 0; i < seats.length; i++)
          fx
              .fly(
                g.hasDeck ? g.deck.center : g.pile.center,
                seats[i] == v.me && k < hand.length ? _cardAt(hand[k].id) : _at(seats[i]),
                card: seats[i] == v.me && k < hand.length ? hand[k] : null,
                w0: g.hasDeck ? g.deck.width : g.pileW * .8,
                w1: _wAt(seats[i]),
                dur: .3 * _pace,
                delay: (k * .09 + i * .02) * _pace,
              )
              .then((_) {
                if (!mounted || seats[i] != v.me || hand.isEmpty) return;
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

  List<GameCard> get _selected => [for (final id in _sel) ?_v!.hand.where((x) => x.id == id).firstOrNull];

  void _tapCard(GameCard x) {
    final v = _v!;
    audio
      ..play('select')
      ..buzz(0);
    if (v.game == Game.rami && _unstage(x)) return;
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
    if (v.game == Game.menteur) {
      if (l.isEmpty) return;
      if (v.claim > 0) return _emitPlay(l, null);
      setState(() => _asking = l);
      return;
    }
    if (_newGames.contains(v.game)) {
      if (l.length != 1) return;
      if (!v.plays.any((m) => m.any((x) => x.id == l.first.id))) return _fail(v.game == Game.rami ? 'mustDraw' : 'notPlayable');
      return _emitPlay(l, null);
    }
    final e = checkPlay(v.table, l);
    if (e != null) return _fail(e);
    if ((v.game == Game.quinze || v.game == Game.huit) && effectOf(l.first).wild && v.hand.length > 1) {
      setState(() => _asking = l);
      return;
    }
    if (v.game == Game.quinze && v.hand.length == 1 && l.first.black && v.config.house.contains(HouseRule.blackLoses)) {
      unawaited(_lastBlack(l));
      return;
    }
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

  Future<void> _lastBlack(List<GameCard> l) async {
    final ok = await confirm(context, tr('Finir sur une carte noire ?', 'End on a black card?'), tr('Poser', 'Play'), text: tr('Tu perds d’office.', 'You lose automatically.'));
    if (ok && mounted && c.view != null && c.view!.myTurn) _emitPlay(l, null);
  }

  /// Couleur choisie (carte noire, 8) ou valeur annoncée (Menteur).
  void _answer(int k) {
    final l = _asking, v = c.view;
    if (l == null || v == null || !v.myTurn || !_canAct) return;
    setState(() => _asking = null);
    audio.tap();
    if (v.game == Game.menteur) return _emitPlay(l, null, rank: k);
    _emitPlay(l, null, suit: k);
  }

  void _emitPlay(List<GameCard> l, int? target, {int? suit, int? rank}) {
    setState(() => _sent = l);
    c.act({'a': 'play', 'c': GameCard.codes(l), 'g': ?target, 's': ?suit, 'r': ?rank, 'tn': c.view!.turnNo});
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
    if (_boardGames.contains(v.game)) return _boardKey(v, n, space || enter);
    if (v.game == Game.puissance4) {
      if (!_canAct || !v.myTurn || n < 0 || n >= p4Cols) return false;
      _do({'a': 'drop', 'k': n, 'tn': v.turnNo});
      return true;
    }
    if (v.game == Game.chevaux || v.game == Game.bataille) {
      if (!_canAct || !v.myTurn) return false;
      if (n >= 0 && n < 4 && v.die > 0) {
        _do({'a': 'move', 'h': n});
      } else if (space || enter) {
        if (v.game == Game.bataille) _do({'a': 'flip'});
        if (v.game == Game.chevaux && v.die == 0) _do({'a': 'roll'});
      } else {
        return false;
      }
      return true;
    }
    if (n >= 0) {
      if (n < hand.length) _tapCard(hand[n]);
    } else if (k == LogicalKeyboardKey.keyM && v.canDoubt && _canAct) {
      _doubt();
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
      if (v.players[v.me].windowOpen || _canCall(v)) _do({'a': 'call'});
    } else {
      return false;
    }
    return true;
  }

  bool get _tight => const {Game.president, Game.huit, Game.menteur}.contains(_v?.game);

  int get _giveCount => _v!.exchanges.where((e) => e[0] == _v!.me && e.length > 2).firstOrNull?[2] ?? 1;

  void _give() {
    final l = _selected;
    if (l.length == _giveCount) _do({'a': 'give', 'c': GameCard.codes(l)});
  }

  void _doubt() => _do({'a': 'doubt', 'v': _v!.sizes.length});

  bool _canCall(GameView v) =>
      v.config.lastCardRule &&
      v.myTurn &&
      !v.preCalled &&
      (v.game == Game.chaos
          ? v.hand.length >= 2 && v.hand.length <= 3
          : (v.game == Game.huit && v.hand.length == 2 || v.game == Game.quinze && (v.hand.length == 2 || _sel.length > 1 && v.hand.length - _sel.length == 1)));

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
                  final g = _geo = TableGeo(box.biggest, seats: v.players.length, me: v.me, top: pad.top, bottom: max(6, pad.bottom), left: pad.left, right: pad.right, game: v.game);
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
        if (g.hasDeck && v.game != Game.rami)
          Positioned.fromRect(
            rect: g.table,
            child: CustomPaint(painter: _Direction(_spin, g.pile.center - g.table.topLeft - Offset(g.pileW * .57, 0), g.pileW * 1.42, v.direction, _flow(v))),
          ),
        if (v.game == Game.chevaux) ..._board(g, v),
        if (v.game == Game.puissance4) ..._p4Board(g, v),
        if (_boardGames.contains(v.game)) ..._boardTable(g, v),
        _topBar(g, v),
        if (g.hasDeck) _deck(g, v),
        ...switch (v.game) {
          Game.menteur => _heapCards(g, v),
          Game.bataille || Game.belote || Game.dame => [if (v.game == Game.belote) ..._pileCards(g), ..._frontCards(g, v)],
          Game.rami => _ramiTable(g, v),
          Game.chevaux || Game.puissance4 || Game.dames || Game.reversi || Game.morpion || Game.navale || Game.yams => const <Widget>[],
          _ => _pileCards(g),
        },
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
          switch (v.game) {
            Game.bataille => _myDeck(g, v),
            Game.chevaux => _dieBox(g, v),
            Game.puissance4 || Game.dames || Game.reversi || Game.morpion || Game.navale || Game.yams => const SizedBox(),
            _ => _handView(g, v),
          },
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
        if (!spect && _asking != null) _chooser(g, v),
        if (!spect && v.players[v.me].windowOpen)
          Positioned(
            left: 0,
            right: 0,
            top: g.table.bottom - 64,
            child: Center(
              child: Pulse(
                child: SizedBox(width: 220, child: Btn(callWord(v.config), () => _do({'a': 'call'}), color: C.violet, size: 30, height: 68)),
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
      v.config.rounds == 1 && !v.config.survival
          ? modeName(v.config.mode)
          : v.config.survival
          ? '${tr('Manche', 'Round')} ${v.round}'
          : '${tr('Manche', 'Round')} ${v.round}/${v.config.rounds}',
      textScaler: TextScaler.noScaling,
      style: display(17, color: Colors.white.withValues(alpha: .8)),
    );
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(left: g.left + 8, top: g.top + 6, child: menu),
          Positioned(right: g.right + 8, top: g.top + 6, child: chat),
          if (v.me >= 0 && v.config.dealsHand || v.game == Game.president || v.game == Game.menteur) sort,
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
                  _fail(v.game != Game.chaos ? 'alreadyDrew' : (v.drew ? 'mustUseDrawn' : 'canPlay'));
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
    if (_v!.game == Game.quinze || _v!.game == Game.huit) {
      // Cartes jetées les unes sur les autres, chacune de travers.
      final l = [for (final x in _pile) ...x];
      return [
        for (final (i, x) in l.indexed.skip(max(0, l.length - 5)))
          Positioned(
            key: ValueKey('p${x.id}'),
            left: g.pile.left + ((x.id * 29) % 9 - 4) * g.pileW * .025 * (i == l.length - 1 ? .3 : 1),
            top: g.pile.top + ((x.id * 41) % 7 - 3) * g.pileW * .025 * (i == l.length - 1 ? .3 : 1),
            child: GestureDetector(
              onLongPress: () => showCard(context, x, _v!.config),
              onSecondaryTap: () => showCard(context, x, _v!.config),
              child: Transform.rotate(
                angle: ((x.id * 47) % 17 - 8) * .03,
                child: CardView(card: x, width: g.pileW),
              ),
            ),
          ),
        if (l.isEmpty) Positioned.fromRect(rect: g.pile, child: const SizedBox()),
      ];
    }
    return [
      if (_pile.length > 1)
        for (final (i, x) in _pile[_pile.length - 2].indexed) at(x, i, _pile[_pile.length - 2].length, dim: 1),
      if (_pile.isNotEmpty)
        for (final (i, x) in _pile.last.indexed) at(x, i, _pile.last.length),
      if (_pile.isEmpty && _v!.game != Game.belote)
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
    final real = v.game != Game.chaos;
    final chips = [
      if (n > 1 && v.game != Game.menteur && !_newGames.contains(v.game)) (_comboName(n), C.gold),
      if (v.debt > 0) ('+${v.debt}', C.red),
      if (v.asked >= 0) (v.game == Game.huit ? pipName(Pip.values[v.asked]).toUpperCase() : suitName(Suit.values[v.asked]).toUpperCase(), _askedColor(v.game, v.asked)),
      if (v.game == Game.menteur && v.claim > 0) (rankName(v.claim, many: true).toUpperCase(), const Color(0xFFB98CFF)),
      if (v.game == Game.menteur)
        for (final d in v.dead) (rankIndex(d), const Color(0xFF56617E)),
      if (real && v.revolution > 0) (tr('RÉVOLUTION', 'REVOLUTION'), C.red),
      if (!real && v.revolution > 0) ('${eventName(ChaosEvent.revolution)} ${v.revolution}', C.red),
      if (v.silence > 0) ('${eventName(ChaosEvent.silence)} ${v.silence}', const Color(0xFF7F90B8)),
      if (v.rush > 0) ('${eventName(ChaosEvent.rush)} ${v.rush}', const Color(0xFFFF8A1F)),
      if (v.doublePower) ('×2', const Color(0xFFFF7A2E)),
      ..._newChips(v),
      ..._boardChips(v),
    ];
    final top = v.game == Game.chevaux || gridGame(v.game)
        ? g.boardBottom + 4
        : v.game == Game.rami
        ? g.melds.bottom + 4
        : _isTrick
        ? g.pile.bottom + g.pileW * .55
        : g.pile.bottom + (v.game == Game.menteur ? 22 : 12);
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
            Positioned(top: -14, left: -2, child: PaintBox(26, (c, r) => paintTitle(c, r, titleOf(v.config, p.rank > 0 ? p.rank : p.lastRank, v.players.length)), id: 'me${p.rank}${p.lastRank}')),
          if (v.game != Game.chevaux && !gridGame(v.game))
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
    final n = hand.length, step = handStep(g.hand.width, g.cardW, n, tight: _tight), h = g.cardW / kCardRatio;
    final total = n == 0 ? 0.0 : step * (n - 1) + g.cardW, wide = max(g.hand.width, total + 20), x0 = total > g.hand.width - 18 ? 10.0 : (g.hand.width - total) / 2;
    final playable = v.game == Game.menteur ? {for (final x in hand) x.id} : {for (final p in v.plays) ...p.map((x) => x.id)};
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
                            glow: _stagedIds.contains(hand[i].id)
                                ? C.gold
                                : _sel.contains(hand[i].id)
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
      if (_giveCount == 1) _do({'a': 'give', 'c': x.code});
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
      l = [Btn('${tr('DONNER', 'GIVE')} ${_sel.length}/$_giveCount', _sel.length == _giveCount ? _give : null, color: C.gold)];
    } else if (_boardActions(v) case final n?) {
      l = n;
    } else if (_newActions(g, v) case final n?) {
      l = n;
    } else if (v.game == Game.bataille) {
      l = [
        Btn(tr('RETOURNER', 'FLIP'), ok && v.myTurn ? () => _do({'a': 'flip'}) : null, color: C.blue),
      ];
    } else if (v.game == Game.chevaux) {
      l = [
        Btn(tr('LANCER', 'ROLL'), ok && v.myTurn && v.die == 0 ? () => _do({'a': 'roll'}) : null, color: C.blue),
      ];
    } else if (v.game == Game.menteur) {
      l = [Btn(tr('MENTEUR !', 'LIAR!'), ok && v.canDoubt ? _doubt : null, color: C.red), Btn(tr('POSER', 'LAY'), ok && v.myTurn && _sel.isNotEmpty ? _play : null, color: C.blue)];
    } else if (v.game == Game.quinze || v.game == Game.huit) {
      l = [
        if (v.debt > 0 && v.myTurn)
          Btn('${tr('PIOCHER', 'DRAW')} ${v.debt}', ok ? () => _do({'a': 'draw'}) : null, color: C.red)
        else if (v.myTurn && v.drew)
          Btn(tr('PASSER', 'PASS'), ok && v.canPass ? () => _do({'a': 'pass'}) : null, color: C.panel2)
        else
          Btn(tr('PIOCHER', 'DRAW'), ok && v.canDraw ? () => _do({'a': 'draw'}) : null, color: C.panel2),
        if (_canCall(v)) Btn(callWord(v.config), ok ? () => _do({'a': 'call'}) : null, color: C.violet),
        Btn(tr('JOUER', 'PLAY'), ok && v.myTurn && _sel.isNotEmpty ? _play : null, color: C.blue),
      ];
    } else {
      final call = _canCall(v);
      final pass = v.canPass && !(v.canDraw && !v.drew && !v.config.drawAnytime && v.plays.isEmpty);
      l = [
        if (v.canDraw) Btn(tr('PIOCHER', 'DRAW'), ok ? () => _do({'a': 'draw'}) : null, color: C.panel2),
        if (pass || !v.canDraw) Btn(tr('PASSER', 'PASS'), ok && v.canPass ? () => _do({'a': 'pass'}) : null, color: C.panel2),
        if (call) Btn(callWord(v.config), ok ? () => _do({'a': 'call'}) : null, color: C.violet),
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
            ? _Banner(_giveCount == 1 ? tr('Choisis une carte à donner', 'Choose a card to give') : tr('Choisis $_giveCount cartes à donner', 'Choose $_giveCount cards to give'), C.gold)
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

  /// Couleur des flèches de sens : la couleur à jouer au +15.
  Color _flow(GameView v) {
    if (v.game == Game.quinze) {
      final i = v.asked >= 0 ? v.asked : v.pile.lastOrNull?.last.suit?.index;
      if (i != null) return quinzeColors[i];
    }
    return tableAccent(app.profile.equipped['table']!);
  }

  /// Menteur : le tas face cachée, et les cartes retournées quand on doute.
  List<Widget> _heapCards(TableGeo g, GameView v) {
    final w = g.pileW * .8, back = app.profile.equipped['back']!;
    return [
      for (var i = max(0, _heap - 30); i < _heap; i++)
        Positioned(
          left: _heapAt(i).dx - w / 2,
          top: _heapAt(i).dy - w / kCardRatio / 2,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: _tilt(i) * 3,
              child: CardView(width: w, back: back),
            ),
          ),
        ),
      if (_heap == 0) Positioned.fromRect(rect: g.pile, child: const SizedBox()),
      if (_heap > 0)
        Positioned(
          left: g.pile.center.dx - 22,
          top: g.pile.bottom - 4,
          child: Container(
            width: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
            child: Text('$_heap', textScaler: TextScaler.noScaling, style: display(14)),
          ),
        ),
      if (_shown case final l?)
        for (final (i, x) in l.indexed)
          Positioned(
            left: _pileSpot(i, l.length).dx - g.pileW / 2,
            top: g.pile.top - g.pileW * .2,
            child: Pop(
              delay: i * 60,
              child: CardView(card: x, width: g.pileW, glow: x.value == v.claim || !_lie ? C.green : C.red),
            ),
          ),
    ];
  }

  /// Bataille : les cartes de chaque joueur, les cachées sous la dernière.
  List<Widget> _frontCards(TableGeo g, GameView v) {
    final w = _frontW, h = w / kCardRatio;
    return [
      for (final (s, f) in _fronts.indexed)
        for (final (i, x) in f.indexed)
          Positioned(
            key: ValueKey('f$s-$i'),
            left: _frontAt(s, i, v).dx - w / 2,
            top: _frontAt(s, i, v).dy - h / 2,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: _tilt(s * 7 + i) * 1.5,
                child: CardView(card: x, width: w, back: _back(s)),
              ),
            ),
          ),
    ];
  }

  /// Bataille : mon paquet, face cachée ; un appui retourne la carte du dessus.
  Widget _myDeck(TableGeo g, GameView v) {
    final n = v.players[v.me].count, w = g.cardW * 1.05, can = v.myTurn && _canAct;
    return Positioned.fromRect(
      rect: g.hand,
      child: Center(
        child: GestureDetector(
          onTap: can ? () => _do({'a': 'flip'}) : null,
          child: SizedBox(
            width: w + 16,
            height: w / kCardRatio + 16,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                for (var i = min(5, (n / 6).ceil()); i >= 0; i--)
                  if (n > 0)
                    Positioned(
                      top: 8 - i * 2.5,
                      child: CardView(width: w, back: app.profile.equipped['back']!, glow: can && i == 0 ? C.gold : null),
                    ),
                Positioned(
                  bottom: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                    decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
                    child: Text('$n', textScaler: TextScaler.noScaling, style: display(16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Petits chevaux : le plateau et les chevaux qui avancent case par case.
  List<Widget> _board(TableGeo g, GameView v) {
    final u = g.board.width / 15, n = v.players.length;
    final exact = v.config.house.contains(HouseRule.exactHome);
    final mine = v.me >= 0 && v.myTurn && v.die > 0 && _canAct ? horseMoves(v.horses, v.me, v.die, exact: exact).toSet() : <int>{};
    return [
      Positioned.fromRect(
        rect: g.board.inflate(u * .1).shift(Offset(0, u * .25)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(u * .6),
            boxShadow: const [BoxShadow(color: Color(0xAA000000), blurRadius: 26, spreadRadius: 2)],
          ),
        ),
      ),
      Positioned.fromRect(rect: g.board, child: BoardView(g)),
      for (final h in mine)
        if (horseTarget(v.horses, v.me, h, v.die, exact: exact) case final to when to > 0)
          Positioned(
            left: horseAt(g, v.me, h, to).dx - u * .45,
            top: horseAt(g, v.me, h, to).dy - u * .45,
            child: IgnorePointer(
              child: Pulse(
                child: Container(
                  width: u * .9,
                  height: u * .9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: horseColor(v.me, n), width: 3),
                  ),
                ),
              ),
            ),
          ),
      for (final (s, l) in _horses.indexed)
        for (final (h, step) in l.indexed)
          AnimatedPositioned(
            key: ValueKey('h$s-$h'),
            duration: Duration(milliseconds: app.settings.reduceMotion ? 0 : (step == 0 ? 420 : 130)),
            curve: Curves.easeOut,
            left: horseAt(g, s, h, step).dx - u * .55,
            top: horseAt(g, s, h, step).dy - u * .85,
            child: GestureDetector(
              onTap: s == v.me && mine.contains(h) ? () => _do({'a': 'move', 'h': h}) : null,
              child: SizedBox(
                width: u * 1.1,
                height: u * 1.1,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (s == v.me && mine.contains(h))
                      Pulse(
                        child: Container(
                          width: u,
                          height: u,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: C.gold.withValues(alpha: .9), blurRadius: u * .5)],
                          ),
                        ),
                      ),
                    PaintBox(u * 1.1, (c, r) => paintHorse(c, r, horseColor(s, n)), id: 'horse${horseCorner(s, n)}'),
                  ],
                ),
              ),
            ),
          ),
    ];
  }

  /// Petits chevaux : le dé, à lancer d'un appui.
  Widget _dieBox(TableGeo g, GameView v) {
    final can = v.myTurn && v.die == 0 && _canAct, sz = min(g.hand.height * .78, 78.0);
    return Positioned.fromRect(
      rect: g.hand,
      child: Center(
        child: DieView(face: _face, rolls: _rolls, size: sz, glow: can, onTap: can ? () => _do({'a': 'roll'}) : null),
      ),
    );
  }

  /// Choix de la couleur (carte noire, 8) ou de la valeur annoncée (Menteur).
  Widget _chooser(TableGeo g, GameView v) {
    final menteur = v.game == Game.menteur, huit = v.game == Game.huit;
    final guess = menteur && _asking!.isNotEmpty ? _asking!.first.value : -1;
    Widget tile(int k, Widget child, {Color? color, bool on = true}) => Tap(
      onTap: on ? () => _answer(k) : null,
      label: '$k',
      child: Opacity(opacity: on ? 1 : .3, child: child),
    );
    final List<Widget> items = menteur
        ? [
            for (var r = 2; r <= 14; r++)
              tile(
                r,
                Container(
                  width: 54,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF1),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: r == guess ? C.gold : const Color(0xFFCFC9BC), width: r == guess ? 3 : 1.5),
                  ),
                  child: Text(rankIndex(r), style: display(26, color: const Color(0xFF14151B))),
                ),
                on: !v.dead.contains(r),
              ),
          ]
        : [
            for (var i = 0; i < 4; i++)
              tile(
                i,
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: huit ? const Color(0xFFFFFBF1) : null,
                    gradient: huit ? null : RadialGradient(colors: [shade(quinzeColors[i], .3), quinzeColors[i], shade(quinzeColors[i], -.4)]),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: _askedColor(v.game, i).withValues(alpha: .5), blurRadius: 16)],
                  ),
                  child: PaintBox(84, (c, r) => huit ? paintPip(c, r.deflate(20), Pip.values[i]) : paintSuit(c, r.deflate(18), Suit.values[i], detail: false), id: 'ask${v.game.name}$i'),
                ),
              ),
          ];
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _asking = null),
        child: ColoredBox(
          color: const Color(0x99050810),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Pop(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: menteur ? 440 : 420),
                  child: Panel(
                    border: C.gold,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(menteur ? tr('ANNONCE', 'ANNOUNCE') : tr('COULEUR', 'COLOR'), style: display(24, color: C.gold)),
                        const SizedBox(height: 14),
                        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: items),
                      ],
                    ),
                  ),
                ),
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

/// Plusieurs cartes de même valeur posées d'un coup ; le +15 en permet plus de quatre.
String _comboName(int n) => n > 4 ? '× $n' : [tr('PAIRE', 'PAIR'), tr('BRELAN', 'TRIPLE'), tr('CARRÉ', 'QUAD')][n - 2];
