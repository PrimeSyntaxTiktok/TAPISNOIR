/// Cartes des vrais jeux, entièrement dessinées : le +15 et le jeu de 52 cartes.
library;

import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';

const double _w = 252, _h = 360;
const Rect _full = Rect.fromLTWH(0, 0, _w, _h);
final RRect _outer = RRect.fromRectXY(_full, 26, 26), _inner = RRect.fromRectXY(_full.deflate(11), 17, 17);

const Color _cream = Color(0xFFFFFBF1), _gold = Color(0xFFE9BE62), _ink = Color(0xFF14151B), _blood = Color(0xFFC4142F);

/// Teintes profondes du +15 ; celles des boutons restent dans [suitColor].
const List<Color> quinzeColors = [Color(0xFFD3203C), Color(0xFF1F5FD6), Color(0xFF12965A), Color(0xFFF2A516)];

String pipName(Pip p) => [tr('pique', 'spades'), tr('cœur', 'hearts'), tr('trèfle', 'clubs'), tr('carreau', 'diamonds')][p.index];
Color pipColor(Pip p) => p.red ? _blood : _ink;

/// Valeur en toutes lettres, au singulier ou au pluriel.
String rankName(int v, {bool many = false}) => switch (v) {
  11 => tr(many ? 'valets' : 'valet', many ? 'jacks' : 'jack'),
  12 => tr(many ? 'dames' : 'dame', many ? 'queens' : 'queen'),
  13 => tr(many ? 'rois' : 'roi', many ? 'kings' : 'king'),
  14 => tr('as', many ? 'aces' : 'ace'),
  _ => '$v',
};

String rankIndex(int v) => v < 11 ? '$v' : tr('VDRA', 'JQKA')[v - 11];

String specialName(GameCard c) => switch (c.special!) {
  Special.skip => tr('Passe ton tour', 'Skip'),
  Special.turn => tr('Changement de sens', 'Reverse'),
  Special.plus => '+${c.value}',
  Special.wild => tr('Changement de couleur', 'Color change'),
};

String specialText(GameCard c) => switch (c.special!) {
  Special.skip => tr('Le joueur suivant passe son tour.', 'The next player loses their turn.'),
  Special.turn => tr('Le sens du jeu s’inverse. À deux, tu rejoues.', 'Play direction reverses. With two players, play again.'),
  Special.plus =>
    c.black
        ? tr('Le suivant pioche ${c.value} cartes et passe son tour. Tu choisis la couleur.', 'The next player draws ${c.value} and loses their turn. You pick the color.')
        : tr('Le suivant pioche ${c.value} cartes et passe son tour.', 'The next player draws ${c.value} and loses their turn.'),
  Special.wild => tr('Se pose sur tout. Tu choisis la couleur.', 'Goes on anything. You pick the color.'),
};

// ------------------------------------------------------------------ Enseignes

final Path _heart = svg('M50 95 C22 66 4 50 4 29 C4 12 16 4 28 4 C40 4 47 12 50 23 C53 12 60 4 72 4 C84 4 96 12 96 29 C96 50 78 66 50 95 Z');
final Path _spade = svg('M50 3 C60 28 95 42 95 67 C95 86 68 92 56 73 C57 85 61 93 70 97 L30 97 C39 93 43 85 44 73 C32 92 5 86 5 67 C5 42 40 28 50 3 Z');
final Path _diamond = svg('M50 2 Q64 28 87 50 Q64 72 50 98 Q36 72 13 50 Q36 28 50 2 Z');
final Path _club = Path()
  ..addOval(const Rect.fromLTWH(28, 3, 44, 44))
  ..addOval(const Rect.fromLTWH(4, 38, 44, 44))
  ..addOval(const Rect.fromLTWH(52, 38, 44, 44))
  ..addPath(svg('M42 40 L58 40 L56 68 C57 84 61 93 70 97 L30 97 C39 93 43 84 44 68 Z'), Offset.zero);

