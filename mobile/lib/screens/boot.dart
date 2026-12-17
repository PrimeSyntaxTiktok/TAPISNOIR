/// Démarrage : écran animé, chargement, présentation, création du profil, maintenance.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../core/cloud.dart';
import '../core/native.dart';
import '../core/updater.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'home.dart';
import 'settings.dart';

class BootScreen extends StatefulWidget {
  const BootScreen({super.key});
  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    await Future.wait([if (!app.ready) app.load(), Future<void>.delayed(const Duration(milliseconds: 2000))]);
    if (!mounted) return;
    audio.music('music_menu');
    unawaited(updater.check());
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const Gate(),
        transitionsBuilder: (_, a, _, w) => FadeTransition(opacity: a, child: w),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FullScreen(
    child: Scaffold(
      body: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(painter: _SplashPainter(_c.value), child: const SizedBox.expand()),
      ),
    ),
  );
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.t);
  final double t;
  static const _cards = [
    GameCard.number(0, Suit.red, 7), GameCard.french(1, Pip.spade, 14), GameCard.number(2, Suit.blue, 4), GameCard.french(3, Pip.heart, 13), //
    GameCard.special(4, Special.plus, value: 15), GameCard.french(5, Pip.diamond, 12), GameCard.number(6, Suit.yellow, 9), GameCard.french(7, Pip.club, 11),
  ];

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, o = Offset(s.width / 2, s.height * .46), m = s.shortestSide;
    c.drawRect(r, grad(r, const [Color(0xFF131B33), C.bg, Color(0xFF120B22)], a: Alignment.topCenter, b: Alignment.bottomCenter));
    final glow = Rect.fromCircle(center: o, radius: m * .9 * Curves.easeOut.transform(t));
    if (!glow.isEmpty) c.drawOval(glow, Paint()..shader = RadialGradient(colors: [C.violet.withValues(alpha: .4), C.blue.withValues(alpha: .12), C.blue.withValues(alpha: 0)]).createShader(glow));
    // Les cartes aspirées vers le centre, puis le logo jaillit.
    final k = Curves.easeInCubic.transform((t / .55).clamp(0, 1));
    if (k < 1) {
      for (var i = 0; i < 8; i++) {
        final a = i * pi / 4 + k * 4.2, d = m * .75 * (1 - k), w = 88 * (1 - k * .8);
        c
          ..save()
          ..translate(o.dx + cos(a) * d, o.dy + sin(a) * d)
          ..rotate(a + pi / 2);
        drawCard(
          c,
          Rect.fromCenter(center: Offset.zero, width: w, height: w / cardRatio),
          _cards[i],
          alpha: min(1, t * 8),
        );
        c.restore();
      }
    }
    final b = ((t - .52) / .3).clamp(0.0, 1.0);
    if (b > 0) {
      for (var i = 0; i < 2; i++) {
        final w = ((b - i * .15) / .85).clamp(0.0, 1.0);
        c.drawCircle(o, m * .85 * w, line((i == 0 ? C.gold : C.violet).withValues(alpha: 1 - w), 16 * (1 - w) + .5));
      }
      final w = min(m * .82, 460.0), e = Curves.easeOutBack.transform(b);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(e)
        ..translate(-w / 2, -w * .27);
      paintLogo(c, Size(w, w * .54), turn: t * 3);
      c.restore();
    }
    final q = ((t - .8) / .2).clamp(0.0, 1.0);
    if (q > 0) {
      final tp = TextPainter(
        text: TextSpan(
          text: Brand.slogan,
          style: body(17, color: C.grey.withValues(alpha: q)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, Offset(o.dx - tp.width / 2, o.dy + min(m * .82, 460) * .32));
      final bar = Rect.fromCenter(center: Offset(o.dx, s.height * .88), width: 150, height: 5);
      c.drawRRect(RRect.fromRectXY(bar, 3, 3), fill(const Color(0x33FFFFFF)));
      c.drawRRect(RRect.fromRectXY(Rect.fromLTWH(bar.left, bar.top, bar.width * q, 5), 3, 3), fill(C.blue));
    }
  }

  @override
  bool shouldRepaint(_SplashPainter o) => o.t != t;
}

/// Choisit le premier écran : présentation, profil, blocage ou accueil.
class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([app, app.cloud]),
    builder: (_, _) {
      if (updater.mandatory) return const BlockedScreen(update: true);
      if (!app.settings.introDone) return const IntroScreen();
      return const HomeScreen();
    },
  );
}

