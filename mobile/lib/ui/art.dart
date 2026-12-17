/// Dessins vectoriels originaux : symboles, pouvoirs, titres, avatars, logo.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

abstract final class C {
  static const bg = Color(0xFF080B14);
  static const bg2 = Color(0xFF101625);
  static const panel = Color(0xFF182036);
  static const panel2 = Color(0xFF222C49);
  static const blue = Color(0xFF3478FF);
  static const violet = Color(0xFF8B5CFF);
  static const red = Color(0xFFFF365E);
  static const gold = Color(0xFFFFC857);
  static const green = Color(0xFF18C77A);
  static const white = Color(0xFFFFFFFF);
  static const grey = Color(0xFFA9B2C7);
}

Color shade(Color c, double f) => f >= 0 ? Color.lerp(c, Colors.white, f)! : Color.lerp(c, const Color(0xFF05070E), -f)!;

/// Lit un tracé SVG absolu (M, L, C, Q, Z) dans un carré de 100 unités.
Path svg(String d) {
  final p = Path(), it = RegExp(r'[MLCQZ]|-?\d+(?:\.\d+)?').allMatches(d).map((m) => m[0]!).toList();
  var i = 0, cmd = 'M';
  double n() => double.parse(it[i++]);
  while (i < it.length) {
    if (RegExp('[A-Z]').hasMatch(it[i])) cmd = it[i++];
    switch (cmd) {
      case 'M':
        p.moveTo(n(), n());
        cmd = 'L';
      case 'L':
        p.lineTo(n(), n());
      case 'C':
        p.cubicTo(n(), n(), n(), n(), n(), n());
      case 'Q':
        p.quadraticBezierTo(n(), n(), n(), n());
      case 'Z':
        p.close();
    }
  }
  return p;
}

Paint fill(Color c) => Paint()..color = c;
Paint line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Paint grad(Rect r, List<Color> c, {Alignment a = Alignment.topLeft, Alignment b = Alignment.bottomRight}) => Paint()..shader = LinearGradient(begin: a, end: b, colors: c).createShader(r);

const Rect unit = Rect.fromLTWH(0, 0, 100, 100);

/// Dessine dans le repère 0..100 ajusté à [r].
void inBox(Canvas c, Rect r, void Function() f) {
  c.save();
  c.translate(r.left, r.top);
  c.scale(r.width / 100, r.height / 100);
  f();
  c.restore();
}

class PaintBox extends StatelessWidget {
  const PaintBox(this.size, this.paint, {super.key, this.id = ''});
  final double size;
  final String id;
  final void Function(Canvas c, Rect r) paint;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.square(size), painter: _P(id, paint)),
  );
}

/// Logo Google officiel, en quatre couleurs (carré de 48 unités ramené à 100).
void googleMark(Canvas c, Rect r) {
  c.save();
  c.translate(r.left, r.top);
  c.scale(r.width / 48);
  for (final (color, d) in const [
    (
      0xFFFFC107,
      'M43.6 20.5 L42 20.5 L42 20 L24 20 L24 28 L35.3 28 C33.7 32.7 29.2 36 24 36 C17.4 36 12 30.6 12 24 C12 17.4 17.4 12 24 12 C27.1 12 29.8 13.2 31.9 15.1 L37.6 9.4 C34 6.1 29.3 4 24 4 C12.9 4 4 12.9 4 24 C4 35.1 12.9 44 24 44 C35.1 44 44 35.1 44 24 C44 22.7 43.9 21.6 43.6 20.5 Z',
    ),
    (0xFFFF3D00, 'M6.3 14.7 L12.9 19.5 C14.7 15.1 19 12 24 12 C27.1 12 29.8 13.2 31.9 15.1 L37.6 9.4 C34 6.1 29.3 4 24 4 C16.3 4 9.7 8.3 6.3 14.7 Z'),
    (0xFF4CAF50, 'M24 44 C29.2 44 33.9 42 37.4 38.8 L31.2 33.6 C29.2 35.1 26.7 36 24 36 C18.8 36 14.4 32.7 12.7 28 L6.2 33 C9.5 39.6 16.2 44 24 44 Z'),
    (0xFF1976D2, 'M43.6 20.5 L42 20.5 L42 20 L24 20 L24 28 L35.3 28 C34.5 30.2 33.1 32.2 31.2 33.6 L37.4 38.8 C37 39.2 44 34 44 24 C44 22.7 43.9 21.6 43.6 20.5 Z'),
  ]) {
    c.drawPath(svg(d), Paint()..color = Color(color));
  }
  c.restore();
}

class _P extends CustomPainter {
  _P(this.id, this.f);
  final String id;
  final void Function(Canvas, Rect) f;
  @override
  void paint(Canvas canvas, Size size) => f(canvas, Offset.zero & size);
  @override
  bool shouldRepaint(_P o) => o.id != id || id.isEmpty;
}

// ------------------------------------------------------------------ Couleurs

Color suitColor(Suit s) => const [C.red, C.blue, C.green, Color(0xFFFFB020)][s.index];

final List<Path> _suits = [
  svg('M50 3 C57 22 83 38 83 64 C83 84 68 97 50 97 C32 97 17 84 17 64 C17 50 25 42 31 31 C34 41 38 46 44 48 C41 32 42 18 50 3 Z'),
  svg('M50 2 L84 31 L84 69 L50 98 L16 69 L16 31 Z'),
  svg('M92 8 C98 58 74 92 34 87 C27 86 21 89 16 96 L8 90 C14 80 10 68 13 53 C19 24 50 9 92 8 Z'),
  svg('M60 1 L14 57 L43 57 L33 99 L86 37 L55 37 Z'),
];

