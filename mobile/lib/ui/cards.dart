/// Faces et dos de cartes, tapis de jeu. Chaque carte est dessinée une fois puis mise en cache.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';

/// Rapport largeur / hauteur d'une carte.
const double cardRatio = 0.7;
const double _w = 252, _h = 360;

String powerName(Power p) => [
  tr('Attaque', 'Attack'), tr('Échange', 'Swap'), tr('Retour', 'Reverse'), tr('Blocage', 'Block'), //
  tr('Domination', 'Domination'), tr('Bouclier', 'Shield'), tr('Chaos', 'Chaos'), tr('Vol', 'Steal'),
][p.index];

String powerText(Power p, RulesConfig c) => [
  tr('Le joueur suivant pioche ${c.attackCount} cartes et perd son tour.', 'The next player draws ${c.attackCount} cards and loses their turn.'),
  tr('Échange toute ta main avec un adversaire.', 'Swap your whole hand with an opponent.'),
  tr('Inverse le sens du jeu. En duel, tu rejoues.', 'Reverses the direction. In a duel, you play again.'),
  tr('Le joueur suivant perd son tour.', 'The next player loses their turn.'),
  tr('Vide la pile et tu rejoues.', 'Clears the pile and you play again.'),
  tr('Gardée en main, elle annule une Attaque ou un Blocage.', 'Kept in hand, it cancels an Attack or a Block.'),
  tr('Toutes les mains sont mélangées puis redistribuées.', 'All hands are shuffled together and dealt again.'),
  tr(
    'Donne au hasard ${c.stealCount == 1 ? 'une carte' : '${c.stealCount} cartes'} de ta main à un adversaire.',
    'Gives ${c.stealCount == 1 ? 'a random card' : '${c.stealCount} random cards'} from your hand to an opponent.',
  ),
][p.index];

String suitName(Suit s) => [tr('rouge', 'red'), tr('bleu', 'blue'), tr('vert', 'green'), tr('jaune', 'yellow')][s.index];
String cardLabel(GameCard c) => c.isPower ? powerName(c.power!) : '${c.value} ${suitName(c.suit!)}';

final Map<String, ui.Image> _cache = {};

void clearCardCache() {
  for (final i in _cache.values) {
    i.dispose();
  }
  _cache.clear();
}

ui.Image _face(GameCard c, int attack) {
  final cb = app.settings.colorBlind;
  final key = c.isPower ? '${c.power!.code}$attack${app.settings.lang}' : '${c.suit!.code}${c.value}$cb';
  return _cache[key] ??= rasterize(const Size(_w, _h), (k) => c.isPower ? _paintPower(k, c.power!, attack) : _paintNumber(k, c, cb));
}

ui.Image _back(String id) => _cache['back.$id'] ??= rasterize(const Size(_w, _h), (k) => paintBack(k, id));

final RRect _outer = RRect.fromRectXY(const Rect.fromLTWH(0, 0, _w, _h), 26, 26);

void _text(Canvas c, String t, double size, Offset center, {Color color = Colors.white, Color? outline, double o = 0, double maxWidth = 400, String font = 'Lilita'}) {
  TextPainter tp(Paint p, double s) => TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(fontFamily: font, fontSize: s, height: 1, foreground: p),
    ),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
  )..layout();
  var s = size;
  var p = tp(Paint()..color = color, s);
  while (p.width > maxWidth && s > 8) {
    s *= .94;
    p = tp(Paint()..color = color, s);
  }
  final at = center - Offset(p.width / 2, p.height / 2);
  if (outline != null) tp(line(outline, o), s).paint(c, at + Offset(0, o * .22));
  p.paint(c, at);
}

