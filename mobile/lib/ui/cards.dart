/// Faces et dos de cartes, tapis de jeu. Chaque carte est dessinée une fois puis mise en cache.
library;

import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';
import 'deck.dart';

/// Rapport largeur / hauteur d'une carte.
const double cardRatio = 0.7;
const double _w = 252, _h = 360;

/// Finesse des images : nettes jusqu'à 350 pixels réels de large.
const double _fine = 1.4;
const Rect _src = Rect.fromLTWH(0, 0, _w * _fine, _h * _fine);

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
String cardLabel(GameCard c) {
  if (c.isPower) return powerName(c.power!);
  if (c.pip != null && c.value == 0) return 'Joker';
  if (c.pip != null) return '${rankName(c.value)} ${tr('de', 'of')} ${pipName(c.pip!)}';
  if (c.special != null) return '${specialName(c)}${c.suit == null ? '' : ' ${suitName(c.suit!)}'}';
  return '${c.value} ${suitName(c.suit!)}';
}

/// Chiffres du jeu Chaos ou du +15 : même objet carte, deux dessins.
bool quinzeFaces = true;

final Map<String, ui.Image> _cache = {};

void clearCardCache() {
  for (final i in _cache.values) {
    i.dispose();
  }
  _cache.clear();
}

ui.Image _face(GameCard c, int attack) {
  final cb = app.settings.colorBlind;
  final style = '$cb${app.settings.lang}', head = c.code.substring(0, c.code.indexOf('.'));
  final q = c.special != null || (quinzeFaces && c.suit != null);
  return _cache['${q ? 'q' : ''}$head$attack$style'] ??= _print(
    (k) => c.pip != null
        ? paintFrench(k, c, four: cb)
        : q
        ? paintQuinze(k, c, letter: cb)
        : c.isPower
        ? _paintPower(k, c.power!, attack)
        : _paintNumber(k, c, cb),
  );
}

ui.Image _print(void Function(Canvas c) f) => rasterize(_src.size, (k) {
  k.scale(_fine);
  f(k);
});

ui.Image _back(String id) => _cache['back.$id'] ??= _print((k) => paintBack(k, id));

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
  'classic': [Color(0xFF1E1E25), Color(0xFF060608), Color(0xFFE0B65A)], 'neon': [Color(0xFF160A33), Color(0xFF05030F), Color(0xFF32F5FF)], //
  'carbon': [Color(0xFF343B4B), Color(0xFF12151D), C.red], 'royal': [Color(0xFF6B1238), Color(0xFF24051A), C.gold],
  'ice': [Color(0xFFBDEBFF), Color(0xFF2B78C9), Colors.white], 'fire': [Color(0xFFFF8A1F), Color(0xFF7A0F14), C.gold],
  'cyber': [Color(0xFF062B33), Color(0xFF020B12), Color(0xFF2BFFB0)], 'galaxy': [Color(0xFF4A1D8C), Color(0xFF070418), Color(0xFFFF8BE0)],
  'holo': [Color(0xFF8FE9FF), Color(0xFFC78BFF), Colors.white], 'gold': [Color(0xFFFFE9A8), Color(0xFFB8741A), Color(0xFF5A3200)],
  'chess': [Color(0xFF2A2A30), Color(0xFF0B0B0E), Color(0xFFEDE6D6)], 'tartan': [Color(0xFF9A1A28), Color(0xFF3A060C), Color(0xFFF2C552)],
  'velvet': [Color(0xFF7A0F2A), Color(0xFF2A0410), C.gold], 'sunburst': [Color(0xFFFFB020), Color(0xFF8A2A00), Colors.white],
  'honeycomb': [Color(0xFFF2B430), Color(0xFF6A3A00), Color(0xFFFFF0B0)], 'deco': [Color(0xFF0E2A2A), Color(0xFF030B0B), Color(0xFFE0B65A)],
  'waves': [Color(0xFF1A4F9C), Color(0xFF07173A), Color(0xFFBFE6FF)], 'sakura': [Color(0xFFFFD0E0), Color(0xFFB0407A), Colors.white],
  'guilloche': [Color(0xFF1B3A5C), Color(0xFF06111E), Color(0xFFBFD8FF)], 'scales': [Color(0xFF0F5A3A), Color(0xFF031A10), Color(0xFF6BFFB8)],
  'pearl': [Color(0xFFF4F0FF), Color(0xFFB9B0D8), Color(0xFF8A7FC0)], 'emerald': [Color(0xFF1FD08A), Color(0xFF033A22), Color(0xFFB8FFE0)],
  'ruby': [Color(0xFFFF3B5C), Color(0xFF4A0010), Color(0xFFFFC2CF)], 'sapphire': [Color(0xFF3A7BFF), Color(0xFF06134A), Color(0xFFC2D8FF)],
  'aurora': [Color(0xFF0B2A3A), Color(0xFF030812), Color(0xFF5CFFC8)], 'obsidian': [Color(0xFF22222A), Color(0xFF000000), Color(0xFFB05CFF)],
  'diamond': [Color(0xFFF2FAFF), Color(0xFF9AB8E0), Colors.white],
};