/// Flamme, cristal, feuille, éclair : quatre silhouettes distinctes sans la couleur.
void paintSuit(Canvas c, Rect r, Suit s, {Color color = Colors.white, bool detail = true}) => inBox(c, r, () {
  c.drawPath(_suits[s.index], fill(color));
  if (!detail) return;
  final d = Colors.black.withValues(alpha: 0.16), l = Colors.white.withValues(alpha: 0.45);
  switch (s) {
    case Suit.red:
      c.drawPath(svg('M50 55 C56 64 66 68 66 79 C66 89 59 94 50 94 C41 94 34 89 34 79 C34 70 44 66 50 55 Z'), fill(d));
    case Suit.blue:
      c.drawPath(svg('M50 2 L84 31 L60 38 Z M84 31 L84 69 L60 62 L60 38 Z M84 69 L50 98 L60 62 Z'), fill(d));
      c.drawPath(svg('M50 2 L16 31 L40 38 Z'), fill(l));
    case Suit.green:
      c.drawPath(svg('M14 92 C30 62 50 44 78 24 M36 64 L34 44 M36 64 L58 66 M54 46 L54 29 M54 46 L73 47'), line(d, 5));
    case Suit.yellow:
      c.drawPath(svg('M60 1 L14 57 L30 57 L58 18 Z'), fill(l));
  }
});

// ------------------------------------------------------------------ Pouvoirs

Color powerColor(Power p) => const [
  Color(0xFFFF4B33), Color(0xFF14C8C8), Color(0xFFB05CFF), Color(0xFF7F90B8), //
  C.gold, Color(0xFF4C9BFF), Color(0xFFF03CC8), Color(0xFF62D84E),
][p.index];

void _arrow(Canvas c, Offset at, double angle, double s, Paint p) {
  c
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(angle)
    ..drawPath(Path()..addPolygon([Offset(s, 0), Offset(-s * .6, -s * .9), Offset(-s * .6, s * .9)], true), p)
    ..restore();
}

void paintVortex(Canvas c, Rect r, {List<Color> colors = const [C.red, C.violet, C.blue], double turn = 0}) => inBox(c, r, () {
  // Trois lames en spirale, effilées aux deux bouts.
  Path blade(double base, double from, double to) {
    final outer = <Offset>[], inner = <Offset>[];
    for (var i = 0; i <= 32; i++) {
      final k = i / 32, a = base + k * 3.6, rad = 43 - 36 * pow(k, .9);
      final w = (15 - 7 * k) * pow(sin(pi * pow(k, .62)), .8);
      Offset at(double t) => Offset(50 + cos(a) * (rad + w * t), 50 + sin(a) * (rad + w * t));
      outer.add(at(to));
      inner.add(at(from));
    }
    return Path()..addPolygon([...outer, ...inner.reversed], true);
  }

  for (var arm = 0; arm < 3; arm++) {
    final base = arm * 2 * pi / 3 + turn, k = colors[arm % colors.length];
    c
      ..drawPath(blade(base, -.55, .55), fill(k))
      ..drawPath(blade(base, -.55, -.1), fill(shade(k, -.28)))
      ..drawPath(blade(base, .3, .5), fill(Colors.white.withValues(alpha: .55)));
  }
});

final Path _crown = svg('M6 28 L29 50 L50 12 L71 50 L94 28 L84 78 L16 78 Z');
final Path _shield = svg('M50 3 L90 17 C92 56 78 83 50 98 C22 83 8 56 10 17 Z');

void paintPower(Canvas c, Rect r, Power p, {Color? color, int amount = 3}) => inBox(c, r, () {
  final k = color ?? powerColor(p), hi = shade(k, .45), lo = shade(k, -.35);
  final g = grad(unit, [hi, k, lo]);
  switch (p) {
    case Power.attack:
      for (final s in [-1, 1]) {
        c
          ..save()
          ..translate(50, 50)
          ..rotate(s * pi / 4)
          ..translate(-50, -50)
          ..drawPath(svg('M50 -8 L59 8 L59 66 L76 66 L76 76 L57 76 L57 96 C57 104 43 104 43 96 L43 76 L24 76 L24 66 L41 66 L41 8 Z'), g)
          ..drawPath(svg('M50 -8 L59 8 L59 66 L50 66 Z'), fill(Colors.black.withValues(alpha: .18)))
          ..restore();
      }
    case Power.swap:
      for (final s in [0, 1]) {
        c
          ..save()
          ..translate(50, 50)
          ..rotate(s * pi)
          ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(-40, -40, 34, 48), 6, 6), s == 0 ? g : grad(unit, [Colors.white, hi]))
          ..drawPath(Path()..addArc(const Rect.fromLTWH(-32, -46, 70, 70), -1.75, 1.6), line(Colors.white, 7));
        _arrow(c, const Offset(38, -8), 1.5, 13, fill(Colors.white));
        c.restore();
      }
    case Power.reverse:
      for (final s in [0, 1]) {
        c
          ..save()
          ..translate(50, 50)
          ..rotate(s * pi);
        c.drawArc(const Rect.fromLTWH(-36, -36, 72, 72), -2.9, 2.2, false, line(s == 0 ? hi : k, 15)..strokeCap = StrokeCap.butt);
        _arrow(c, Offset(36 * cos(-.5), 36 * sin(-.5)), 1.15, 20, fill(s == 0 ? hi : k));
        c.restore();
      }
    case Power.block:
      c
        ..drawArc(const Rect.fromLTWH(27, 6, 46, 60), pi, pi, false, line(hi, 12)..strokeCap = StrokeCap.butt)
        ..drawRect(const Rect.fromLTWH(21, 35, 12, 12), fill(hi))
        ..drawRect(const Rect.fromLTWH(67, 35, 12, 12), fill(hi))
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(13, 43, 74, 53), 11, 11), g)
        ..drawCircle(const Offset(50, 64), 8, fill(C.bg))
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(46, 64, 8, 20), 3, 3), fill(C.bg));
    case Power.domination:
      c
        ..drawPath(_crown, g)
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(16, 82, 68, 11), 4, 4), g);
      for (final o in const [Offset(6, 25), Offset(50, 9), Offset(94, 25)]) {
        c.drawCircle(o, 7, fill(hi));
      }
      c.drawPath(svg('M50 46 L60 60 L50 74 L40 60 Z'), fill(C.red));
    case Power.shield:
      c
        ..drawPath(_shield, g)
        ..drawPath(svg('M50 14 L80 25 C81 54 71 75 50 87 Z'), fill(Colors.black.withValues(alpha: .2)))
        ..drawPath(svg('M50 14 L80 25 C81 54 71 75 50 87 C29 75 19 54 20 25 Z'), line(Colors.white.withValues(alpha: .75), 4));
    case Power.chaos:
      paintVortex(c, unit, colors: [hi, k, C.violet]);
    case Power.steal:
      final m = svg('M3 33 C24 22 40 30 50 39 C60 30 76 22 97 33 C100 62 84 80 68 76 C58 73 55 63 50 63 C45 63 42 73 32 76 C16 80 0 62 3 33 Z');
      final eyes = svg('M17 46 C27 38 39 45 41 55 C31 62 19 58 17 46 Z M83 46 C73 38 61 45 59 55 C69 62 81 58 83 46 Z');
      c
        ..drawPath(Path.combine(PathOperation.difference, m, eyes), g)
        ..drawPath(svg('M8 36 C24 28 38 33 48 42'), line(Colors.white.withValues(alpha: .6), 3.5));
  }
});