Path pipPath(Pip p) => [_spade, _heart, _club, _diamond][p.index];

void paintPip(Canvas c, Rect r, Pip p, {Color? color, bool flip = false}) {
  c
    ..save()
    ..translate(r.center.dx, r.center.dy);
  if (flip) c.rotate(pi);
  c
    ..scale(r.width / 100, r.height / 100)
    ..translate(-50, -50)
    ..drawPath(pipPath(p), fill(color ?? pipColor(p)))
    ..restore();
}

// Index à empattements, tracés au trait : boîte de 60 sur 100.
final Map<String, Path> _glyphs = {
  'A': svg('M9 95 L30 6 L51 95 M16 64 L44 64 M0 95 L18 95 M42 95 L60 95'),
  '2': svg('M8 28 C8 -1 52 -1 52 28 C52 48 10 70 8 94 L54 94 L54 82'),
  '3': svg('M7 20 L7 7 L50 7 L27 40 C62 40 64 96 28 96 C14 96 6 88 5 77'),
  '4': svg('M44 95 L44 6 L4 70 L58 70 M32 95 L56 95'),
  '5': svg('M50 7 L14 7 L11 47 C30 34 55 42 55 68 C55 102 14 102 5 79'),
  '6': svg('M50 16 C38 -4 7 8 7 60 C7 107 55 105 55 68 C55 37 13 37 8 64'),
  '7': svg('M6 22 L6 7 L54 7 C38 36 28 62 26 96'),
  '8': svg('M30 47 C5 41 7 5 30 5 C53 5 55 41 30 47 C0 54 2 96 30 96 C58 96 60 54 30 47 Z'),
  '9': svg('M10 85 C22 105 53 93 53 41 C53 -6 5 -4 5 33 C5 64 47 64 52 37'),
  '10': svg('M2 20 L13 7 L13 95 M2 95 L24 95 M50 5 C31 5 31 96 50 96 C69 96 69 5 50 5 Z'),
  'V': svg('M9 6 L30 94 L51 6 M0 6 L19 6 M41 6 L60 6'),
  'D': svg('M15 6 L15 94 M4 6 L26 6 C62 6 62 94 26 94 L4 94'),
  'R': svg('M15 6 L15 94 M4 6 L31 6 C60 6 60 50 31 50 L15 50 M32 50 L51 94 M4 94 L25 94 M43 94 L60 94'),
  'J': svg('M24 6 L52 6 M40 6 L40 70 C40 104 6 102 6 74'),
  'Q': svg('M30 5 C0 5 0 95 30 95 C60 95 60 5 30 5 Z M33 70 L57 99'),
  'K': svg('M15 6 L15 94 M4 6 L25 6 M4 94 L25 94 M50 6 L17 56 M28 42 L51 94 M41 6 L59 6 M42 94 L60 94'),
};

void _glyph(Canvas c, String t, Offset center, double h, Color k, {double w = 12}) {
  final box = t == '10' ? 70.0 : 60.0;
  c
    ..save()
    ..translate(center.dx - box * h / 200, center.dy - h / 2)
    ..scale(h / 100)
    ..drawPath(
      _glyphs[t]!,
      line(k, w)
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter,
    )
    ..restore();
}

/// Joker du rami : étoile d'or, deux bonnets de fou.
void _joker(Canvas c, Pip p) {
  final k = p.red ? _blood : _ink;
  _paper(c);
  Path star(Offset o, double r) => Path()..addPolygon([for (var i = 0; i < 10; i++) o + Offset(cos(i * pi / 5 - pi / 2), sin(i * pi / 5 - pi / 2)) * (i.isEven ? r : r * .42)], true);
  _twice(c, () {
    c
      ..drawPath(star(const Offset(32, 40), 18), fill(k))
      ..drawPath(star(const Offset(32, 84), 11), fill(_gold));
  });
  final o = const Offset(126, 180);
  for (var i = 0; i < 16; i++) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(i * pi / 8)
      ..drawLine(const Offset(0, 46), const Offset(0, 92), line(_gold.withValues(alpha: .35), 3))
      ..restore();
  }
  c
    ..drawPath(star(o, 74), grad(Rect.fromCircle(center: o, radius: 74), [shade(_gold, .45), _gold, shade(_gold, -.4)]))
    ..drawPath(star(o, 74), line(shade(k, .1), 4))
    ..drawPath(star(o, 34), fill(k))
    ..drawCircle(o, 9, fill(_cream));
}

