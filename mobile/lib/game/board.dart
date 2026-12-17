/// Plateau des Petits chevaux : dessin du plateau, position des chevaux et dé.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../ui/art.dart';
import '../ui/deck.dart';
import '../ui/labels.dart';
import 'geo.dart';

/// Couleur des chevaux d'un joueur : celle de son coin.
Color horseColor(int seat, int players) => quinzeColors[horseCorner(seat, players)];

/// Tour de quart de plateau, dans le sens des aiguilles d'une montre.
(double, double) _rot((double, double) p, int k) {
  var (x, y) = p;
  for (var i = 0; i < k % 4; i++) {
    (x, y) = (14 - y, x);
  }
  return (x, y);
}

/// Les 14 cases du premier quart, en coordonnées de case (0 à 14).
const List<(double, double)> _quarter = [
  (8, 0), (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 6), //
  (9, 6), (10, 6), (11, 6), (12, 6), (13, 6), (14, 6), (14, 7),
];

(double, double) _loop(int i) => _rot(_quarter[i % 14], i ~/ 14);

/// Case d'un cheval, avant la rotation qui met le joueur en bas à gauche.
(double, double) _cell(int seat, int players, int horse, int step) {
  final c = horseCorner(seat, players);
  if (step == 0) return _rot((11.5 + (horse.isEven ? -2.2 : 2.2), 2.5 + (horse < 2 ? -2.2 : 2.2)), c);
  if (step <= horseLoop) return _loop(horseSquare(seat, players, step));
  // L'escalier puis le centre, sur le bras qui mène à son départ.
  final k = step - horseLoop;
  return _rot((7, k == 6 ? 6.35 : k.toDouble()), c);
}

/// Centre d'un cheval à l'écran.
Offset horseAt(TableGeo g, int seat, int horse, int step) {
  final r = (2 - (g.me < 0 ? 2 : horseCorner(g.me, g.seats))) % 4;
  var (x, y) = _rot(_cell(seat, g.seats, horse, step), r);
  if (step == horseHome) {
    // Au centre, les chevaux arrivés se rangent côte à côte.
    final d = (horse - 1.5) * .42;
    if ((horseCorner(seat, g.seats) + r).isEven) {
      x += d;
    } else {
      y += d;
    }
  }
  final u = g.board.width / 15;
  return g.board.topLeft + Offset((x + .5) * u, (y + .5) * u);
}

final Map<String, ui.Image> _boards = {};

/// Le plateau, peint une fois par taille et par orientation.
class BoardView extends StatelessWidget {
  const BoardView(this.g, {super.key});
  final TableGeo g;
  @override
  Widget build(BuildContext context) {
    final r = (2 - (g.me < 0 ? 2 : horseCorner(g.me, g.seats))) % 4, px = (g.board.width * MediaQuery.devicePixelRatioOf(context)).clamp(300.0, 1600.0).roundToDouble();
    final img = _boards['$px$r${g.seats}${app.settings.lang}'] ??= rasterize(Size.square(px), (c) {
      c
        ..scale(px / 15)
        ..translate(7.5, 7.5)
        ..rotate(r * pi / 2)
        ..translate(-7.5, -7.5);
      _upright = -r * pi / 2;
      _paintBoard(c, g.seats);
    });
    return RawImage(image: img, fit: BoxFit.fill, filterQuality: FilterQuality.medium);
  }
}