// ------------------------------------------------------------------ Titres de la hiérarchie

const List<Color> titleColors = [
  C.gold, Color(0xFFFF9D3C), C.violet, C.blue, C.green, Color(0xFF7F90B8), Color(0xFFF03CC8), Color(0xFF6A5563), //
];

void paintTitle(Canvas c, Rect r, int i) => inBox(c, r, () {
  final k = titleColors[i.clamp(0, 7)], g = grad(unit, [shade(k, .5), k, shade(k, -.3)]);
  void dots(List<Offset> l, double s, [Color? x]) {
    for (final o in l) {
      c.drawCircle(o, s, fill(x ?? shade(k, .6)));
    }
  }

  switch (i) {
    case 0:
      c
        ..drawPath(_crown, g)
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(14, 81, 72, 13), 4, 4), g)
        ..drawPath(svg('M50 40 L55 53 L69 54 L58 62 L62 76 L50 68 L38 76 L42 62 L31 54 L45 53 Z'), fill(C.red));
      dots(const [Offset(6, 25), Offset(50, 9), Offset(94, 25)], 7);
    case 1:
      c
        ..drawPath(svg('M10 34 L32 54 L50 24 L68 54 L90 34 L82 84 L18 84 Z'), g)
        ..drawRect(const Rect.fromLTWH(18, 72, 64, 5), fill(Colors.black.withValues(alpha: .25)));
      dots(const [Offset(10, 30), Offset(50, 19), Offset(90, 30)], 6);
    case 2:
      c.drawPath(svg('M14 46 L34 62 L50 40 L66 62 L86 46 L80 82 L20 82 Z'), g);
      dots(const [Offset(50, 34)], 8, C.gold);
    case 3:
      c
        ..drawPath(svg('M28 22 L72 22 L94 46 L50 92 L6 46 Z'), g)
        ..drawPath(svg('M28 22 L38 46 L50 92 L62 46 L72 22 M6 46 L94 46'), line(Colors.white.withValues(alpha: .6), 3));
    case 4:
      c
        ..drawCircle(const Offset(50, 32), 19, g)
        ..drawPath(svg('M14 92 C14 64 30 56 50 56 C70 56 86 64 86 92 Z'), g);
    case 5:
      c
        ..drawPath(svg('M14 70 C14 42 30 28 50 28 C70 28 86 42 86 70 Z'), g)
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(6, 74, 88, 10), 5, 5), g);
      dots(const [Offset(50, 22)], 7);
    case 6:
      c
        ..drawPath(svg('M50 82 C20 84 14 66 8 34 C26 30 38 40 50 62 C62 40 74 30 92 34 C86 66 80 84 50 82 Z'), g)
        ..drawPath(svg('M50 62 C44 40 46 24 50 10 C54 24 56 40 50 62 Z'), fill(C.gold));
      dots(const [Offset(8, 32), Offset(92, 32), Offset(50, 10)], 7, C.gold);
    default:
      c
        ..drawPath(svg('M12 40 L32 60 L42 34 L48 52 L42 66 L50 86 L22 86 Z'), g)
        ..drawPath(svg('M58 40 L70 64 L92 48 L80 92 L58 90 L52 70 L60 56 Z'), fill(shade(k, -.2)));
  }
});

List<String> titleNames(String lang) =>
    lang == 'en' ? const ['Emperor', 'King', 'Prince', 'Noble', 'Citizen', 'Servant', 'Jester', 'Fallen'] : const ['Empereur', 'Roi', 'Prince', 'Noble', 'Citoyen', 'Serviteur', 'Bouffon', 'Déchu'];

// ------------------------------------------------------------------ Divisions

const List<Color> divisionColors = [
  Color(0xFFC07A45), Color(0xFFBFC9DD), C.gold, Color(0xFF38D6C8), Color(0xFF5AA2FF), C.violet, C.red, Color(0xFFF03CC8), //
];