/// Papier glacé : blanc chaud, liseré gris, reflet à peine visible.
void _paper(Canvas c) => c
  ..drawRRect(_outer, fill(const Color(0xFFCFC9BC)))
  ..drawRRect(_outer.deflate(1.6), grad(_full, const [Color(0xFFFFFFFF), Color(0xFFFDFAF3), Color(0xFFF1ECE0)]));

void _twice(Canvas c, void Function() f) {
  f();
  c
    ..save()
    ..translate(_w, _h)
    ..rotate(pi);
  f();
  c.restore();
}

const double _l = 88, _m = 126, _r = 164;
const Map<int, List<(double, double)>> _layout = {
  2: [(_m, 66)],
  3: [(_m, 66)],
  4: [(_l, 66), (_r, 66)],
  5: [(_l, 66), (_r, 66)],
  6: [(_l, 66), (_r, 66)],
  7: [(_l, 66), (_r, 66)],
  8: [(_l, 66), (_r, 66), (_m, 123)],
  9: [(_l, 66), (_r, 66), (_l, 142), (_r, 142)],
  10: [(_l, 66), (_r, 66), (_l, 142), (_r, 142), (_m, 104)],
};

void paintFrench(Canvas c, GameCard g, {bool four = false}) {
  final p = g.pip!, v = g.value;
  if (v == 0) return _joker(c, p);
  final k = four ? const [_ink, _blood, Color(0xFF0B7A43), Color(0xFF1747B5)][p.index] : pipColor(p);
  _paper(c);
  _twice(c, () {
    _glyph(c, rankIndex(v), const Offset(32, 42), 46, k);
    paintPip(c, const Rect.fromLTWH(17, 72, 30, 30), p, color: k);
  });
  if (v > 10 && v < 14) return _court(c, p, v, k);
  if (v == 14) {
    if (p == Pip.spade) {
      for (var i = 0; i < 24; i++) {
        c
          ..save()
          ..translate(126, 180)
          ..rotate(i * pi / 12)
          ..drawOval(const Rect.fromLTWH(-10, 46, 20, 44), line(k.withValues(alpha: .22), 1.4))
          ..restore();
      }
    }
    final s = p == Pip.spade ? 118.0 : 96.0;
    paintPip(
      c,
      Rect.fromCenter(center: const Offset(126, 180), width: s, height: s),
      p,
      color: k,
    );
    if (p == Pip.spade) {
      paintPip(c, const Rect.fromLTWH(105, 160, 42, 42), p, color: _cream);
      paintPip(c, const Rect.fromLTWH(114, 169, 24, 24), p, color: k);
    }
    return;
  }
  Rect at(double x, double y) => Rect.fromCenter(center: Offset(x, y), width: 46, height: 46);
  for (final (x, y) in _layout[v]!) {
    paintPip(c, at(x, y), p, color: k);
    paintPip(c, at(_w - x, _h - y), p, color: k, flip: true);
  }
  if (v == 3 || v == 5 || v == 9) paintPip(c, at(126, 180), p, color: k);
  if (v >= 6 && v <= 8) {
    paintPip(c, at(_l, 180), p, color: k);
    paintPip(c, at(_r, 180), p, color: k);
  }
  if (v == 7) paintPip(c, at(126, 123), p, color: k);
}

// ------------------------------------------------------------------ Figures