void _paintNumber(Canvas c, GameCard g, bool cb) {
  final k = suitColor(g.suit!), dark = shade(k, -.62);
  c
    ..drawRRect(_outer, fill(Colors.white))
    ..drawRRect(_outer.deflate(9), grad(_outer.outerRect, [shade(k, .22), k, shade(k, -.4)]))
    ..save()
    ..clipRRect(_outer.deflate(9));
  // Éclats diagonaux : signature graphique du jeu.
  c
    ..drawPath(Path()..addPolygon(const [Offset(0, 250), Offset(_w, 92), Offset(_w, 190), Offset(0, 348)], true), fill(Colors.white.withValues(alpha: .10)))
    ..drawPath(Path()..addPolygon(const [Offset(0, 0), Offset(150, 0), Offset(0, 96)], true), fill(Colors.white.withValues(alpha: .10)))
    ..drawPath(Path()..addPolygon(const [Offset(_w, _h), Offset(70, _h), Offset(_w, 246)], true), fill(Colors.black.withValues(alpha: .14)));
  paintSuit(c, const Rect.fromLTWH(34, 88, 184, 184), g.suit!, color: dark.withValues(alpha: .55), detail: false);
  paintSuit(c, const Rect.fromLTWH(34, 82, 184, 184), g.suit!, color: Colors.white);
  c.restore();
  _text(c, '${g.value}', g.value > 9 ? 112 : 128, const Offset(126, 178), color: dark);
  for (final flip in [false, true]) {
    c.save();
    if (flip) {
      c
        ..translate(_w, _h)
        ..rotate(pi);
    }
    _text(c, '${g.value}', 58, const Offset(46, 48), outline: dark, o: 9);
    paintSuit(c, const Rect.fromLTWH(32, 78, 28, 28), g.suit!);
    if (cb) {
      _text(c, const ['R', 'B', 'V', 'J'][g.suit!.index], 34, const Offset(_w - 44, 44), outline: dark, o: 7);
    }
    c.restore();
  }
  // Une barre distingue 6 et 9 vus à l'envers.
  if (g.value == 6 || g.value == 9) c.drawRRect(RRect.fromRectXY(const Rect.fromLTWH(98, 232, 56, 8), 4, 4), fill(dark));
}

void _paintPower(Canvas c, Power p, int attack) {
  final k = powerColor(p), full = _outer.outerRect;
  c
    ..drawRRect(_outer, grad(full, [shade(k, .5), k, shade(k, -.3), shade(k, .3)]))
    ..drawRRect(_outer.deflate(9), grad(full, [const Color(0xFF27325A), const Color(0xFF0A0E1E)]))
    ..save()
    ..clipRRect(_outer.deflate(9));
  for (var i = 0; i < 16; i++) {
    final a = i * pi / 8, b = a + pi / 22;
    c.drawPath(Path()..addPolygon([const Offset(126, 164), Offset(126 + cos(a) * 320, 164 + sin(a) * 320), Offset(126 + cos(b) * 320, 164 + sin(b) * 320)], true), fill(k.withValues(alpha: .13)));
  }
  c
    ..drawCircle(
      const Offset(126, 164),
      100,
      Paint()..shader = RadialGradient(colors: [k.withValues(alpha: .6), k.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: const Offset(126, 164), radius: 100)),
    )
    ..drawPath(Path()..addPolygon(const [Offset(0, 292), Offset(_w, 270), Offset(_w, _h), Offset(0, _h)], true), grad(full, [k, shade(k, -.4)]))
    ..restore();
  paintPower(c, const Rect.fromLTWH(58, 92, 136, 136), p);
  _text(c, powerName(p).toUpperCase(), 36, const Offset(126, 314), maxWidth: 204, outline: shade(k, -.7), o: 7);
  if (p == Power.attack) _text(c, '+$attack', 78, const Offset(126, 166), outline: const Color(0xFF3A0808), o: 16);
  for (final x in [const Rect.fromLTWH(22, 22, 40, 40), const Rect.fromLTWH(_w - 62, 22, 40, 40)]) {
    paintPower(c, x, p, color: shade(k, .3));
  }
}

const Map<String, List<Color>> _backs = {
  'classic': [Color(0xFF2A3A7E), Color(0xFF0B1022), C.violet], 'neon': [Color(0xFF160A33), Color(0xFF05030F), Color(0xFF32F5FF)], //
  'carbon': [Color(0xFF343B4B), Color(0xFF12151D), C.red], 'royal': [Color(0xFF6B1238), Color(0xFF24051A), C.gold],
  'ice': [Color(0xFFBDEBFF), Color(0xFF2B78C9), Colors.white], 'fire': [Color(0xFFFF8A1F), Color(0xFF7A0F14), C.gold],
  'cyber': [Color(0xFF062B33), Color(0xFF020B12), Color(0xFF2BFFB0)], 'galaxy': [Color(0xFF4A1D8C), Color(0xFF070418), Color(0xFFFF8BE0)],
  'holo': [Color(0xFF8FE9FF), Color(0xFFC78BFF), Colors.white], 'gold': [Color(0xFFFFE9A8), Color(0xFFB8741A), Color(0xFF5A3200)],
};