void paintDivision(Canvas c, Rect r, int i) => inBox(c, r, () {
  final k = divisionColors[i];
  if (i >= 5) {
    for (final s in [-1.0, 1.0]) {
      c
        ..save()
        ..translate(50, 50)
        ..scale(s, 1)
        ..drawPath(svg('M26 -14 L52 -34 L46 -14 L54 -8 L44 2 L48 10 L28 22 Z'), grad(unit, [shade(k, .4), shade(k, -.3)]))
        ..restore();
    }
  }
  final o = Path()..addPolygon([for (var a = 0; a < 6; a++) Offset(50 + 34 * sin(a * pi / 3), 50 - 42 * cos(a * pi / 3))], true);
  c
    ..drawPath(o, grad(unit, [shade(k, .5), k, shade(k, -.45)]))
    ..drawPath(o, line(Colors.white.withValues(alpha: .55), 3));
  if (i == 7) {
    paintVortex(c, const Rect.fromLTWH(28, 28, 44, 44), colors: [Colors.white, shade(k, .5), C.gold]);
    return;
  }
  final n = i % 4 + 1;
  for (var j = 0; j < n; j++) {
    final y = 50 + (j - (n - 1) / 2) * 13;
    c.drawPath(Path()..addPolygon([Offset(32, y + 4), Offset(50, y - 8), Offset(68, y + 4)], false), line(Colors.white, 6));
  }
});

List<String> divisionNames(String lang) => lang == 'en'
    ? const ['Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond', 'Master', 'Grandmaster', 'Legend']
    : const ['Bronze', 'Argent', 'Or', 'Platine', 'Diamant', 'Maître', 'Grand Maître', 'Légende'];

// ------------------------------------------------------------------ Avatars

const Map<String, List<Color>> _avBg = {
  'fox': [Color(0xFF2B4C9B), Color(0xFF14224A)], 'robot': [Color(0xFF7A3CFF), Color(0xFF2A1466)], //
  'cat': [Color(0xFFFF5D7E), Color(0xFF6B1238)], 'ghost': [Color(0xFF3A2D72), Color(0xFF130F30)],
  'owl': [Color(0xFF1E9C86), Color(0xFF0B3A3A)], 'alien': [Color(0xFF5B2BB5), Color(0xFF1C0E45)],
  'panda': [Color(0xFF34C77B), Color(0xFF0D4B35)], 'ninja': [Color(0xFFFF365E), Color(0xFF5C0E26)],
  'pirate': [Color(0xFF3478FF), Color(0xFF0F2A66)], 'wizard': [Color(0xFFFFB020), Color(0xFF7A3A00)],
  'skull': [Color(0xFF394566), Color(0xFF10162A)], 'dragon': [Color(0xFFFF7A2E), Color(0xFF6B1A0A)],
  'king': [Color(0xFF8B5CFF), Color(0xFF30156B)], 'phoenix': [Color(0xFF401A6B), Color(0xFF1A0830)],
};