/// Dos historiques : tourbillon au centre. Les autres portent le pique doré.
const Set<String> _vortexBacks = {'neon', 'carbon', 'royal', 'ice', 'fire', 'cyber', 'galaxy', 'holo', 'gold'};
const Set<String> _lightBacks = {'ice', 'holo', 'pearl', 'diamond', 'sakura', 'sunburst', 'honeycomb'};

const Offset _mid = Offset(126, 180);

void paintBack(Canvas c, String id) {
  final b = _backs[id] ?? _backs['classic']!, k = b[2], full = _outer.outerRect, rng = Random(id.hashCode & 0xffff);
  c
    ..drawRRect(_outer, grad(full, [shade(k, .3), k, shade(k, -.4)]))
    ..drawRRect(_outer.deflate(9), grad(full, id == 'holo' ? const [Color(0xFF8FE9FF), Color(0xFFC78BFF), Color(0xFFFF9BC8), Color(0xFFFFF0A0), Color(0xFF8BFFD0)] : [b[0], b[1]]))
    ..save()
    ..clipRRect(_outer.deflate(9));
  final thin = line(k.withValues(alpha: .35), 2.5);
  switch (id) {
    case 'chess':
      for (var y = 0; y < 16; y++) {
        for (var x = 0; x < 11; x++) {
          if ((x + y).isEven) c.drawRect(Rect.fromLTWH(x * 24.0, y * 24.0, 24, 24), fill(k.withValues(alpha: .12)));
        }
      }
    case 'tartan':
      for (var i = 0; i < 12; i++) {
        final w = i % 3 == 0 ? 14.0 : 5.0, col = i % 3 == 0 ? const Color(0x730E2A1C) : k.withValues(alpha: .3);
        c
          ..drawRect(Rect.fromLTWH(i * 24.0, 0, w, _h), fill(col))
          ..drawRect(Rect.fromLTWH(0, i * 32.0, _w, w), fill(col));
      }
    case 'velvet':
      for (var i = -12; i < 22; i++) {
        c
          ..drawLine(Offset(i * 30.0, 0), Offset(i * 30.0 + 360, _h), line(Colors.black.withValues(alpha: .35), 2))
          ..drawLine(Offset(i * 30.0, 0), Offset(i * 30.0 - 360, _h), line(Colors.black.withValues(alpha: .35), 2));
      }
      for (var y = 0; y < 25; y++) {
        for (var x = 0; x < 18; x++) {
          if ((x + y).isEven) c.drawCircle(Offset(x * 15.0, y * 15.0), 2.4, fill(k.withValues(alpha: .7)));
        }
      }
    case 'sunburst':
      for (var i = 0; i < 36; i += 2) {
        final a = i * pi / 18, e = (i + 1) * pi / 18;
        c.drawPath(Path()..addPolygon([_mid, _mid + Offset(cos(a), sin(a)) * 400, _mid + Offset(cos(e), sin(e)) * 400], true), fill(k.withValues(alpha: .16)));
      }
    case 'honeycomb':
      for (var y = -1; y < 17; y++) {
        for (var x = -1; x < 11; x++) {
          final o = Offset(x * 27.7 + (y.isOdd ? 13.9 : 0), y * 24.0);
          c.drawPath(Path()..addPolygon([for (var j = 0; j < 6; j++) o + Offset(cos(j * pi / 3 + pi / 6), sin(j * pi / 3 + pi / 6)) * 15], true), line(k.withValues(alpha: .4), 2));
        }
      }
    case 'deco':
      for (var y = 0; y < 12; y++) {
        for (var x = -1; x < 7; x++) {
          final o = Offset(x * 44.0 + (y.isOdd ? 22 : 0), y * 34.0 + 24), q = Rect.fromCircle(center: o, radius: 22);
          c.drawArc(q, pi, pi, true, fill(Color.lerp(b[0], b[1], y / 12)!));
          for (var r = 22.0; r > 4; r -= 6) {
            c.drawArc(Rect.fromCircle(center: o, radius: r), pi, pi, false, line(k.withValues(alpha: .55), 1.6));
          }
        }
      }
    case 'waves' || 'scales':
      final sc = id == 'scales';
      for (var j = 0; j < 26; j++) {
        final y = sc ? 25 - j : j;
        for (var x = -1; x < 10; x++) {
          final o = Offset(x * 32.0 + (y.isOdd ? 16 : 0), y * 16.0 - 8);
          c.drawCircle(o, 21, fill(Color.lerp(b[0], b[1], y / 26)!));
          if (sc) {
            c
              ..drawCircle(o, 21, line(k.withValues(alpha: .55), 2))
              ..drawArc(Rect.fromCircle(center: o.translate(0, 4), radius: 13), .5, pi - 1, false, line(Colors.white.withValues(alpha: .14), 3));
          } else {
            for (var r = 21.0; r > 3; r -= 5) {
              c.drawCircle(o, r, line(k.withValues(alpha: .45), 1.6));
            }
          }
        }
      }
    case 'sakura':
      for (var i = 0; i < 30; i++) {
        final o = Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), s = 6 + rng.nextDouble() * 10, a = rng.nextDouble() * pi;
        for (var j = 0; j < 5; j++) {
          final d = a + j * 2 * pi / 5;
          c.drawOval(Rect.fromCenter(center: o + Offset(cos(d), sin(d)) * s * .8, width: s, height: s), fill((j.isEven ? Colors.white : const Color(0xFFFF9EC4)).withValues(alpha: .55)));
        }
        c.drawCircle(o, s * .3, fill(const Color(0xCCFFE08A)));
      }
    case 'guilloche':
      for (var i = 0; i < 36; i++) {
        final d = Offset(cos(i * pi / 18), sin(i * pi / 18));
        c
          ..drawCircle(_mid + d * 60, 90, line(k.withValues(alpha: .2), 1.2))
          ..drawCircle(_mid + d * 150, 40, line(k.withValues(alpha: .16), 1));
      }
    case 'pearl':
      for (var i = 0; i < 14; i++) {
        c.drawCircle(_mid, 20.0 + i * 18, line(const [Color(0xFFFFC2E0), Color(0xFFBFE6FF), Color(0xFFFFF0B0)][i % 3].withValues(alpha: .6), 6));
      }
    case 'emerald' || 'ruby' || 'sapphire' || 'diamond':
      for (var i = 0; i < 16; i++) {
        final a = i * pi / 8, e = (i + 1) * pi / 8;
        c.drawPath(
          Path()..addPolygon([_mid, _mid + Offset(cos(a), sin(a)) * 260, _mid + Offset(cos(e), sin(e)) * 260], true),
          fill((i.isEven ? Colors.white : Colors.black).withValues(alpha: i.isEven ? .12 : .16)),
        );
      }
      for (var r = 95.0; r < 300; r += 55) {
        c.drawPath(Path()..addPolygon([for (var j = 0; j < 8; j++) _mid + Offset(cos(j * pi / 4 + pi / 8), sin(j * pi / 4 + pi / 8)) * r], true), line(k.withValues(alpha: .35), 2));
      }
      if (id == 'diamond') {
        for (var i = 0; i < 16; i++) {
          paintSparkle(c, Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), 4 + rng.nextDouble() * 9, Colors.white.withValues(alpha: .9));
        }
      }
    case 'aurora':
      for (var i = 0; i < 90; i++) {
        c.drawCircle(Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), .5 + rng.nextDouble() * 1.4, fill(Colors.white.withValues(alpha: .25 + rng.nextDouble() * .6)));
      }
      for (var j = 0; j < 4; j++) {
        final y0 = 50.0 + j * 75, p = Path()..moveTo(-20, y0);
        for (var x = 0.0; x <= 280; x += 20) {
          p.lineTo(x, y0 + sin(x / 40 + j * 1.7) * 26);
        }
        c.drawPath(p, line(const [Color(0xFF5CFFC8), Color(0xFF7A5CFF), Color(0xFF3AD0FF), Color(0xFFB05CFF)][j].withValues(alpha: .32), 34)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
      }
    case 'obsidian':
      for (var i = 0; i < 22; i++) {
        final o = Offset(rng.nextDouble() * _w, rng.nextDouble() * _h), s = 30 + rng.nextDouble() * 70, a = rng.nextDouble() * pi * 2;
        final pts = [o, o + Offset(cos(a), sin(a)) * s, o + Offset(cos(a + 1.1), sin(a + 1.1)) * s * .7];
        c
          ..drawPath(Path()..addPolygon(pts, true), fill(Colors.white.withValues(alpha: .04 + rng.nextDouble() * .06)))
          ..drawLine(pts[0], pts[1], line(k.withValues(alpha: .55), 1.4));
      }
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
    ..drawCircle(
      _mid,
      70,
      fill(
        id == 'ice' || id == 'holo'
            ? const Color(0xFF1B2A5C)
            : _lightBacks.contains(id)
            ? const Color(0xFF141018)
            : b[1],
      ),
    )
    ..drawCircle(_mid, 70, line(k, 4));
  if (!_vortexBacks.contains(id)) {
    paintSpade(c, const Rect.fromLTWH(86, 136, 80, 84));
    return;
  }
  paintVortex(c, const Rect.fromLTWH(72, 126, 108, 108), colors: id == 'gold' ? const [Color(0xFFFFE9A8), C.gold, Colors.white] : [k, shade(k, .5), shade(k, -.2)]);
  c.drawCircle(const Offset(126, 180), 8, fill(Colors.white));
}