void paintBack(Canvas c, String id) {
  final b = _backs[id] ?? _backs['classic']!, k = b[2], full = _outer.outerRect, rng = Random(id.hashCode & 0xffff);
  c
    ..drawRRect(_outer, grad(full, [shade(k, .3), k, shade(k, -.4)]))
    ..drawRRect(_outer.deflate(9), grad(full, id == 'holo' ? const [Color(0xFF8FE9FF), Color(0xFFC78BFF), Color(0xFFFF9BC8), Color(0xFFFFF0A0), Color(0xFF8BFFD0)] : [b[0], b[1]]))
    ..save()
    ..clipRRect(_outer.deflate(9));
  final thin = line(k.withValues(alpha: .35), 2.5);
  switch (id) {
    case 'neon':
      for (var i = 0; i < 7; i++) {
        c.drawRRect(RRect.fromRectXY(full.deflate(22.0 + i * 15), 20, 20), line((i.isEven ? k : const Color(0xFFFF3CF0)).withValues(alpha: .8 - i * .09), 3));
      }
    case 'carbon':
      for (var y = 0; y < 30; y++) {
        for (var x = 0; x < 21; x++) {
          c.drawRect(Rect.fromLTWH(x * 12.0, y * 12.0, 11, 5), fill((x + y).isEven ? const Color(0x22FFFFFF) : const Color(0x33000000)));
        }
      }
    case 'royal' || 'gold':
      for (var y = -1; y < 9; y++) {
        for (var x = -1; x < 6; x++) {
          final o = Offset(x * 50.0 + (y.isOdd ? 25 : 0), y * 44.0 + 10);
          c.drawPath(Path()..addPolygon([o + const Offset(0, -20), o + const Offset(16, 0), o + const Offset(0, 20), o + const Offset(-16, 0)], true), line(k.withValues(alpha: .45), 2.5));
        }
      }
    case 'ice':
      for (var i = 0; i < 26; i++) {
        final o = Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), s = 20 + rng.nextDouble() * 60;
        c.drawPath(Path()..addPolygon([o, o + Offset(s, s * .3), o + Offset(s * .4, s * 1.2)], true), fill(Colors.white.withValues(alpha: .05 + rng.nextDouble() * .14)));
      }
    case 'fire':
      for (var i = 0; i < 9; i++) {
        paintSuit(c, Rect.fromLTWH(i * 34.0 - 30, 170 + rng.nextDouble() * 70, 84, 190), Suit.red, color: (i.isEven ? C.gold : C.red).withValues(alpha: .4), detail: false);
      }
    case 'cyber':
      for (var i = 0; i < 22; i++) {
        var o = Offset((rng.nextInt(12) * 22).toDouble(), (rng.nextInt(17) * 22).toDouble());
        final p = Path()..moveTo(o.dx, o.dy);
        for (var j = 0; j < 3; j++) {
          o += [const Offset(44, 0), const Offset(0, 44), const Offset(22, 22)][rng.nextInt(3)];
          p.lineTo(o.dx, o.dy);
        }
        c
          ..drawPath(p, thin)
          ..drawCircle(o, 4, fill(k.withValues(alpha: .7)));
      }
    case 'galaxy':
      for (var i = 0; i < 130; i++) {
        c.drawCircle(Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), .6 + rng.nextDouble() * 2, fill(Colors.white.withValues(alpha: .3 + rng.nextDouble() * .7)));
      }
      c.drawCircle(
        const Offset(126, 180),
        150,
        Paint()..shader = RadialGradient(colors: [k.withValues(alpha: .6), k.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: const Offset(126, 180), radius: 150)),
      );
    default:
      for (var i = -8; i < 12; i++) {
        c.drawLine(Offset(i * 36.0, 0), Offset(i * 36.0 + 250, _h), thin);
      }
  }
  c
    ..restore()
    ..drawRRect(_outer.deflate(22), line(k.withValues(alpha: .8), 3))
    ..drawCircle(const Offset(126, 180), 70, fill(id == 'ice' || id == 'holo' ? const Color(0xFF1B2A5C) : b[1]))
    ..drawCircle(const Offset(126, 180), 70, line(k, 4));
  paintVortex(
    c,
    const Rect.fromLTWH(72, 126, 108, 108),
    colors: id == 'classic'
        ? const [C.red, C.violet, C.blue]
        : id == 'gold'
        ? const [Color(0xFFFFE9A8), C.gold, Colors.white]
        : [k, shade(k, .5), shade(k, -.2)],
  );
  c.drawCircle(const Offset(126, 180), 8, fill(Colors.white));
}