void paintAvatar(Canvas c, Rect r, String id) => inBox(c, r, () {
  final bg = _avBg[id] ?? _avBg['fox']!;
  c
    ..save()
    ..clipPath(Path()..addOval(unit))
    ..drawRect(unit, Paint()..shader = RadialGradient(center: const Alignment(-.3, -.5), radius: 1.1, colors: bg).createShader(unit));
  void p(String d, Color k) => c.drawPath(svg(d), fill(k));
  void o(double x, double y, double s, Color k) => c.drawCircle(Offset(x, y), s, fill(k));
  void eyes(double y, double dx, double s, {Color w = Colors.white, Color i = const Color(0xFF12182B)}) {
    for (final q in [-1, 1]) {
      o(50 + q * dx, y, s, w);
      o(50 + q * dx + 1, y + 1, s * .55, i);
      o(50 + q * dx + 2.5, y - 1.5, s * .2, Colors.white);
    }
  }

  const ink = Color(0xFF12182B);
  switch (id) {
    case 'robot':
      c.drawLine(const Offset(50, 28), const Offset(50, 14), line(const Color(0xFFB9C4DE), 4));
      o(50, 13, 5, C.red);
      c
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(14, 46, 72, 18), 8, 8), fill(const Color(0xFF8391B5)))
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(21, 27, 58, 54), 14, 14), grad(unit, [const Color(0xFFF1F5FF), const Color(0xFFA3B0D0)]))
        ..drawRRect(RRect.fromRectXY(const Rect.fromLTWH(28, 38, 44, 20), 10, 10), fill(ink));
      o(40, 48, 5, const Color(0xFF4BE3FF));
      o(60, 48, 5, const Color(0xFF4BE3FF));
      c.drawLine(const Offset(39, 69), const Offset(61, 69), line(ink, 4));
    case 'cat':
      p('M18 18 L42 32 L20 54 Z M82 18 L58 32 L80 54 Z', const Color(0xFF2A2F48));
      p('M24 27 L36 34 L25 45 Z M76 27 L64 34 L75 45 Z', C.red);
      c.drawOval(const Rect.fromLTWH(17, 28, 66, 58), fill(const Color(0xFF2A2F48)));
      eyes(53, 15, 9, w: C.gold);
      p('M50 64 L45 60 L55 60 Z', const Color(0xFFFF8FA8));
      c.drawPath(svg('M50 64 C49 72 40 72 38 67 M50 64 C51 72 60 72 62 67 M12 60 L27 63 M12 70 L27 69 M88 60 L73 63 M88 70 L73 69'), line(Colors.white, 2.2));
    case 'ghost':
      p('M22 92 L22 46 C22 10 78 10 78 46 L78 92 L68 82 L59 92 L50 82 L41 92 L32 82 Z', const Color(0xFFEAF0FF));
      p('M62 22 C74 30 78 38 78 46 L78 92 L68 82 L62 88 Z', const Color(0xFFC2CDF0));
      o(40, 45, 7, ink);
      o(61, 45, 7, ink);
      c.drawOval(const Rect.fromLTWH(44, 57, 13, 16), fill(ink));
    case 'owl':
      p('M20 22 C32 24 40 26 50 32 C60 26 68 24 80 22 C86 50 84 92 50 92 C16 92 14 50 20 22 Z', const Color(0xFF8A5A3C));
      p('M50 52 C66 56 70 92 50 92 C30 92 34 56 50 52 Z', const Color(0xFFE8C79A));
      o(35, 46, 16, const Color(0xFFF6E3C5));
      o(65, 46, 16, const Color(0xFFF6E3C5));
      eyes(46, 15, 10, w: C.gold);
      p('M50 50 L57 58 L50 68 L43 58 Z', const Color(0xFFFF8A1F));
    case 'alien':
      c
        ..drawLine(const Offset(34, 30), const Offset(22, 12), line(const Color(0xFF6BE06A), 4))
        ..drawLine(const Offset(66, 30), const Offset(78, 12), line(const Color(0xFF6BE06A), 4));
      o(22, 12, 5, C.gold);
      o(78, 12, 5, C.gold);
      p('M50 20 C84 20 88 50 74 68 C64 82 56 90 50 90 C44 90 36 82 26 68 C12 50 16 20 50 20 Z', const Color(0xFF7CEB79));
      p('M22 44 C36 42 46 52 45 64 C32 66 23 58 22 44 Z M78 44 C64 42 54 52 55 64 C68 66 77 58 78 44 Z', ink);
      o(32, 52, 3, Colors.white);
      o(64, 52, 3, Colors.white);
      c.drawPath(svg('M43 77 C47 80 53 80 57 77'), line(ink, 3));
    case 'panda':
      o(23, 28, 13, ink);
      o(77, 28, 13, ink);
      c.drawOval(const Rect.fromLTWH(16, 22, 68, 64), fill(const Color(0xFFF7F9FF)));
      p('M28 46 C30 34 46 38 44 52 C42 64 26 62 28 46 Z M72 46 C70 34 54 38 56 52 C58 64 74 62 72 46 Z', ink);
      o(37, 49, 4.5, Colors.white);
      o(63, 49, 4.5, Colors.white);
      c
        ..drawOval(const Rect.fromLTWH(44, 60, 12, 8), fill(ink))
        ..drawPath(svg('M50 68 C49 74 43 75 40 72 M50 68 C51 74 57 75 60 72'), line(ink, 2.6));
    case 'ninja':
      p('M72 34 L96 22 L90 36 L98 46 L76 42 Z', C.gold);
      c.drawOval(const Rect.fromLTWH(18, 16, 64, 72), fill(const Color(0xFF1B2238)));
      c.drawRRect(RRect.fromRectXY(const Rect.fromLTWH(23, 40, 54, 20), 10, 10), fill(const Color(0xFFF2C49B)));
      p('M18 30 C36 24 64 24 82 30 L82 39 C64 34 36 34 18 39 Z', C.gold);
      eyes(50, 13, 5.5);
      c.drawPath(svg('M29 42 L44 47 M71 42 L56 47'), line(ink, 4));
    case 'pirate':
      c.drawOval(const Rect.fromLTWH(22, 28, 56, 58), fill(const Color(0xFFF2C49B)));
      p('M26 64 C32 98 68 98 74 64 C62 74 38 74 26 64 Z', const Color(0xFF5A2E1A));
      p('M6 40 C14 8 86 8 94 40 C66 28 34 28 6 40 Z', ink);
      o(50, 20, 6, Colors.white);
      c.drawPath(svg('M40 31 L60 25 M40 25 L60 31'), line(Colors.white, 2.5));
      eyes(50, 13, 6.5);
      c.drawLine(const Offset(24, 38), const Offset(78, 46), line(ink, 3));
      o(63, 50, 9, ink);
      c.drawPath(svg('M42 72 C47 76 55 76 60 71'), line(Colors.white, 3.5));
    case 'wizard':
      p('M30 56 C28 100 72 100 70 56 Z', const Color(0xFFF0F3FF));
      c.drawOval(const Rect.fromLTWH(29, 40, 42, 36), fill(const Color(0xFFF2C49B)));
      p('M34 66 C42 60 48 64 50 66 C52 64 58 60 66 66 C60 74 54 72 50 69 C46 72 40 74 34 66 Z', Colors.white);
      p('M8 50 C30 36 70 36 92 50 C66 54 34 54 8 50 Z', const Color(0xFF5B2BB5));
      p('M24 45 C34 30 40 14 62 4 C58 14 66 26 76 45 C60 39 40 39 24 45 Z', C.violet);
      p('M50 18 L53 25 L60 26 L55 31 L56 38 L50 34 L44 38 L45 31 L40 26 L47 25 Z', C.gold);
      eyes(57, 9, 4.5);
    case 'skull':
      p('M50 12 C86 12 90 52 76 66 L74 80 L26 80 L24 66 C10 52 14 12 50 12 Z', const Color(0xFFF1F4FF));
      o(35, 47, 11, ink);
      o(65, 47, 11, ink);
      o(36, 48, 4, C.red);
      o(64, 48, 4, C.red);
      p('M50 56 L56 66 L44 66 Z', ink);
      c.drawPath(svg('M38 74 L38 88 M50 74 L50 90 M62 74 L62 88'), line(ink, 3.5));
      p('M30 79 L70 79 L66 92 L34 92 Z', const Color(0xFFD3DAF0));
      c.drawPath(svg('M42 80 L42 91 M50 80 L50 91 M58 80 L58 91'), line(ink, 2.5));
    case 'dragon':
      p('M24 34 L14 6 L40 26 Z M76 34 L86 6 L60 26 Z', C.gold);
      p('M50 18 C76 18 82 40 74 56 C72 78 60 92 50 92 C40 92 28 78 26 56 C18 40 24 18 50 18 Z', const Color(0xFFC92B2B));
      p('M36 64 C44 58 56 58 64 64 C62 82 56 90 50 90 C44 90 38 82 36 64 Z', const Color(0xFFFFA04A));
      p('M28 42 L46 50 C42 58 30 56 28 42 Z M72 42 L54 50 C58 58 70 56 72 42 Z', C.gold);
      o(38, 50, 2.6, ink);
      o(62, 50, 2.6, ink);
      o(44, 69, 2.5, ink);
      o(56, 69, 2.5, ink);
      p('M42 78 L46 78 L44 84 Z M54 78 L58 78 L56 84 Z', Colors.white);
    case 'king':
      c.drawOval(const Rect.fromLTWH(26, 32, 48, 54), fill(const Color(0xFFF2C49B)));
      p('M24 56 C26 100 74 100 76 56 C70 68 62 66 50 62 C38 66 30 68 24 56 Z', const Color(0xFF9A5A2B));
      p('M20 40 L16 10 L34 24 L50 4 L66 24 L84 10 L80 40 Z', C.gold);
      c.drawRect(const Rect.fromLTWH(20, 34, 60, 7), fill(const Color(0xFFE09A1E)));
      o(50, 24, 5, C.red);
      eyes(51, 11, 5);
      c.drawPath(svg('M44 72 C47 75 53 75 56 72'), line(Colors.white, 3));
    case 'phoenix':
      p('M50 4 C60 18 58 24 70 16 C70 30 78 32 90 30 C80 44 84 54 92 62 C76 64 74 92 50 94 C26 92 24 64 8 62 C16 54 20 44 10 30 C22 32 30 30 30 16 C42 24 40 18 50 4 Z', const Color(0xFFFF5A1F));
      p('M50 26 C60 40 72 42 70 60 C68 78 58 86 50 88 C42 86 32 78 30 60 C28 42 40 40 50 26 Z', C.gold);
      eyes(54, 11, 6);
      p('M50 58 L58 66 L50 80 L42 66 Z', const Color(0xFFB5340C));
    default: // renard
      p('M14 14 L42 30 L22 56 Z M86 14 L58 30 L78 56 Z', const Color(0xFFE85A1C));
      p('M21 25 L34 33 L25 45 Z M79 25 L66 33 L75 45 Z', ink);
      p('M50 24 C74 24 86 42 88 56 C74 64 66 90 50 90 C34 90 26 64 12 56 C14 42 26 24 50 24 Z', const Color(0xFFFF7A2E));
      p('M12 56 C28 54 42 58 46 76 L50 90 C34 90 26 64 12 56 Z M88 56 C72 54 58 58 54 76 L50 90 C66 90 74 64 88 56 Z', Colors.white);
      eyes(52, 14, 6);
      c.drawOval(const Rect.fromLTWH(44, 76, 12, 9), fill(ink));
  }
  c.restore();
});