const Color _skin = Color(0xFFF8DFC6), _navy = Color(0xFF1D3B86), _line = Color(0xFF1B1720);

/// Valet, dame et roi : buste en haut, le même renversé en bas.
void _court(Canvas c, Pip p, int v, Color k) {
  const frame = Rect.fromLTWH(54, 34, 144, 292);
  final a = p.red ? _blood : _navy, b = p.red ? _navy : _blood;
  c
    ..drawRect(frame, fill(const Color(0xFFFFF8E6)))
    ..save()
    ..clipRect(frame);
  _twice(c, () {
    c
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, _w, 180.5));
    _bust(c, p, v, a, b);
    c.restore();
  });
  c
    ..drawLine(const Offset(54, 180), const Offset(198, 180), line(_line, 1.6))
    ..restore()
    ..drawRect(frame, line(_navy, 2.4))
    ..drawRect(frame.deflate(4), line(_gold, 1.2));
  _twice(c, () => paintPip(c, const Rect.fromLTWH(61, 42, 31, 31), p, color: k));
}

void _bust(Canvas c, Pip p, int v, Color a, Color b) {
  final ink = line(_line, 1.7), thin = line(_line, 1.1), gold = fill(const Color(0xFFF2B632));
  void shape(String d, Color k) => c
    ..drawPath(svg(d), fill(k))
    ..drawPath(svg(d), ink);
  final hair = switch (p) {
    Pip.spade => const Color(0xFF2B2230),
    Pip.heart => const Color(0xFFE2A23B),
    Pip.club => const Color(0xFF7A3E1E),
    Pip.diamond => const Color(0xFFC9722A),
  };
  // Accessoire, derrière l'épaule.
  switch (v) {
    case 13:
      shape('M176 181 L176 66 L181 54 L186 66 L186 181 Z', const Color(0xFFD9E2EE));
      c.drawLine(const Offset(181, 60), const Offset(181, 150), thin);
      shape('M164 150 L198 150 L198 158 L164 158 Z', const Color(0xFFF2B632));
    case 11:
      shape('M176 181 L176 60 L182 60 L182 181 Z', const Color(0xFF8A5630));
      shape('M179 38 L188 60 C200 62 200 88 184 88 L184 76 L174 76 L174 60 Z', const Color(0xFFD9E2EE));
  }
  // Robe, plastron et ornements.
  shape('M46 184 L50 148 C58 128 88 120 126 120 C164 120 194 128 202 148 L206 184 Z', a);
  shape('M98 121 L154 121 L146 184 L106 184 Z', const Color(0xFFF2B632));
  shape('M110 121 L142 121 L137 184 L115 184 Z', b);
  for (final (i, y) in const [(0, 140.0), (1, 156.0), (2, 172.0)]) {
    c
      ..drawPath(Path()..addPolygon([Offset(126, y - 8), Offset(132, y), Offset(126, y + 8), Offset(120, y)], true), gold)
      ..drawPath(Path()..addPolygon([Offset(126, y - 8), Offset(132, y), Offset(126, y + 8), Offset(120, y)], true), thin)
      ..drawCircle(Offset(102 + i * 1.6, y), 2.2, fill(_line))
      ..drawCircle(Offset(150 - i * 1.6, y), 2.2, fill(_line));
  }
  for (final (x, y) in const [(64.0, 160.0), (82.0, 146.0), (82.0, 172.0), (188.0, 160.0), (170.0, 146.0), (170.0, 172.0)]) {
    paintPip(c, Rect.fromCenter(center: Offset(x, y), width: 12, height: 12), p, color: const Color(0xFFF2B632));
  }
  c
    ..drawPath(svg('M54 184 C56 160 66 142 92 126 M198 184 C196 160 186 142 160 126'), line(const Color(0xFFF2B632), 3.4))
    ..drawPath(svg('M54 184 C56 160 66 142 92 126 M198 184 C196 160 186 142 160 126'), thin);
  // Cheveux derrière le visage.
  switch (v) {
    case 12:
      shape('M126 46 C92 46 90 80 92 100 C93 116 86 124 82 130 C98 134 108 126 110 112 L142 112 C144 126 154 134 170 130 C166 124 159 116 160 100 C162 80 160 46 126 46 Z', hair);
    case 13:
      shape('M100 66 C90 84 92 106 100 118 L152 118 C160 106 162 84 152 66 Z', hair);
    default:
      shape('M101 64 C94 82 92 100 98 112 C104 116 110 112 112 106 L140 106 C142 112 148 116 154 112 C160 100 158 82 151 64 Z', hair);
  }
  // Cou et visage.
  shape('M117 102 L135 102 L137 122 C130 128 122 128 115 122 Z', _skin);
  shape('M107 74 C107 60 145 60 145 74 C146 96 138 114 126 114 C114 114 106 96 107 74 Z', _skin);
  c
    ..drawPath(svg('M112 79 Q117 75 122 79 M130 79 Q135 75 140 79'), line(hair, 2.4))
    ..drawPath(svg('M112 85 Q117 81 122 85 Q117 88 112 85 Z M130 85 Q135 81 140 85 Q135 88 130 85 Z'), fill(Colors.white))
    ..drawPath(svg('M112 85 Q117 81 122 85 Q117 88 112 85 M130 85 Q135 81 140 85 Q135 88 130 85'), thin)
    ..drawCircle(const Offset(117.5, 84.8), 1.9, fill(_line))
    ..drawCircle(const Offset(134.5, 84.8), 1.9, fill(_line))
    ..drawPath(svg('M127 84 L124 96 Q127 99 130 96'), thin);
  switch (v) {
    case 13:
      // Barbe bouclée, hermine et couronne fermée.
      shape('M107 90 C104 112 112 134 126 138 C140 134 148 112 145 90 C142 98 136 99 126 99 C116 99 110 98 107 90 Z', hair);
      c
        ..drawPath(svg('M114 106 C116 118 120 126 126 130 M138 106 C136 118 132 126 126 130 M126 110 L126 134'), line(shade(hair, -.35), 1.3))
        ..drawPath(svg('M119 103 Q126 108 133 103 Q126 101 119 103 Z'), fill(_blood));
      shape('M92 122 C100 136 112 142 126 143 C140 142 152 136 160 122 L168 130 C158 146 142 154 126 155 C110 154 94 146 84 130 Z', Colors.white);
      for (final (x, y) in const [(94.0, 134.0), (108.0, 144.0), (126.0, 148.0), (144.0, 144.0), (158.0, 134.0)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 3, height: 7), fill(_line));
      }
      shape('M98 66 L92 44 C100 40 108 46 112 52 C114 42 120 38 126 38 C132 38 138 42 140 52 C144 46 152 40 160 44 L154 66 Z', a);
      shape('M96 70 L96 60 C112 56 140 56 156 60 L156 70 C140 66 112 66 96 70 Z', const Color(0xFFF2B632));
      for (final x in const [106.0, 126.0, 146.0]) {
        c.drawCircle(Offset(x, 63.5), 2.6, fill(x == 126 ? _blood : Colors.white));
      }
      c.drawPath(svg('M126 38 L126 34 M121 35 L131 35'), line(const Color(0xFFF2B632), 4));
    case 12:
      c
        ..drawPath(svg('M120 104 Q123 101 126 103 Q129 101 132 104 Q126 109 120 104 Z'), fill(_blood))
        ..drawCircle(const Offset(112, 97), 4.5, fill(_blood.withValues(alpha: .16)))
        ..drawCircle(const Offset(140, 97), 4.5, fill(_blood.withValues(alpha: .16)));
      for (var i = 0; i < 7; i++) {
        final t = (i - 3) * .3, o = Offset(126 + sin(t) * 28, 98 + cos(t) * 28);
        c
          ..drawCircle(o, 3, fill(Colors.white))
          ..drawCircle(o, 3, thin);
      }
      shape('M107 78 C110 64 118 60 126 60 C134 60 142 64 145 78 C150 70 148 56 140 50 L112 50 C104 56 102 70 107 78 Z', hair);
      shape('M102 58 L98 40 L110 48 L118 36 L126 46 L134 36 L142 48 L154 40 L150 58 C136 53 116 53 102 58 Z', const Color(0xFFF2B632));
      for (final (x, y) in const [(98.0, 39.0), (118.0, 36.0), (134.0, 36.0), (154.0, 39.0)]) {
        c
          ..drawCircle(Offset(x, y), 3, fill(Colors.white))
          ..drawCircle(Offset(x, y), 3, thin);
      }
      // La fleur.
      c.drawPath(svg('M178 152 C182 134 180 116 178 104'), line(const Color(0xFF2E7D4A), 3));
      for (var i = 0; i < 6; i++) {
        c
          ..drawCircle(Offset(178 + cos(i * pi / 3) * 9, 96 + sin(i * pi / 3) * 9), 6.4, fill(i.isEven ? b : shade(b, .25)))
          ..drawCircle(Offset(178 + cos(i * pi / 3) * 9, 96 + sin(i * pi / 3) * 9), 6.4, thin);
      }
      c
        ..drawCircle(const Offset(178, 96), 5, gold)
        ..drawCircle(const Offset(178, 96), 5, thin);
    default:
      c.drawPath(svg('M120 104 Q126 107 132 103'), line(_blood, 2.2));
      shape('M104 72 C100 56 110 46 126 46 C146 46 156 54 152 70 C138 62 118 62 104 72 Z', b);
      shape('M101 74 C112 62 140 60 155 72 L156 64 C142 52 112 54 100 66 Z', const Color(0xFFF2B632));
      // La plume.
      shape('M146 56 C160 36 180 40 188 34 C186 50 170 62 150 62 Z', Colors.white);
      c.drawPath(svg('M150 60 C162 52 174 46 184 38 M160 54 L160 46 M168 50 L170 42 M164 52 L174 54'), thin);
      shape('M104 121 C112 132 140 132 148 121 L152 128 C142 140 110 140 100 128 Z', Colors.white);
  }
  // La main qui tient l'accessoire.
  shape('M166 158 C166 148 176 146 186 148 C194 150 194 166 186 168 C176 170 166 168 166 158 Z', _skin);
  c.drawPath(svg('M170 154 L186 154 M170 159 L187 159 M170 164 L186 164'), thin);
}