/// Dessine une carte dans un canevas (cartes en vol, décor). `null` : face cachée.
void drawCard(Canvas c, Rect r, GameCard? card, {String back = 'classic', int attack = 3, double alpha = 1}) => c.drawImageRect(
  card == null ? _back(back) : _face(card, attack),
  const Rect.fromLTWH(0, 0, _w, _h),
  r,
  Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Color.fromRGBO(255, 255, 255, alpha),
);

class CardView extends StatelessWidget {
  const CardView({super.key, this.card, required this.width, this.back = 'classic', this.dim = false, this.glow, this.attack = 3});

  /// `null` : carte face cachée.
  final GameCard? card;
  final double width;
  final String back;
  final bool dim;
  final Color? glow;
  final int attack;

  @override
  Widget build(BuildContext context) => Semantics(
    label: card == null ? tr('carte cachée', 'hidden card') : cardLabel(card!),
    child: CustomPaint(size: Size(width, width / cardRatio), painter: _CardPainter(card == null ? _back(back) : _face(card!, attack), dim, glow, app.settings.softShadows)),
  );
}

class _CardPainter extends CustomPainter {
  _CardPainter(this.img, this.dim, this.glow, this.shadow);
  final ui.Image img;
  final bool dim, shadow;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s, rr = RRect.fromRectXY(r, s.width * .104, s.width * .104);
    if (glow != null) {
      canvas.drawRRect(
        rr.inflate(s.width * .03),
        Paint()
          ..color = glow!
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * .07),
      );
    } else if (shadow) {
      canvas.drawRRect(
        rr.shift(Offset(0, s.width * .04)),
        Paint()
          ..color = const Color(0x88000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * .05),
      );
    }
    canvas.drawImageRect(img, const Rect.fromLTWH(0, 0, _w, _h), r, Paint()..filterQuality = FilterQuality.medium);
    if (dim) canvas.drawRRect(rr, fill(const Color(0x8A080B14)));
  }

  @override
  bool shouldRepaint(_CardPainter o) => o.img != img || o.dim != dim || o.glow != glow || o.shadow != shadow;
}

// ------------------------------------------------------------------ Tapis

const Map<String, List<Color>> _tables = {
  'casino': [Color(0xFF14724F), Color(0xFF053325), Color(0xFF2BB583)], 'dark': [Color(0xFF263154), Color(0xFF0A0E1C), C.violet], //
  'wood': [Color(0xFF8A5630), Color(0xFF3A1E0E), Color(0xFFC58A55)], 'neon': [Color(0xFF1C0F3F), Color(0xFF070314), Color(0xFF32F5FF)],
  'marble': [Color(0xFF56617E), Color(0xFF232A3D), Color(0xFFE6ECFF)], 'royal': [Color(0xFF7A1640), Color(0xFF2A0718), C.gold],
  'future': [Color(0xFF123A66), Color(0xFF050F22), Color(0xFF49C6FF)], 'volcano': [Color(0xFF5A1A12), Color(0xFF160507), Color(0xFFFF6A1F)],
  'galaxy': [Color(0xFF3A1B78), Color(0xFF070418), Color(0xFFFF8BE0)], 'custom': [Color(0xFF32409A), Color(0xFF120A34), C.red],
};

Color tableAccent(String id) => (_tables[id] ?? _tables['casino']!)[2];