/// Cadre autour de l'avatar ; déborde légèrement du cercle.
void paintFrame(Canvas c, Rect r, String id, {double t = 0}) => inBox(c, r, () {
  const o = Offset(50, 50);
  void ring(List<Color> k, [double w = 6]) => c.drawCircle(
    o,
    50,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..shader = SweepGradient(colors: [...k, k.first], transform: GradientRotation(t * 2 * pi)).createShader(unit),
  );
  void around(int n, void Function(int) f, {double phase = 0}) {
    for (var i = 0; i < n; i++) {
      c
        ..save()
        ..translate(50, 50)
        ..rotate(i * 2 * pi / n + phase);
      f(i);
      c.restore();
    }
  }

  switch (id) {
    case 'blue':
      ring([C.blue, const Color(0xFF7FD6FF), C.blue]);
    case 'violet':
      ring([C.violet, C.red, C.blue]);
    case 'spikes':
      around(12, (i) => c.drawPath(svg('M-6 -50 L6 -50 L0 -64 Z'), fill(const Color(0xFFC9D4F0))));
      ring([const Color(0xFFEAF0FF), const Color(0xFF6C7A9C), const Color(0xFFEAF0FF)], 7);
    case 'laurel':
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < 7; i++) {
          c
            ..save()
            ..translate(50, 50)
            ..scale(s, 1)
            ..rotate(pi - .25 - i * .34)
            ..translate(0, -52)
            ..rotate(.5)
            ..drawOval(const Rect.fromLTWH(-5, -11, 10, 22), fill(i.isEven ? C.green : shade(C.green, .25)))
            ..restore();
        }
      }
      ring([C.gold, const Color(0xFFFFEFC0), C.gold], 5);
    case 'flame':
      around(
        14,
        (i) => c.drawPath(svg('M-8 -47 C-8 -58 0 -58 ${i.isEven ? 3 : -3} ${i.isEven ? -70 : -64} C8 -58 9 -54 8 -47 Z'), fill(i.isEven ? C.red : const Color(0xFFFF8A1F))),
        phase: sin(t * 2 * pi) * .05,
      );
      ring([C.gold, const Color(0xFFFF8A1F), C.gold], 6);
    case 'crown':
      ring([C.gold, const Color(0xFFFFF1C9), const Color(0xFFE09A1E), C.gold], 8);
      inBox(c, const Rect.fromLTWH(27, -27, 46, 34), () {
        c.drawPath(_crown, grad(unit, [const Color(0xFFFFF1C9), C.gold, const Color(0xFFE09A1E)]));
      });
      around(8, (i) => i == 0 ? null : c.drawCircle(const Offset(0, -50), 4, fill(i.isEven ? C.red : C.blue)));
    default:
      ring([const Color(0xFF45527A), const Color(0xFF7585B0), const Color(0xFF45527A)], 4);
  }
});

// ------------------------------------------------------------------ Réactions