/// Dessine une carte dans un canevas (cartes en vol, décor). `null` : face cachée.
void drawCard(Canvas c, Rect r, GameCard? card, {String back = 'classic', int attack = 3, double alpha = 1}) => c.drawImageRect(
  card == null ? _back(back) : _face(card, attack),
  _src,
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
      canvas
        ..drawRRect(
          rr.shift(Offset(s.width * .02, s.width * .055)),
          Paint()
            ..color = const Color(0x70000000)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * .06),
        )
        // La tranche de la carte.
        ..drawRRect(rr.shift(Offset(0, s.width * .012)), fill(const Color(0xFF9A9383)));
    }
    canvas.drawImageRect(img, _src, r, Paint()..filterQuality = FilterQuality.medium);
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
  'chess': [Color(0xFF3A3A42), Color(0xFF101014), Color(0xFFEDE6D6)], 'velvet': [Color(0xFF8A1030), Color(0xFF2A0410), C.gold],
  'desert': [Color(0xFFC98A4A), Color(0xFF5A3010), Color(0xFFFFE0A8)], 'carbon': [Color(0xFF2E333E), Color(0xFF0C0E13), C.red],
  'emerald': [Color(0xFF0E8A5A), Color(0xFF02301E), Color(0xFF6BFFB8)], 'jungle': [Color(0xFF1E6A3A), Color(0xFF05200F), Color(0xFF8BE05A)],
  'ocean': [Color(0xFF1A6A9C), Color(0xFF051A33), Color(0xFF7FE6FF)], 'ice': [Color(0xFF7FB8E0), Color(0xFF1A3A66), Colors.white],
  'sakura': [Color(0xFF8A3A5A), Color(0xFF2A0A1E), Color(0xFFFFC2D6)], 'midnight': [Color(0xFF1A2050), Color(0xFF04050F), Color(0xFFBFD0FF)],
  'aurora': [Color(0xFF0B3A4A), Color(0xFF030812), Color(0xFF5CFFC8)], 'gold': [Color(0xFFB8862A), Color(0xFF4A2E05), Color(0xFFFFE9A8)],
};