// ------------------------------------------------------------------ Le +15

final Path _turnArrow = svg('M18 60 C18 34 38 20 60 24 L60 8 L92 34 L60 60 L60 44 C48 41 36 46 36 60 Z');

/// Rosace gravée, comme sur un billet de banque.
void _rosette(Canvas c, Offset o, Color k, {int n = 18, double rx = 150, double ry = 62, double w = 1.3}) {
  for (var i = 0; i < n; i++) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(i * pi / n)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2), line(k, w))
      ..restore();
  }
}

/// Médaillon en losange adouci : la signature des cartes colorées.
Path _medal(double s) {
  final p = Path(), k = s * .16;
  p
    ..moveTo(126 - k, 180 - s + k)
    ..quadraticBezierTo(126, 180 - s, 126 + k, 180 - s + k)
    ..lineTo(126 + s * .78 - k, 180 - k)
    ..quadraticBezierTo(126 + s * .78, 180, 126 + s * .78 - k, 180 + k)
    ..lineTo(126 + k, 180 + s - k)
    ..quadraticBezierTo(126, 180 + s, 126 - k, 180 + s - k)
    ..lineTo(126 - s * .78 + k, 180 + k)
    ..quadraticBezierTo(126 - s * .78, 180, 126 - s * .78 + k, 180 - k)
    ..close();
  return p;
}