void paintEmote(Canvas c, Rect r, String id) => inBox(c, r, () {
  const ink = Color(0xFF2A1400);
  void d(String s, Color k) => c.drawPath(svg(s), fill(k));
  void l(String s, [double w = 6, Color k = ink]) => c.drawPath(svg(s), line(k, w));
  if (id == 'heart') {
    d('M50 92 C10 62 4 40 12 24 C22 6 44 10 50 28 C56 10 78 6 88 24 C96 40 90 62 50 92 Z', C.red);
    l('M22 30 C26 22 32 20 37 22', 6, Colors.white);
    return;
  }
  if (id == 'boom') {
    d('M50 2 L60 28 L84 12 L76 38 L98 46 L76 58 L88 84 L62 74 L52 98 L42 74 L14 88 L26 60 L2 50 L26 38 L14 14 L40 28 Z', C.red);
    d('M50 24 L57 40 L72 32 L67 47 L80 52 L66 58 L72 73 L57 66 L51 80 L45 66 L28 74 L35 58 L20 51 L35 46 L28 32 L44 40 Z', C.gold);
    return;
  }
  final base = switch (id) {
    'angry' => C.red,
    'evil' => C.violet,
    'sleep' => const Color(0xFF7FB2FF),
    'clown' => const Color(0xFFF7F9FF),
    _ => C.gold,
  };
  c.drawCircle(const Offset(50, 50), 46, Paint()..shader = RadialGradient(center: const Alignment(-.3, -.4), colors: [shade(base, .35), base, shade(base, -.18)]).createShader(unit));
  switch (id) {
    case 'laugh':
      l('M22 42 L38 36 L24 30 M78 42 L62 36 L76 30');
      d('M24 54 L76 54 C76 84 24 84 24 54 Z', ink);
      d('M34 74 C42 64 58 64 66 74 C58 80 42 80 34 74 Z', C.red);
    case 'cool':
      d('M12 32 L88 32 L84 50 C78 58 60 58 54 44 L46 44 C40 58 22 58 16 50 Z', ink);
      l('M34 70 C46 78 58 76 68 66');
    case 'angry':
      l('M22 34 L42 44 M78 34 L58 44', 7);
      d('M28 46 L42 46 L36 56 Z M72 46 L58 46 L64 56 Z', ink);
      l('M32 78 C40 64 60 64 68 78');
    case 'cry':
      l('M24 42 C28 48 38 48 42 42 M58 42 C62 48 72 48 76 42');
      l('M34 76 C42 66 58 66 66 76');
      d('M30 50 C38 64 38 74 30 74 C22 74 22 64 30 50 Z M72 50 C80 64 80 74 72 74 C64 74 64 64 72 50 Z', C.blue);
    case 'wow':
      for (final x in [33.0, 67.0]) {
        c.drawCircle(Offset(x, 38), 11, fill(Colors.white));
        c.drawCircle(Offset(x, 38), 5, fill(ink));
      }
      c.drawOval(const Rect.fromLTWH(38, 56, 24, 30), fill(ink));
    case 'evil':
      d('M14 22 L24 2 L34 14 Z M86 22 L76 2 L66 14 Z', C.red);
      d('M22 36 L44 46 C40 56 24 54 22 36 Z M78 36 L56 46 C60 56 76 54 78 36 Z', Colors.white);
      l('M28 64 C40 82 60 82 72 64', 6, Colors.white);
    case 'sleep':
      l('M22 44 L40 44 M60 44 L78 44');
      c.drawOval(const Rect.fromLTWH(42, 60, 16, 18), fill(ink));
      l('M70 10 L86 10 L70 26 L86 26', 6, Colors.white);
    case 'clown':
      c.drawCircle(const Offset(10, 30), 14, fill(C.green));
      c.drawCircle(const Offset(90, 30), 14, fill(C.green));
      l('M30 28 L30 46 M70 28 L70 46', 7, C.blue);
      c.drawCircle(const Offset(50, 54), 11, fill(C.red));
      l('M24 64 C36 86 64 86 76 64', 9, C.red);
  }
});

// ------------------------------------------------------------------ Logo

/// Or poli des titres et de la marque.
const List<Color> goldLeaf = [Color(0xFFFFF4C9), Color(0xFFF2C552), Color(0xFFB27A1E), Color(0xFFF7DB86)];

/// Pique de la marque Tapis Noir, dans une boîte 100 × 100 ; [shine] fait glisser un reflet (0 à 1).
void paintSpade(Canvas c, Rect r, {double shine = -1}) {
  final p = Path()
    ..moveTo(50, 3)
    ..cubicTo(60, 28, 95, 42, 95, 67)
    ..cubicTo(95, 86, 68, 92, 56, 73)
    ..cubicTo(57, 85, 61, 93, 70, 97)
    ..lineTo(30, 97)
    ..cubicTo(39, 93, 43, 85, 44, 73)
    ..cubicTo(32, 92, 5, 86, 5, 67)
    ..cubicTo(5, 42, 40, 28, 50, 3)
    ..close();
  c
    ..save()
    ..translate(r.left, r.top)
    ..scale(r.width / 100, r.height / 100)
    ..drawPath(p.shift(const Offset(0, 3)), fill(Colors.black.withValues(alpha: .55)))
    ..drawPath(p, grad(unit, goldLeaf, a: Alignment.topLeft, b: Alignment.bottomRight))
    ..drawPath(p, line(const Color(0xFF6E4608), 2.2));
  // Facette claire sur l'épaule gauche.
  c.drawPath(
    Path()
      ..moveTo(48, 12)
      ..cubicTo(40, 32, 14, 44, 13, 64)
      ..cubicTo(22, 50, 40, 38, 48, 12),
    fill(Colors.white.withValues(alpha: .45)),
  );
  if (shine >= 0) {
    final x = -40 + shine * 180;
    c
      ..save()
      ..clipPath(p)
      ..drawPath(Path()..addPolygon([Offset(x, 0), Offset(x + 22, 0), Offset(x - 8, 100), Offset(x - 30, 100)], true), fill(Colors.white.withValues(alpha: .5)))
      ..restore();
  }
  c.restore();
}