void _paintBoard(Canvas c, int players) {
  const all = Rect.fromLTWH(0, 0, 15, 15);
  final face = RRect.fromRectXY(all.deflate(.32), .3, .3);
  c
    ..drawRRect(RRect.fromRectXY(all, .55, .55), grad(all, const [Color(0xFF7A4423), Color(0xFF4A2412), Color(0xFF8B5129), Color(0xFF3B1B0C)]))
    ..drawRRect(RRect.fromRectXY(all.deflate(.12), .45, .45), line(const Color(0x40FFFFFF), .04))
    ..drawRRect(face.inflate(.05), fill(const Color(0xFF2A1408)))
    ..drawRRect(face, Paint()..shader = const RadialGradient(colors: [Color(0xFFFFFBEE), Color(0xFFF5ECD6), Color(0xFFE6D8B8)], stops: [0, .6, 1]).createShader(all))
    ..drawRRect(face.deflate(.12), line(const Color(0xFFB58A3C), .05));
  final used = {for (var i = 0; i < players; i++) horseCorner(i, players)};
  for (var k = 0; k < 4; k++) {
    final col = quinzeColors[k], on = used.contains(k);
    final (sx, sy) = _rot((9, 0), k);
    final (ex, ey) = _rot((14, 5), k);
    final st = Rect.fromLTRB(min(sx, ex) + .1, min(sy, ey) + .1, max(sx, ex) + .9, max(sy, ey) + .9).deflate(.25);
    final box = RRect.fromRectXY(st, .5, .5);
    c
      ..drawRRect(box.shift(const Offset(.05, .1)), fill(const Color(0x33000000)))
      ..drawRRect(box, grad(st, on ? [shade(col, .25), col, shade(col, -.35)] : [const Color(0xFFD8CCB0), const Color(0xFFC4B694)]))
      ..drawRRect(box.deflate(.18), line(Colors.white.withValues(alpha: .55), .06))
      ..drawCircle(st.center, st.width * .3, fill(Colors.white.withValues(alpha: .14)));
    paintHorse(c, Rect.fromCenter(center: st.center, width: st.width * .5, height: st.width * .5), on ? shade(col, -.25) : const Color(0xFFB0A280));
    for (var h = 0; h < 4; h++) {
      final (x, y) = _rot((11.5 + (h.isEven ? -2.2 : 2.2), 2.5 + (h < 2 ? -2.2 : 2.2)), k);
      final o = Offset(x + .5, y + .5);
      c
        ..drawCircle(o, .52, fill(shade(on ? col : const Color(0xFFC4B694), -.4)))
        ..drawCircle(o, .44, fill(Colors.white.withValues(alpha: .9)))
        ..drawCircle(o, .44, line(shade(on ? col : const Color(0xFFC4B694), -.2), .07));
    }
    // L'escalier : six marches numérotées jusqu'au centre.
    for (var s = 1; s <= 5; s++) {
      final (x, y) = _rot((7, s.toDouble()), k);
      final r = Rect.fromLTWH(x + .08, y + .08, .84, .84);
      c
        ..drawRRect(RRect.fromRectXY(r, .14, .14), grad(r, [shade(col, .2), shade(col, -.15)]))
        ..drawRRect(RRect.fromRectXY(r, .14, .14), line(shade(col, -.45), .04));
      _num(c, '$s', Offset(x + .5, y + .52), .5, Colors.white);
    }
  }
  // Le centre.
  const mid = Offset(7.5, 7.5);
  for (var k = 0; k < 4; k++) {
    c
      ..save()
      ..translate(mid.dx, mid.dy)
      ..rotate(k * pi / 2)
      ..drawPath(
        Path()..addPolygon(const [Offset(-1.5, -1.5), Offset(1.5, -1.5), Offset(0, 0)], true),
        grad(const Rect.fromLTWH(-1.5, -1.5, 3, 1.5), [shade(quinzeColors[k], .15), shade(quinzeColors[k], -.3)], a: Alignment.topCenter, b: Alignment.bottomCenter),
      )
      ..restore();
  }
  c
    ..drawRect(Rect.fromCenter(center: mid, width: 3, height: 3), line(const Color(0xFF5A3A12), .06))
    ..drawCircle(mid, .62, grad(Rect.fromCircle(center: mid, radius: .62), const [Color(0xFFFFF1C9), C.gold, Color(0xFFA86A14)]))
    ..drawCircle(mid, .62, line(const Color(0xFF5A3A12), .06));
  // Le parcours : 56 cases, le départ de chaque coin à sa couleur.
  for (var i = 0; i < horseLoop; i++) {
    final (x, y) = _loop(i);
    final o = Offset(x + .5, y + .5), start = i % 14 == 0, k = quinzeColors[i ~/ 14];
    c
      ..drawCircle(o + const Offset(.03, .07), .4, fill(const Color(0x40000000)))
      ..drawCircle(o, .4, start ? grad(Rect.fromCircle(center: o, radius: .4), [shade(k, .3), shade(k, -.2)]) : fill(const Color(0xFFFFFDF6)))
      ..drawCircle(o, .4, line(start ? shade(k, -.5) : const Color(0xFF8E7A55), .05));
    if (start) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(i ~/ 14 * pi / 2 + pi / 2)
        ..drawPath(Path()..addPolygon(const [Offset(-.18, -.16), Offset(.2, 0), Offset(-.18, .16)], true), fill(Colors.white))
        ..restore();
    }
  }
}

/// Rotation qui garde les chiffres droits quand le plateau est tourné vers le joueur.
double _upright = 0;

void _num(Canvas c, String t, Offset o, double size, Color k) {
  final p = TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(fontFamily: 'Lilita', fontSize: size, height: 1, color: k),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(_upright);
  p.paint(c, Offset(-p.width / 2, -p.height / 2));
  c.restore();
}

/// Dé qui roule puis se pose.
class DieView extends StatelessWidget {
  const DieView({super.key, required this.face, required this.rolls, required this.size, this.glow = false, this.onTap});
  final int face, rolls;
  final double size;
  final bool glow;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: TweenAnimationBuilder<double>(
      key: ValueKey(rolls),
      tween: Tween(begin: rolls == 0 || app.settings.reduceMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 620),
      builder: (_, t, _) {
        final rolling = t < .78, f = rolling ? 1 + ((t * 23).floor() * 7 + rolls) % 6 : face;
        return Transform.translate(
          offset: Offset(0, -sin(t * pi) * size * .55),
          child: Transform.rotate(
            angle: (1 - Curves.easeOutCubic.transform(t)) * 4 * pi,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * .22),
                boxShadow: [if (glow) BoxShadow(color: C.gold.withValues(alpha: .8), blurRadius: 22, spreadRadius: 2)],
              ),
              child: PaintBox(size, (c, r) => paintDie(c, r, f), id: 'die$f'),
            ),
          ),
        );
      },
    ),
  );
}