Color tableAccent(String id) => (_tables[id] ?? _tables['casino']!)[2];

void paintTable(Canvas c, Size s, String id) {
  final t = _tables[id] ?? _tables['casino']!, k = t[2], r = Offset.zero & s, rng = Random(id.hashCode & 0xffff);
  final m = max(s.width, s.height), o = Offset(s.width / 2, s.height * .42);
  // Tapis éclairé par une lampe au-dessus de la pile.
  c.drawRect(
    r,
    Paint()..shader = RadialGradient(center: const Alignment(0, -.16), radius: 1.05, colors: [shade(t[0], .12), t[0], Color.lerp(t[0], t[1], .7)!, t[1]], stops: const [0, .3, .72, 1]).createShader(r),
  );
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
    case 'chess':
      final q = m / 9;
      for (var y = 0; y * q < s.height; y++) {
        for (var x = 0; x * q < s.width; x++) {
          if ((x + y).isEven) c.drawRect(Rect.fromLTWH(x * q, y * q, q, q), fill(k.withValues(alpha: .05)));
        }
      }
    case 'desert':
      for (var i = 0; i < 14; i++) {
        final y = s.height * i / 12 + rng.nextDouble() * 20;
        c.drawPath(
          Path()
            ..moveTo(0, y)
            ..cubicTo(s.width * .3, y - 40, s.width * .6, y + 40, s.width, y - 10),
          line(k.withValues(alpha: .1), 6),
        );
      }
    case 'carbon':
      for (var y = 0; y * 14.0 < s.height; y++) {
        for (var x = 0; x * 14.0 < s.width; x++) {
          c.drawRect(Rect.fromLTWH(x * 14.0, y * 14.0, 13, 6), fill((x + y).isEven ? const Color(0x14FFFFFF) : const Color(0x26000000)));
        }
      }
    case 'jungle' || 'sakura':
      final leaf = id == 'jungle';
      for (var i = 0; i < 70; i++) {
        final p = Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), z = (leaf ? 26 : 9) + rng.nextDouble() * 20;
        c
          ..save()
          ..translate(p.dx, p.dy)
          ..rotate(rng.nextDouble() * pi * 2)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: z * (leaf ? .45 : .8), height: z), fill(k.withValues(alpha: .06 + rng.nextDouble() * .08)))
          ..restore();
      }
    case 'ocean':
      for (var i = 0; i * 34.0 < s.height + 34; i++) {
        final p = Path()..moveTo(0, i * 34.0);
        for (var x = 0.0; x <= s.width + 20; x += 20) {
          p.lineTo(x, i * 34.0 + sin(x / 50 + i) * 8);
        }
        c.drawPath(p, line(k.withValues(alpha: .07 + (i % 3) * .03), 2));
      }
    case 'ice':
      for (var i = 0; i < 40; i++) {
        final o = Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), z = m * (.04 + rng.nextDouble() * .1);
        c.drawPath(Path()..addPolygon([o, o + Offset(z, z * .3), o + Offset(z * .4, z * 1.2)], true), fill(Colors.white.withValues(alpha: .04 + rng.nextDouble() * .1)));
      }
    case 'midnight':
      for (var i = 0; i < 160; i++) {
        c.drawCircle(Offset(rng.nextDouble() * s.width, rng.nextDouble() * s.height), .4 + rng.nextDouble() * 1.3, fill(Colors.white.withValues(alpha: .2 + rng.nextDouble() * .6)));
      }
      final q = Rect.fromCircle(center: Offset(s.width * .82, s.height * .16), radius: m * .3);
      c.drawOval(q, Paint()..shader = RadialGradient(colors: [k.withValues(alpha: .25), k.withValues(alpha: 0)]).createShader(q));
    case 'aurora':
      for (var j = 0; j < 4; j++) {
        final y0 = s.height * (.15 + j * .2), p = Path()..moveTo(-20, y0);
        for (var x = 0.0; x <= s.width + 40; x += 30) {
          p.lineTo(x, y0 + sin(x / 120 + j * 1.7) * s.height * .06);
        }
        c.drawPath(
          p,
          line(const [Color(0xFF5CFFC8), Color(0xFF7A5CFF), Color(0xFF3AD0FF), Color(0xFFB05CFF)][j].withValues(alpha: .14), m * .07)..maskFilter = MaskFilter.blur(BlurStyle.normal, m * .02),
        );
      }
    case 'gold':
      for (var i = 0; i < 48; i += 2) {
        final a = i * pi / 24, e = (i + 1) * pi / 24;
        c.drawPath(Path()..addPolygon([o, o + Offset(cos(a), sin(a)) * m, o + Offset(cos(e), sin(e)) * m], true), fill(k.withValues(alpha: .06)));
      }
    case 'royal' || 'custom' || 'velvet' || 'emerald':
      for (var y = 0; y * 46.0 < s.height + 46; y++) {
        for (var x = 0; x * 52.0 < s.width + 52; x++) {
          final p = Offset(x * 52.0 + (y.isOdd ? 26 : 0), y * 46.0);
          if (id != 'custom') {
            c.drawPath(Path()..addPolygon([p + const Offset(0, -14), p + const Offset(11, 0), p + const Offset(0, 14), p + const Offset(-11, 0)], true), fill(k.withValues(alpha: .07)));
          } else {
            paintSuit(c, Rect.fromCenter(center: p, width: 20, height: 20), Suit.values[(x + y) % 4], color: Colors.white.withValues(alpha: .06), detail: false);
          }
        }
      }
  }
  if (!const {'wood', 'marble', 'gold', 'ice'}.contains(id)) _tile(c, r, 'felt');
  c.drawRect(
    r,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -.16),
        radius: 1.15,
        colors: [Color(0x1FFFF1CC), Color(0x00FFF1CC), Color(0x00000000), Color(0x8C000000)],
        stops: [0, .42, .6, 1],
      ).createShader(r),
  );
  _rail(c, r, id);
}