void _label(Canvas c, String t, double size, Offset o, Paint paint, {Color? edge, double w = 0}) {
  TextPainter tp(Paint p) => TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(fontFamily: 'Lilita', fontSize: size, height: 1, foreground: p),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final p = tp(paint), at = o - Offset(p.width / 2, p.height / 2);
  if (edge != null) tp(line(edge, w)).paint(c, at + Offset(0, w * .25));
  p.paint(c, at);
}

void _skip(Canvas c, Rect r, Color k, {double w = 13}) => inBox(
  c,
  r,
  () => c
    ..drawCircle(const Offset(50, 50), 40, line(k, w))
    ..drawLine(const Offset(23, 77), const Offset(77, 23), line(k, w)),
);

void _turn(Canvas c, Rect r, Color k, {Color? edge}) => inBox(c, r, () {
  for (final f in [false, true]) {
    c.save();
    if (f) {
      c
        ..translate(100, 100)
        ..rotate(pi);
    }
    if (edge != null) c.drawPath(_turnArrow, line(edge, 7));
    c
      ..drawPath(_turnArrow, fill(k))
      ..restore();
  }
});

/// Les quatre couleurs en quartiers, au cœur des cartes noires.
void paintWheel(Canvas c, Rect r, {bool symbols = true}) {
  final o = r.center, rad = r.width / 2;
  for (final s in Suit.values) {
    final a = -pi / 2 + s.index * pi / 2, k = quinzeColors[s.index];
    final q = Path()
      ..moveTo(o.dx, o.dy)
      ..arcTo(Rect.fromCircle(center: o, radius: rad), a, pi / 2, false)
      ..close();
    c.drawPath(q, Paint()..shader = RadialGradient(colors: [shade(k, .28), k, shade(k, -.3)], stops: const [0, .55, 1]).createShader(r));
    if (symbols) {
      paintSuit(c, Rect.fromCenter(center: o + Offset(cos(a + pi / 4), sin(a + pi / 4)) * rad * .6, width: rad * .46, height: rad * .46), s, detail: false);
    }
  }
  c
    ..drawLine(o - Offset(rad, 0), o + Offset(rad, 0), line(_ink, rad * .05))
    ..drawLine(o - Offset(0, rad), o + Offset(0, rad), line(_ink, rad * .05))
    ..drawCircle(o, rad, line(_gold, rad * .06));
}