/// Mise à jour obligatoire. Les parties locales restent possibles en maintenance.
class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key, this.update = false});
  final bool update;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Backdrop(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const LogoView(width: 260),
                  const SizedBox(height: 24),
                  Text(tr('Mise à jour nécessaire', 'Update required'), textAlign: TextAlign.center, style: display(26)),
                  const SizedBox(height: 18),
                  if (kIsWeb && !Native.desktop)
                    Btn(tr('RECHARGER', 'RELOAD'), Native.installUpdate, icon: Icons.refresh_rounded, color: C.gold)
                  else ...[
                    const VersionPanel(compact: true),
                    const SizedBox(height: 8),
                    Btn(tr('Télécharger à la main', 'Download manually'), () => Native.openUrl(updater.page), color: C.panel2),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  int _i = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_i < 2) return _pages.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    final ok = await go<bool>(context, const ProfileSetup());
    if (ok == true) app.settings.set('introDone', true);
  }

  Widget _fan(List<GameCard> l, double w) => SizedBox(
    width: w * 3,
    height: w * 1.9,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (final (i, x) in l.indexed)
          Transform.translate(
            offset: Offset((i - (l.length - 1) / 2) * w * .56, ((i - (l.length - 1) / 2) * (i - (l.length - 1) / 2)) * w * .06),
            child: Transform.rotate(
              angle: (i - (l.length - 1) / 2) * .16,
              child: CardView(card: x, width: w),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (_, box) {
              final w = min(box.maxWidth * .3, box.maxHeight * .2), wide = box.maxWidth > box.maxHeight;
              final pages = [
                (
                  _fan(const [GameCard.number(0, Suit.red, 7), GameCard.special(1, Special.plus, value: 15), GameCard.number(2, Suit.blue, 9)], w),
                  tr('Le +15', 'The +15'),
                  tr('Jamais de +2 sur +4. Jamais finir sur une noire.', 'Never +2 on +4. Never end on a black card.'),
                ),
                (
                  _fan(const [GameCard.french(3, Pip.spade, 14), GameCard.french(4, Pip.heart, 13), GameCard.french(5, Pip.club, 12)], w),
                  tr('Les vrais jeux', 'The real games'),
                  tr('Président, 8 américain, Menteur, Bataille, Petits chevaux.', 'President, Crazy Eights, Liar, War, Ludo.'),
                ),
                (
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final g in [Game.president, Game.chevaux, Game.menteur]) PaintBox(w * .85, (c, r) => paintGame(c, r, g), id: 'i${g.name}'),
                    ],
                  ),
                  tr('Entre amis', 'With friends'),
                  tr('En ligne, en Wi-Fi ou contre les bots.', 'Online, on Wi-Fi or against bots.'),
                ),
              ];
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Row(
                      children: [
                        SizedBox(width: 110, child: Choice(const {'fr': 'FR', 'en': 'EN'}, app.settings.lang, (v) => setState(() => app.settings.set('lang', v)))),
                      ],
                    ),
                  ),
                  if (!wide || box.maxHeight > 700)
                    Padding(
                      padding: EdgeInsets.only(top: box.maxHeight * .04),
                      child: LogoView(width: min(300, box.maxWidth * .7)),
                    ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (i) => setState(() => _i = i),
                      children: [
                        for (final (art, t, d) in pages)
                          Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                children: [
                                  art,
                                  const SizedBox(height: 20),
                                  Text(t, textAlign: TextAlign.center, style: display(28)),
                                  const SizedBox(height: 8),
                                  Text(
                                    d,
                                    textAlign: TextAlign.center,
                                    style: body(17, color: C.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: i == _i ? 26 : 9,
                          height: 9,
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: i == _i ? C.gold : C.panel2, borderRadius: BorderRadius.circular(5)),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Btn(_i < 2 ? tr('SUIVANT', 'NEXT') : tr('COMMENCER', 'START'), _next, size: 22, height: 60)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Pseudo et avatar. Aucun compte demandé.
class ProfileSetup extends StatefulWidget {
  const ProfileSetup({super.key});
  @override
  State<ProfileSetup> createState() => _ProfileSetupState();
}

class _ProfileSetupState extends State<ProfileSetup> {
  late final _name = TextEditingController(text: app.profile.name);
  late String _avatar = app.profile.equipped['avatar']!;
  String? _err;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final n = _name.text.trim();
    if (!Cloud.namePattern.hasMatch(n)) return setState(() => _err = errText('nameFormat'));
    if (maskInsults(n) != n) return setState(() => _err = errText('nameRefused'));
    // Déjà connecté : le pseudo est réservé en ligne tout de suite.
    if (app.cloud.state == CloudState.needName) {
      setState(() => _busy = true);
      final e = await app.cloud.claimName(n);
      if (!mounted) return;
      setState(() => _busy = false);
      if (e == 'nameTaken') return setState(() => _err = errText('nameTaken'));
    }
    app.profile
      ..name = n
      ..equipped['avatar'] = _avatar
      ..updatedAt = DateTime.now().millisecondsSinceEpoch;
    app.touchProfile();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Ton profil', 'Your profile'),
    maxWidth: 480,
    bottom: Btn(tr('C’EST PARTI', 'LET’S GO'), _save, busy: _busy, size: 21, height: 60),
    child: Column(
      children: [
        const SizedBox(height: 8),
        AvatarView(_avatar, frame: app.profile.equipped['frame']!, size: 120),
        const SizedBox(height: 18),
        Field(_name, tr('Pseudo', 'Name'), max: 16, error: _err, icon: Icons.person_rounded, onSubmit: (_) => _save(), onChanged: (_) => _err == null ? null : setState(() => _err = null)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final c in cosmetics)
              if (c.kind == CosmeticKind.avatar && app.profile.owned.contains(c.key))
                Tap(
                  label: cosmeticName(c),
                  onTap: () => setState(() => _avatar = c.id),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _avatar == c.id ? C.gold : Colors.transparent, width: 3),
                    ),
                    child: AvatarView(c.id, size: 64),
                  ),
                ),
          ],
        ),
        if (!app.settings.introDone && !app.cloud.signedIn) ...[
          const SizedBox(height: 20),
          Btn(
            tr('J’ai déjà un compte', 'I already have an account'),
            () async {
              final ok = await go<bool>(context, const LoginScreen());
              if (ok != true || !mounted) return;
              app.profile.name.isNotEmpty ? Navigator.pop(this.context, true) : setState(() {});
            },
            color: C.panel2,
            size: 16,
            height: 48,
          ),
        ],
      ],
    ),
  );
}