/// Marque : une carte de laque noire filetée d'or, un pique d'or et les quatre couleurs du +15.
void paintMark(Canvas c, Rect r, {double turn = 0}) => inBox(c, r, () {
  c
    ..save()
    ..translate(50, 50)
    ..rotate(-.12)
    ..translate(-50, -50);
  final card = RRect.fromRectXY(const Rect.fromLTWH(18, 4, 64, 92), 11, 11);
  c
    ..drawRRect(card.shift(const Offset(3, 5)), fill(Colors.black.withValues(alpha: .5)))
    ..drawRRect(card, grad(unit, const [Color(0xFF2C2C34), Color(0xFF0B0B0F), Color(0xFF040405)], a: Alignment.topLeft, b: Alignment.bottomRight))
    ..drawRRect(
      card.deflate(1.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: goldLeaf).createShader(unit),
    )
    ..drawRRect(card.deflate(6.5), line(const Color(0xFFE0B65A).withValues(alpha: .55), .9));
  const gems = [Offset(28, 14), Offset(72, 14), Offset(28, 86), Offset(72, 86)];
  for (var i = 0; i < 4; i++) {
    final k = [const Color(0xFFD3203C), const Color(0xFF1F5FD6), const Color(0xFF12965A), const Color(0xFFF2A516)][i];
    c
      ..drawCircle(gems[i], 3.6, fill(shade(k, -.45)))
      ..drawCircle(gems[i], 3, fill(k))
      ..drawCircle(gems[i] - const Offset(.9, .9), 1, fill(Colors.white.withValues(alpha: .8)));
  }
  paintSpade(c, const Rect.fromLTWH(25, 24, 50, 52), shine: turn == 0 ? -1 : (turn / (2 * pi)) % 1);
  c.restore();
});

/// Logo complet, largeur imposée. Rapport hauteur / largeur : 0,52.
void paintLogo(Canvas c, Size s, {double turn = 0}) {
  final k = s.width / 400;
  c
    ..save()
    ..scale(k);
  TextPainter tp(String t, double size, Paint p, {double spacing = 2, String font = 'Lilita', FontWeight w = FontWeight.w400}) => TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(fontFamily: font, fontSize: size, height: 1, letterSpacing: spacing, fontWeight: w, foreground: p),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  // TAPIS : petites capitales d'or espacées, entre deux filets.
  const small = 40.0, gap = 15.0;
  final top = tp('TAPIS', small, Paint(), spacing: gap, font: 'Outfit', w: FontWeight.w800);
  final tw = top.width - gap, tx = 200 - tw / 2;
  final tr = Rect.fromLTWH(tx, 6, tw, top.height);
  tp('TAPIS', small, line(const Color(0xFF07070A), 9), spacing: gap, font: 'Outfit', w: FontWeight.w800).paint(c, Offset(tx, 8));
  tp(
    'TAPIS',
    small,
    grad(tr, goldLeaf, a: Alignment.topCenter, b: Alignment.bottomCenter),
    spacing: gap,
    font: 'Outfit',
    w: FontWeight.w800,
  ).paint(c, Offset(tx, 6));
  final rule = grad(const Rect.fromLTWH(0, 0, 400, 60), const [Color(0x00F2C552), Color(0xFFF2C552)]);
  final y = 6 + top.height * .55;
  c
    ..drawRect(Rect.fromLTRB(tx - 100, y - 1.4, tx - 30, y + 1.4), rule)
    ..drawRect(
      Rect.fromLTRB(tx + tw + 30, y - 1.4, tx + tw + 100, y + 1.4),
      grad(const Rect.fromLTWH(0, 0, 400, 60), const [Color(0xFFF2C552), Color(0x00F2C552)], a: Alignment.centerLeft, b: Alignment.centerRight),
    )
    ..drawCircle(Offset(tx - 20, y), 3, fill(const Color(0xFFF2C552)))
    ..drawCircle(Offset(tx + tw + 20, y), 3, fill(const Color(0xFFF2C552)));
  // NOIR : le O devient un pique d'or.
  const big = 128.0, spade = 100.0, sp = 8.0;
  final n = tp('N', big, Paint()), ir = tp('IR', big, Paint(), spacing: 4);
  final total = n.width + sp + spade + sp + ir.width - 4, x = 200 - total / 2, ty = 58.0;
  void word(String t, Offset at, {double spacing = 2}) {
    final w = tp(t, big, Paint(), spacing: spacing), rect = at & w.size;
    final out = line(const Color(0xFF07070A), 16);
    tp(t, big, out, spacing: spacing).paint(c, at + const Offset(0, 6));
    tp(t, big, out, spacing: spacing).paint(c, at);
    tp(t, big, line(const Color(0xFFF2C552), 5), spacing: spacing).paint(c, at);
    tp(
      t,
      big,
      grad(rect, const [Colors.white, Color(0xFFE6E8EE), Color(0xFF9CA2B4)], a: Alignment.topCenter, b: Alignment.bottomCenter),
      spacing: spacing,
    ).paint(c, at);
  }

  word('N', Offset(x, ty));
  word('IR', Offset(x + n.width + sp + spade + sp, ty), spacing: 4);
  final cap = Rect.fromLTWH(x + n.width + sp, ty + big * .1, spade, big * .76);
  c.drawOval(Rect.fromCenter(center: cap.bottomCenter + const Offset(0, 2), width: spade * .8, height: 12), fill(Colors.black.withValues(alpha: .35)));
  paintSpade(
    c,
    Rect.fromCenter(center: cap.center, width: spade * .92, height: cap.height),
    shine: turn == 0 ? -1 : (turn / (2 * pi)) % 1,
  );
  c.restore();
}

class LogoView extends StatelessWidget {
  const LogoView({super.key, required this.width, this.turn = 0});
  final double width, turn;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, width * .52), painter: _LogoPainter(turn));
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.turn);
  final double turn;
  @override
  void paint(Canvas canvas, Size size) => paintLogo(canvas, size, turn: turn);
  @override
  bool shouldRepaint(_LogoPainter o) => o.turn != turn;
}

/// Convertit un dessin en image (cartes mises en cache, icônes exportées).
ui.Image rasterize(Size s, void Function(Canvas c) f) {
  final r = ui.PictureRecorder();
  f(Canvas(r));
  final p = r.endRecording();
  final i = p.toImageSync(s.width.ceil(), s.height.ceil());
  p.dispose();
  return i;
}