void paintQuinze(Canvas c, GameCard g, {bool letter = false}) {
  if (g.black) return _black(c, g);
  final k = quinzeColors[g.suit!.index], deep = shade(k, -.5), dark = shade(k, -.68);
  c
    ..drawRRect(_outer, fill(const Color(0xFFD6CFBF)))
    ..drawRRect(_outer.deflate(1.6), grad(_full, const [Colors.white, _cream, Color(0xFFEFE8D8)]))
    ..drawRRect(_inner, Paint()..shader = RadialGradient(center: const Alignment(-.35, -.6), radius: 1.25, colors: [shade(k, .2), k, deep], stops: const [0, .45, 1]).createShader(_full))
    ..save()
    ..clipRRect(_inner);
  _rosette(c, const Offset(126, 180), Colors.white.withValues(alpha: .13));
  c
    ..drawPath(Path()..addPolygon(const [Offset(0, 0), Offset(_w, 0), Offset(0, 150)], true), fill(Colors.white.withValues(alpha: .06)))
    ..restore()
    ..drawRRect(_inner.deflate(5), line(Colors.white.withValues(alpha: .42), 1.4))
    ..drawPath(_medal(128).shift(const Offset(0, 5)), fill(dark.withValues(alpha: .5)))
    ..drawPath(_medal(128), grad(_full, const [Colors.white, _cream, Color(0xFFF0E6D0)]))
    ..drawPath(_medal(128), line(_gold, 3))
    ..drawPath(_medal(114), line(k.withValues(alpha: .5), 1.6));
  final t = switch (g.special) {
    Special.plus => '+${g.value}',
    null => '${g.value}',
    _ => '',
  };
  const mid = Rect.fromLTWH(76, 130, 100, 100);
  switch (g.special) {
    case Special.skip:
      _skip(c, mid, k, w: 15);
    case Special.turn:
      _turn(c, mid.inflate(6), k);
    case _:
      _label(c, t, g.special == null ? 128 : 104, Offset(126, g.special == null ? 182 : 181), grad(const Rect.fromLTWH(60, 120, 130, 130), [shade(k, .12), shade(k, -.28)]), edge: Colors.white, w: 4);
      if (g.value == 6 || g.value == 9) c.drawRRect(RRect.fromRectXY(const Rect.fromLTWH(104, 238, 44, 7), 4, 4), fill(shade(k, -.2)));
  }
  _twice(c, () {
    switch (g.special) {
      case Special.skip:
        _skip(c, const Rect.fromLTWH(24, 24, 40, 40), Colors.white, w: 14);
      case Special.turn:
        _turn(c, const Rect.fromLTWH(21, 22, 46, 46), Colors.white);
      case _:
        _label(c, t, g.special == null ? 54 : 44, Offset(g.special == null ? 42 : 48, 47), fill(Colors.white), edge: dark, w: 6);
    }
    paintSuit(c, const Rect.fromLTWH(31, 76, 24, 24), g.suit!, detail: false);
    if (letter) _label(c, const ['R', 'B', 'V', 'J'][g.suit!.index], 30, const Offset(_w - 42, 44), fill(Colors.white), edge: dark, w: 6);
  });
}