void paintTable(Canvas c, Size s, String id) {
  final t = _tables[id] ?? _tables['casino']!, k = t[2], r = Offset.zero & s, rng = Random(id.hashCode & 0xffff);
  final m = max(s.width, s.height), o = Offset(s.width / 2, s.height * .42);
  c.drawRect(r, Paint()..shader = RadialGradient(center: const Alignment(0, -.16), radius: 1.05, colors: [t[0], t[1]]).createShader(r));
  switch (id) {
    case 'wood':
      for (var i = 0; i * 64.0 < s.height; i++) {
        c.drawRect(Rect.fromLTWH(0, i * 64.0, s.width, 62), fill((i.isEven ? Colors.white : Colors.black).withValues(alpha: .05)));
        for (var j = 0; j < 4; j++) {
          final y = i * 64.0 + 8 + j * 15 + rng.nextDouble() * 5;
          c.drawPath(
            Path()
              ..moveTo(0, y)
              ..cubicTo(s.width * .3, y + rng.nextDouble() * 12 - 6, s.width * .6, y - rng.nextDouble() * 12 + 6, s.width, y),
            line(Colors.black.withValues(alpha: .13), 1.6),
          );
        }
      }
    case 'marble':
      for (var i = 0; i < 11; i++) {
        var p = Offset(rng.nextDouble() * s.width, -10);
        final path = Path()..moveTo(p.dx, p.dy);
        while (p.dy < s.height + 20) {
          p += Offset(rng.nextDouble() * 90 - 40, 30 + rng.nextDouble() * 50);
          path.lineTo(p.dx, p.dy);
        }
        c.drawPath(path, line(k.withValues(alpha: .05 + rng.nextDouble() * .12), .8 + rng.nextDouble() * 3));
      }
    case 'volcano':
      for (var i = 0; i < 13; i++) {
        var p = Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height);
        final path = Path()..moveTo(p.dx, p.dy);
        for (var j = 0; j < 6; j++) {
          p += Offset(rng.nextDouble() * 80 - 40, rng.nextDouble() * 80 - 40);
          path.lineTo(p.dx, p.dy);
        }
        c
          ..drawPath(path, line(k.withValues(alpha: .22), 8))
          ..drawPath(path, line(C.gold.withValues(alpha: .55), 1.8));
      }
    case 'galaxy':
      for (var i = 0; i < 190; i++) {
        c.drawCircle(Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), .4 + rng.nextDouble() * 1.5, fill(Colors.white.withValues(alpha: .2 + rng.nextDouble() * .6)));
      }
      for (final (dx, dy, col) in [(.2, .25, C.violet), (.8, .6, k), (.4, .85, C.blue)]) {
        final q = Rect.fromCircle(center: Offset(s.width * dx, s.height * dy), radius: m * .32);
        c.drawOval(q, Paint()..shader = RadialGradient(colors: [col.withValues(alpha: .28), col.withValues(alpha: 0)]).createShader(q));
      }
    case 'neon' || 'future':
      for (var i = 0; i < 18; i++) {
        final a = i * pi / 9;
        c.drawLine(o + Offset(cos(a), sin(a)) * 60, o + Offset(cos(a), sin(a)) * m, line(k.withValues(alpha: .12), 1.5));
      }
      for (var i = 1; i < 7; i++) {
        c.drawCircle(o, i * m * .09, line((id == 'neon' && i.isOdd ? const Color(0xFFFF3CF0) : k).withValues(alpha: .2), id == 'neon' ? 2.5 : 1.2));
      }
    case 'royal' || 'custom':
      for (var y = 0; y * 46.0 < s.height + 46; y++) {
        for (var x = 0; x * 52.0 < s.width + 52; x++) {
          final p = Offset(x * 52.0 + (y.isOdd ? 26 : 0), y * 46.0);
          if (id == 'royal') {
            c.drawPath(Path()..addPolygon([p + const Offset(0, -14), p + const Offset(11, 0), p + const Offset(0, 14), p + const Offset(-11, 0)], true), fill(k.withValues(alpha: .07)));
          } else {
            paintSuit(c, Rect.fromCenter(center: p, width: 20, height: 20), Suit.values[(x + y) % 4], color: Colors.white.withValues(alpha: .06), detail: false);
          }
        }
      }
    default:
      for (var i = 0; i < 900 && id == 'casino'; i++) {
        c.drawCircle(Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), .8, fill((i.isEven ? Colors.white : Colors.black).withValues(alpha: .05)));
      }
  }
  // Assombrissement des bords : le regard reste au centre.
  c.drawRect(r, Paint()..shader = const RadialGradient(center: Alignment(0, -.1), radius: 1.1, colors: [Color(0x00000000), Color(0x00000000), Color(0x99000000)], stops: [0, .55, 1]).createShader(r));
}

class TableBackground extends StatelessWidget {
  const TableBackground(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _TablePainter(id)),
  );
}

class _TablePainter extends CustomPainter {
  _TablePainter(this.id);
  final String id;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    paintTable(canvas, size, id);
  }

  @override
  bool shouldRepaint(_TablePainter o) => o.id != id;
}
