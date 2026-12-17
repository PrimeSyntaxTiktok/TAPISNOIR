/// Tutoriel jouable : quatorze gestes, vérifiés par les vraies règles.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../game/parts.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/fx.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';

enum _Do { select, play, pass, draw, shield, call, end }

class _Step {
  const _Step(this.fr, this.en, this.hand, this.act, {this.pile = const [], this.size = 0, this.power, this.then});
  final String fr, en;
  final List<GameCard> hand, pile;
  final _Do act;

  /// Nombre de cartes attendu (0 = libre) et pouvoir attendu.
  final int size;
  final Power? power;

  /// Carte reçue en piochant.
  final GameCard? then;
}

const List<_Step> _steps = [
  _Step('Touche une carte.', 'Tap a card.', [GameCard.number(0, Suit.red, 2), GameCard.number(1, Suit.blue, 5), GameCard.number(2, Suit.green, 9)], _Do.select),
  _Step(
    'Même couleur : ça passe.',
    'Same color: it fits.',
    [GameCard.number(0, Suit.red, 2), GameCard.number(1, Suit.blue, 5), GameCard.number(2, Suit.green, 4)],
    _Do.play,
    pile: [GameCard.number(9, Suit.red, 7)],
  ),
  _Step(
    'Plus haut, ça passe aussi.',
    'Higher works too.',
    [GameCard.number(1, Suit.blue, 5), GameCard.number(2, Suit.green, 9), GameCard.number(3, Suit.yellow, 3)],
    _Do.play,
    pile: [GameCard.number(9, Suit.red, 7)],
  ),
  _Step(
    'Deux valeurs identiques : une paire.',
    'Two of the same value: a pair.',
    [GameCard.number(0, Suit.red, 4), GameCard.number(1, Suit.blue, 4), GameCard.number(2, Suit.green, 9)],
    _Do.play,
    size: 2,
  ),
  _Step(
    'Un brelan bat un brelan plus faible.',
    'A triple beats a lower triple.',
    [GameCard.number(0, Suit.red, 6), GameCard.number(1, Suit.blue, 6), GameCard.number(2, Suit.green, 6), GameCard.number(3, Suit.red, 11)],
    _Do.play,
    pile: [GameCard.number(9, Suit.red, 3), GameCard.number(10, Suit.blue, 3), GameCard.number(11, Suit.green, 3)],
    size: 3,
  ),
  _Step(
    'Quatre identiques : le carré.',
    'Four of a kind: a quad.',
    [GameCard.number(0, Suit.red, 8), GameCard.number(1, Suit.blue, 8), GameCard.number(2, Suit.green, 8), GameCard.number(3, Suit.yellow, 8)],
    _Do.play,
    size: 4,
  ),
  _Step(
    'Rien contre cette paire. Passe.',
    'Nothing beats this pair. Pass.',
    [GameCard.number(0, Suit.red, 2), GameCard.number(1, Suit.blue, 5), GameCard.number(2, Suit.green, 9)],
    _Do.pass,
    pile: [GameCard.number(9, Suit.red, 12), GameCard.number(10, Suit.blue, 12)],
  ),
  _Step(
    'Rien à jouer ? Pioche, puis joue.',
    'Nothing to play? Draw, then play.',
    [GameCard.number(0, Suit.red, 2), GameCard.number(1, Suit.green, 5)],
    _Do.draw,
    pile: [GameCard.number(9, Suit.blue, 10)],
    then: GameCard.number(5, Suit.blue, 3),
  ),
  _Step(
    'Attaque : le suivant prend 3 cartes.',
    'Attack: the next player takes 3 cards.',
    [GameCard.power(0, Power.attack), GameCard.number(1, Suit.green, 5), GameCard.number(2, Suit.yellow, 3)],
    _Do.play,
    pile: [GameCard.number(9, Suit.blue, 10)],
    size: 1,
    power: Power.attack,
  ),
  _Step('On t’attaque ! Lève ton bouclier.', 'You’re attacked! Raise your shield.', [
    GameCard.power(0, Power.shield),
    GameCard.number(1, Suit.green, 5),
    GameCard.number(2, Suit.yellow, 3),
  ], _Do.shield),
  _Step(
    'Domination : tu prends la main.',
    'Domination: you take the lead.',
    [GameCard.power(0, Power.domination), GameCard.number(1, Suit.green, 5), GameCard.number(2, Suit.yellow, 3)],
    _Do.play,
    pile: [GameCard.number(9, Suit.blue, 12)],
    size: 1,
    power: Power.domination,
  ),
  _Step('Plus qu’une carte ! Crie CHAOS.', 'One card left! Call CHAOS.', [GameCard.number(1, Suit.green, 5)], _Do.call),
  _Step('Pose la dernière.', 'Play the last one.', [GameCard.number(1, Suit.green, 5)], _Do.play, pile: [GameCard.number(9, Suit.green, 2)]),
  _Step('Premier sorti : Empereur.', 'First out: Emperor.', [], _Do.end),
];

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> with TickerProviderStateMixin {
  late final Fx _fx = Fx(this);
  int _i = 0, _shake = 0;
  List<GameCard> _hand = List.of(_steps[0].hand), _pile = const [];
  Set<int> _sel = {};
  bool _busy = false, _drew = false;
  Size _size = Size.zero;
  _Step get _s => _steps[_i];

  @override
  void initState() {
    super.initState();
    quinzeFaces = false;
  }

  @override
  void dispose() {
    _fx.dispose();
    quinzeFaces = true;
    super.dispose();
  }

  Offset get _center => Offset(_size.width / 2, _size.height * .36);

  void _load(int i) => setState(() {
    _i = i;
    _hand = List.of(_s.hand);
    _pile = _s.pile;
    _sel = {};
    _busy = _drew = false;
    if (_s.act == _Do.end) {
      audio.play('victory');
      _fx.victory('confetti', _size);
    }
  });

  Future<void> _done() async {
    _busy = true;
    audio.buzz(1);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (mounted && _i < _steps.length - 1) _load(_i + 1);
  }

  void _wrong() {
    audio
      ..play('error')
      ..buzz(1);
    setState(() => _shake++);
  }

  void _tap(GameCard c) {
    if (_busy) return;
    audio.play('select');
    setState(() {
      final same = _hand.where((x) => _sel.contains(x.id)).every((x) => !x.isPower && !c.isPower && x.value == c.value);
      _sel = _sel.contains(c.id)
          ? ({..._sel}..remove(c.id))
          : same
          ? {..._sel, c.id}
          : {c.id};
    });
    if (_s.act == _Do.select) unawaited(_done());
  }

  Future<void> _play() async {
    if (_busy) return;
    final l = _hand.where((c) => _sel.contains(c.id)).toList(), s = _s;
    final t = TableContext(config: const RulesConfig(), pile: _pile);
    final ok = checkPlay(t, l) == null && (s.act == _Do.play || (s.act == _Do.draw && _drew)) && (s.size == 0 || l.length == s.size) && (s.power == null || l.first.power == s.power);
    if (!ok) return _wrong();
    _busy = true;
    audio.play('play');
    setState(() => _hand = _hand.where((c) => !_sel.contains(c.id)).toList());
    await Future.wait([
      for (final (i, c) in l.indexed) _fx.fly(Offset(_size.width / 2, _size.height * .8), _center + Offset((i - (l.length - 1) / 2) * 24, 0), card: c, w0: 80, w1: 92, delay: i * .05),
    ]);
    if (!mounted) return;
    setState(() {
      _pile = l;
      _sel = {};
    });
    switch (l.first.power) {
      case Power.attack:
        audio.play('attack');
        _fx.attack(_center, Offset(_size.width * .82, _size.height * .14), _size);
      case Power.domination:
        audio.play('domination');
        _fx.domination(_center, _size.shortestSide * .6);
      case _:
        if (l.length > 1) {
          audio.play('combo');
          _fx.combo(_center, l.length, suitColor(l.last.suit!));
        }
    }
    await _done();
  }

  void _do(_Do a) {
    if (_busy) return;
    if (a != _s.act || (a == _Do.draw && _drew)) return _wrong();
    switch (a) {
      case _Do.draw:
        audio.play('draw');
        setState(() {
          _drew = true;
          _hand.add(_s.then!);
          _sel = {_s.then!.id};
        });
      case _Do.shield:
        audio.play('shield');
        _fx.shield(Offset(_size.width / 2, _size.height * .62));
        setState(() => _hand.removeAt(0));
        unawaited(_done());
      case _Do.call:
        audio.play('call');
        _fx
          ..ring(Offset(_size.width / 2, _size.height * .6), C.violet, 180)
          ..burst(Offset(_size.width / 2, _size.height * .6), C.violet, n: 50);
        unawaited(_done());
      default:
        audio.play('pass');
        unawaited(_done());
    }
  }

  @override
  Widget build(BuildContext context) => FullScreen(child: _page(context));

  Widget _page(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        TableBackground(app.profile.equipped['table']!),
        SafeArea(
          child: LayoutBuilder(
            builder: (_, b) {
              _size = b.biggest;
              final s = _s, end = s.act == _Do.end, wide = b.maxWidth > b.maxHeight, cw = min((b.maxWidth - 16) / max(3.4, _hand.length.toDouble()) - 7, b.maxHeight * .17);
              final text = Container(
                key: ValueKey(_i),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xD9080B14), borderRadius: BorderRadius.circular(12)),
                child: Text(tr(s.fr, s.en), textAlign: TextAlign.center, style: display(wide ? 20 : 23)),
              );
              return Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Row(
                          children: [
                            IconBtn(Icons.close_rounded, () => Navigator.pop(context), label: tr('Passer', 'Skip')),
                            const SizedBox(width: 14),
                            Expanded(child: Bar(_i / (_steps.length - 1), color: C.gold, height: 10)),
                            const SizedBox(width: 12),
                            Text('${_i + 1}/${_steps.length}', style: display(16, color: C.white)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Pop(key: ValueKey('t$_i'), child: text),
                      Expanded(
                        child: Center(
                          child: end
                              ? SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (var i = 0; i < 8; i++)
                                        Pop(
                                          delay: i * 90,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              PaintBox(wide ? 24 : 40, (c, r) => paintTitle(c, r, i), id: 't$i'),
                                              const SizedBox(width: 12),
                                              SizedBox(
                                                width: 130,
                                                child: Text(titleNames(app.settings.lang)[i], style: display(wide ? 16 : 21, color: titleColors[i])),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              : SizedBox(
                                  width: min(360, b.maxWidth * .8),
                                  height: min(260, b.maxHeight * .32),
                                  child: FittedBox(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: s.act == _Do.shield
                                          ? Pulse(
                                              child: CardView(card: const GameCard.power(50, Power.attack), width: 96, glow: C.red),
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Tap(
                                                  onTap: () => _do(_Do.draw),
                                                  label: tr('Piocher', 'Draw'),
                                                  child: CardView(width: 70, back: app.profile.equipped['back']!, glow: s.act == _Do.draw && !_drew ? C.gold : null),
                                                ),
                                                const SizedBox(width: 22),
                                                if (_pile.isEmpty)
                                                  Container(
                                                    width: 96,
                                                    height: 137,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(10),
                                                      border: Border.all(color: Colors.white24, width: 2.5),
                                                    ),
                                                  )
                                                else
                                                  SizedBox(
                                                    width: 96 + (_pile.length - 1) * 26,
                                                    height: 137,
                                                    child: Stack(
                                                      children: [
                                                        for (final (i, c) in _pile.indexed)
                                                          Positioned(
                                                            left: i * 26,
                                                            child: CardView(card: c, width: 96),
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
                      ),
                      if (end)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Btn(tr('JOUER', 'PLAY'), () => Navigator.pop(context), color: C.red, size: 26, height: 64),
                          ),
                        )
                      else ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: switch (s.act) {
                              _Do.select => const SizedBox(height: 54),
                              _Do.shield => Btn(
                                tr('BOUCLIER', 'SHIELD'),
                                () => _do(_Do.shield),
                                color: powerColor(Power.shield),
                                paint: (c, r) => paintPower(c, r, Power.shield, color: Colors.white),
                              ),
                              _Do.call => Pulse(child: Btn('CHAOS !', () => _do(_Do.call), color: C.violet, size: 26, height: 62)),
                              _ => Row(
                                children: [
                                  if (s.act == _Do.draw) ...[Expanded(child: Btn(tr('PIOCHER', 'DRAW'), _drew ? null : () => _do(_Do.draw), color: C.panel2)), const SizedBox(width: 8)],
                                  if (s.act == _Do.pass) ...[Expanded(child: Btn(tr('PASSER', 'PASS'), () => _do(_Do.pass), color: C.panel2)), const SizedBox(width: 8)],
                                  Expanded(child: Btn(tr('JOUER', 'PLAY'), _sel.isEmpty ? null : _play)),
                                ],
                              ),
                            },
                          ),
                        ),
                        const SizedBox(height: 30),
                        TweenAnimationBuilder<double>(
                          key: ValueKey('s$_shake'),
                          tween: Tween(begin: _shake == 0 ? 0 : 1, end: 0),
                          duration: const Duration(milliseconds: 320),
                          builder: (_, t, w) => Transform.translate(offset: Offset(sin(t * 22) * 9 * t, 0), child: w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final c in _hand)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: GestureDetector(
                                    onTap: () => _tap(c),
                                    onLongPress: () => showCard(context, c, const RulesConfig()),
                                    child: AnimatedSlide(
                                      duration: const Duration(milliseconds: 150),
                                      offset: Offset(0, _sel.contains(c.id) ? -.16 : 0),
                                      child: CardView(card: c, width: cw, glow: _sel.contains(c.id) ? C.white : null),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                  Positioned.fill(child: FxLayer(_fx)),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