/// Épaisseur du cadre de la table.
double railOf(Size s) => (s.shortestSide * .028).clamp(8.0, 22.0);

final Map<String, ui.Image> _tiles = {};

/// Fibres du feutre ou veines du bois, en motif répété.
void _tile(Canvas c, Rect r, String kind, {double scale = .5}) {
  final img = _tiles[kind] ??= rasterize(const Size(256, 256), (k) {
    final rng = Random(7);
    if (kind == 'felt') {
      for (var i = 0; i < 5200; i++) {
        final o = Offset(rng.nextDouble() * 256, rng.nextDouble() * 256), a = rng.nextDouble() * pi * 2, l = 2 + rng.nextDouble() * 7;
        k.drawLine(o, o + Offset(cos(a), sin(a)) * l, line((i.isEven ? Colors.white : Colors.black).withValues(alpha: .03 + rng.nextDouble() * .07), 1));
      }
    } else {
      for (var i = 0; i < 120; i++) {
        final y = rng.nextDouble() * 256, d = rng.nextDouble() * 5 - 2.5;
        k.drawPath(
          Path()
            ..moveTo(0, y)
            ..cubicTo(80, y + d, 170, y - d, 256, y),
          line((i % 3 == 0 ? Colors.white : Colors.black).withValues(alpha: .04 + rng.nextDouble() * .12), .6 + rng.nextDouble() * 2.2),
        );
      }
    }
  });
  final m = Float64List(16)
    ..[0] = scale
    ..[5] = scale
    ..[10] = 1
    ..[15] = 1;
  c.drawRect(r, Paint()..shader = ui.ImageShader(img, TileMode.repeated, TileMode.repeated, m));
}