void _black(Canvas c, GameCard g) {
  final top = g.value == 15;
  const foil = [Color(0xFFFFF2C4), Color(0xFFE3A93A), Color(0xFFFFE08A), Color(0xFFA86A14)];
  c
    ..drawRRect(_outer, top ? grad(_full, foil) : fill(const Color(0xFFD6CFBF)))
    ..drawRRect(_outer.deflate(1.6), top ? grad(_full, foil) : grad(_full, const [Colors.white, _cream, Color(0xFFEFE8D8)]))
    ..drawRRect(
      _inner,
      Paint()..shader = const RadialGradient(center: Alignment(-.3, -.6), radius: 1.3, colors: [Color(0xFF3A3D4C), Color(0xFF15161D), Color(0xFF050508)], stops: [0, .5, 1]).createShader(_full),
    )
    ..save()
    ..clipRRect(_inner);
  _rosette(c, const Offset(126, 180), _gold.withValues(alpha: top ? .34 : .16), n: top ? 26 : 18);
  c
    ..restore()
    ..drawRRect(_inner.deflate(5), line(_gold.withValues(alpha: .8), 1.8));
  final plus = g.special == Special.plus;
  paintWheel(
    c,
    Rect.fromCircle(center: const Offset(126, 180), radius: plus ? 86 : 88),
    symbols: !plus,
  );
  if (plus) {
    c
      ..drawCircle(const Offset(126, 180), 64, fill(const Color(0xFF0B0C11)))
      ..drawCircle(const Offset(126, 180), 64, line(_gold, 3));
    const box = Rect.fromLTWH(66, 130, 120, 100);
    _label(c, '+${g.value}', top ? 78 : 84, const Offset(125, 181), top ? grad(box, foil) : grad(box, const [Colors.white, Color(0xFFDDE2F0)]), edge: const Color(0xFF000000), w: 8);
  }
  _twice(c, () {
    if (plus) {
      _label(c, '+${g.value}', top ? 38 : 44, Offset(top ? 50 : 48, 46), top ? grad(const Rect.fromLTWH(24, 24, 50, 44), foil) : fill(Colors.white), edge: Colors.black, w: 6);
    } else {
      paintWheel(c, const Rect.fromLTWH(26, 26, 38, 38), symbols: false);
    }
  });
}