const Map<String, List<Color>> _rails = {
  'casino': [Color(0xFF8A4B23), Color(0xFF3B1A0B), C.gold], 'dark': [Color(0xFF3B3F4E), Color(0xFF12141B), Color(0xFF9AA3BC)], //
  'wood': [Color(0xFF5A2F17), Color(0xFF220F06), C.gold], 'neon': [Color(0xFF2B1B57), Color(0xFF0B0620), Color(0xFF32F5FF)],
  'marble': [Color(0xFF3A2A22), Color(0xFF150E0B), C.gold], 'royal': [Color(0xFF6A3417), Color(0xFF260F06), C.gold],
  'future': [Color(0xFF24405F), Color(0xFF081322), Color(0xFF49C6FF)], 'volcano': [Color(0xFF3A2521), Color(0xFF120908), Color(0xFFFF6A1F)],
  'galaxy': [Color(0xFF2E2157), Color(0xFF0C0820), Color(0xFFFF8BE0)], 'custom': [Color(0xFF4A2330), Color(0xFF180B12), C.gold],
  'chess': [Color(0xFF2A2A30), Color(0xFF0A0A0C), Color(0xFFEDE6D6)], 'velvet': [Color(0xFF4A1020), Color(0xFF180408), C.gold],
  'desert': [Color(0xFF6A3A18), Color(0xFF2A1406), Color(0xFFFFE0A8)], 'carbon': [Color(0xFF2A2E36), Color(0xFF0A0C10), C.red],
  'emerald': [Color(0xFF2A2A2A), Color(0xFF0A0A0A), C.gold], 'jungle': [Color(0xFF4A2E14), Color(0xFF1A0F05), Color(0xFF8BE05A)],
  'ocean': [Color(0xFF1E3A5A), Color(0xFF08121E), Color(0xFF7FE6FF)], 'ice': [Color(0xFF8FB0D0), Color(0xFF2A4060), Colors.white],
  'sakura': [Color(0xFF3A1A2A), Color(0xFF140810), Color(0xFFFFC2D6)], 'midnight': [Color(0xFF1E2040), Color(0xFF080914), Color(0xFFBFD0FF)],
  'aurora': [Color(0xFF16303A), Color(0xFF060E14), Color(0xFF5CFFC8)], 'gold': [Color(0xFF3A2A10), Color(0xFF140C02), Color(0xFFFFE9A8)],
};

/// Cadre de table : bois verni, filet de métal et ombre portée sur le tapis.
void _rail(Canvas c, Rect r, String id) {
  final k = _rails[id] ?? _rails['casino']!, w = railOf(r.size), inner = RRect.fromRectXY(r.deflate(w), w * 2.2, w * 2.2);
  final frame = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(r)
    ..addRRect(inner);
  c
    ..save()
    ..clipRRect(inner)
    ..drawRRect(
      inner.inflate(w * .6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 1.6
        ..color = const Color(0xB0000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .7),
    )
    ..restore()
    ..save()
    ..clipPath(frame)
    ..drawRect(
      r,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [shade(k[0], .18), k[0], k[1], k[0], k[1]], stops: const [0, .2, .5, .8, 1]).createShader(r),
    );
  _tile(c, r, 'wood', scale: .8);
  c
    ..restore()
    ..drawRRect(inner.inflate(w * .42), line(Colors.white.withValues(alpha: .12), w * .16))
    ..drawRRect(inner, line(shade(k[2], -.35), w * .2))
    ..drawRRect(inner.shift(Offset(0, -w * .05)), line(k[2].withValues(alpha: .85), w * .09));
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
