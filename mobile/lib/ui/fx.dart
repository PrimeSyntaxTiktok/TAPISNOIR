/// Effets visuels : particules, ondes, rayons, flashs et cartes en vol, dans un seul canevas.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';
import 'cards.dart';

enum Bit { dot, spark, confetti, star, ember, bolt, heart, coin, card, petal, snow, bubble }

/// Particules qui gardent leur vitesse (pluies).
const Set<Bit> _floaty = {Bit.confetti, Bit.heart, Bit.coin, Bit.card, Bit.petal, Bit.snow, Bit.bubble};

class _Particle {
  _Particle(this.kind, this.p, this.v, this.color, this.life, this.size, {this.g = 0, this.spin = 0, this.swirl});
  final Bit kind;
  Offset p, v;
  final Color color;
  final double life, size, g, spin;
  final Offset? swirl;
  double t = 0;
}

/// Effet paramétré par un temps 0..1.
class _Shape {
  _Shape(this.dur, this.draw, {this.delay = 0});
  final double dur, delay;
  double t = 0;
  final void Function(Canvas c, double k) draw;
}

class _Flight {
  _Flight(this.from, this.to, this.w0, this.w1, this.card, this.back, this.attack, this.dur, this.delay, this.turn, this.arc, this.land);
  final Offset from, to;
  final double w0, w1, dur, delay, turn, arc;
  final GameCard? card;
  final String back;
  final int attack;
  final Completer<void> land;
  double t = 0;
}

class Fx extends ChangeNotifier {
  Fx(TickerProvider v) {
    _ticker = v.createTicker(_tick);
  }

  late final Ticker _ticker;
  final _rng = Random();
  final List<_Particle> _ps = [];
  final List<_Shape> _shapes = [];
  final List<_Flight> _flights = [];
  Duration _last = Duration.zero;
  double shake = 0;
  bool _dead = false;

  void _wake() {
    if (_dead || _ticker.isActive) return;
    _last = Duration.zero;
    unawaited(_ticker.start());
  }

  void _tick(Duration now) {
    final dt = _last == Duration.zero ? 1 / 60 : min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    for (final p in _ps) {
      p.t += dt;
      if (p.swirl case final o?) {
        final d = o - p.p, l = max(8.0, d.distance);
        p.v += Offset(d.dx - d.dy * 1.6, d.dy + d.dx * 1.6) / l * 900 * dt;
        p.v *= 1 - 1.4 * dt;
      }
      p
        ..v += Offset(0, p.g * dt)
        ..p += p.v * dt;
      if (!_floaty.contains(p.kind)) p.v *= 1 - 1.2 * dt;
    }
    _ps.removeWhere((p) => p.t >= p.life);
    for (final s in _shapes) {
      s.t += dt;
    }
    _shapes.removeWhere((s) => s.t >= s.dur + s.delay);
    final landed = <_Flight>[];
    for (final f in _flights) {
      f.t += dt;
      if (f.t >= f.dur + f.delay) landed.add(f);
    }
    _flights.removeWhere(landed.contains);
    shake = max(0, shake - dt * 2.6);
    for (final f in landed) {
      f.land.complete();
    }
    if (_ps.isEmpty && _shapes.isEmpty && _flights.isEmpty && shake == 0) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _dead = true;
    for (final f in _flights) {
      if (!f.land.isCompleted) f.land.complete();
    }
    _ticker.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ Briques

  void clear() {
    _ps.clear();
    _shapes.clear();
  }

  void shapeFx(double dur, void Function(Canvas c, double k) draw, {double delay = 0}) {
    _shapes.add(_Shape(dur, draw, delay: delay));
    _wake();
  }

  void jolt(double n) {
    if (app.settings.reduceMotion) return;
    shake = max(shake, n);
    _wake();
  }

  void burst(Offset o, Color c, {int n = 26, double speed = 260, double size = 4, double life = .8, Bit kind = Bit.spark, double g = 0, double spread = 2 * pi, double angle = 0}) {
    final count = (n * app.settings.fx).round();
    for (var i = 0; i < count; i++) {
      final a = angle + (_rng.nextDouble() - .5) * spread, v = speed * (.35 + _rng.nextDouble() * .9);
      _ps.add(
        _Particle(kind, o, Offset(cos(a), sin(a)) * v, i % 4 == 0 ? shade(c, .5) : c, life * (.5 + _rng.nextDouble() * .7), size * (.5 + _rng.nextDouble()), g: g, spin: _rng.nextDouble() * 12 - 6),
      );
    }
    if (count > 0) _wake();
  }

  void ring(Offset o, Color c, double radius, {double dur = .6, double width = 14, double delay = 0}) => shapeFx(dur, delay: delay, (k, t) {
    final e = Curves.easeOutCubic.transform(t);
    k.drawCircle(o, radius * e, line(c.withValues(alpha: (1 - t) * .9), max(.5, width * (1 - t))));
  });

  void flash(Size s, Color c, {double dur = .45, double alpha = .45}) => shapeFx(dur, (k, t) {
    final r = Offset.zero & s;
    k.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          radius: .95,
          colors: [
            c.withValues(alpha: 0),
            c.withValues(alpha: alpha * (1 - t)),
          ],
          stops: const [.45, 1],
        ).createShader(r),
    );
  });

  // ------------------------------------------------------------ Cartes en vol

  Future<void> fly(
    Offset from,
    Offset to, {
    GameCard? card,
    String back = 'classic',
    int attack = 3,
    double w0 = 50,
    double w1 = 50,
    double dur = .32,
    double delay = 0,
    double turn = 0,
    double arc = 34,
  }) {
    final land = Completer<void>();
    _flights.add(_Flight(from, to, w0, w1, card, back, attack, max(.01, dur), delay, app.settings.reduceMotion ? 0 : turn, app.settings.reduceMotion ? 0 : arc, land));
    _wake();
    return land.future;
  }

  // ------------------------------------------------------------ Effets du jeu

  void attack(Offset a, Offset b, Size s) {
    shapeFx(.5, (c, t) {
      final head = Offset.lerp(a, b, min(1, t * 2.2))!, tail = Offset.lerp(a, b, max(0, t * 2.2 - .8).clamp(0, 1).toDouble())!;
      c
        ..drawLine(tail, head, line(C.red.withValues(alpha: (1 - t) * .5), 22))
        ..drawLine(tail, head, line(const Color(0xFFFFC0A8).withValues(alpha: 1 - t), 6));
    });
    ring(b, C.red, 110, delay: .2, width: 20);
    Timer(const Duration(milliseconds: 210), () {
      if (_dead) return;
      burst(b, C.red, n: 40, speed: 380, size: 5);
      burst(b, C.gold, n: 18, speed: 260, size: 4);
      jolt(1);
    });
    flash(s, C.red);
  }

  void shield(Offset o) {
    const k = Color(0xFF4C9BFF);
    shapeFx(.9, (c, t) {
      final e = Curves.easeOutBack.transform(min(1, t * 2.5)), w = 130 * e, a = 1 - max(0, t - .6) / .4;
      c.saveLayer(Rect.fromCircle(center: o, radius: 150), Paint()..color = Color.fromRGBO(255, 255, 255, a.clamp(0, 1)));
      paintPower(c, Rect.fromCenter(center: o, width: w, height: w), Power.shield);
      c.restore();
    });
    ring(o, k, 130);
    burst(o, k, n: 34, speed: 300);
  }

  void domination(Offset o, double r) {
    for (var i = 0; i < 3; i++) {
      ring(o, C.gold, r, dur: .8, width: 26, delay: i * .13);
    }
    shapeFx(.9, (c, t) {
      for (var i = 0; i < 12; i++) {
        final a = i * pi / 6 + t * .6, l = r * .75 * Curves.easeOut.transform(t);
        c.drawPath(Path()..addPolygon([o, o + Offset(cos(a - .07), sin(a - .07)) * l, o + Offset(cos(a + .07), sin(a + .07)) * l], true), fill(C.gold.withValues(alpha: .28 * (1 - t))));
      }
    });
    burst(o, C.gold, n: 60, speed: 420, size: 5, life: 1.1, kind: Bit.star);
    jolt(.6);
  }

  void chaos(Offset o, double r) {
    shapeFx(1.1, (c, t) {
      final a = sin(t * pi), w = r * 1.5 * Curves.easeOut.transform(min(1, t * 1.6));
      c.saveLayer(Rect.fromCircle(center: o, radius: r), Paint()..color = Color.fromRGBO(255, 255, 255, a * .9));
      paintVortex(
        c,
        Rect.fromCenter(center: o, width: w, height: w),
        colors: const [Color(0xFFF03CC8), C.violet, C.blue],
        turn: t * 9,
      );
      c.restore();
    });
    final n = (70 * app.settings.fx).round();
    for (var i = 0; i < n; i++) {
      final a = _rng.nextDouble() * 2 * pi, d = r * (.5 + _rng.nextDouble() * .6);
      _ps.add(
        _Particle(Bit.dot, o + Offset(cos(a), sin(a)) * d, Offset.zero, [C.violet, C.red, C.blue, const Color(0xFFF03CC8)][i % 4], .7 + _rng.nextDouble() * .5, 3 + _rng.nextDouble() * 4, swirl: o),
      );
    }
    jolt(.8);
  }

  void block(Offset o) {
    shapeFx(.8, (c, t) {
      final e = Curves.bounceOut.transform(min(1, t * 2)), w = 80 + 60 * (1 - e);
      c.saveLayer(Rect.fromCircle(center: o, radius: 120), Paint()..color = Color.fromRGBO(255, 255, 255, (1 - max(0, t - .6) / .4).clamp(0, 1)));
      paintPower(c, Rect.fromCenter(center: o, width: w, height: w), Power.block);
      c.restore();
    });
    ring(o, const Color(0xFFB9C4DE), 90, delay: .18);
    burst(o, const Color(0xFFB9C4DE), n: 22, speed: 220);
  }

  void reverse(Offset o, double r, int dir) => shapeFx(.75, (c, t) {
    const k = Color(0xFFB05CFF);
    final turn = dir * Curves.easeInOut.transform(t) * 2 * pi, a = sin(t * pi);
    for (var i = 0; i < 3; i++) {
      final s = turn + i * 2 * pi / 3;
      c.drawArc(Rect.fromCircle(center: o, radius: r), s, 1.3, false, line(k.withValues(alpha: a), 10));
      final tip = s + (dir > 0 ? 1.4 : -.1), q = o + Offset(cos(tip), sin(tip)) * r, d = tip + dir * pi / 2;
      c.drawPath(
        Path()..addPolygon([
          for (final (l, b) in const [(20.0, 0.0), (15.0, 2.3), (15.0, -2.3)]) q + Offset(cos(d + b), sin(d + b)) * l,
        ], true),
        fill(k.withValues(alpha: a)),
      );
    }
  });

  void combo(Offset o, int n, Color c) {
    ring(o, c, 70.0 + n * 26, width: 8.0 + n * 3);
    burst(o, c, n: 14 * n, speed: 190.0 + n * 50, size: 3.0 + n * .6, kind: n == 4 ? Bit.star : Bit.spark);
    if (n == 4) jolt(.7);
  }

  /// Pluie (ou montée) d'objets sur tout l'écran.
  void _rain(Size s, Bit kind, List<Color> cols, {int n = 120, double speed = 150, bool up = false, double size = 8, double g = 30}) {
    for (var i = 0; i < (n * app.settings.fx).round(); i++) {
      _ps.add(
        _Particle(
          kind,
          Offset(_rng.nextDouble() * s.width, up ? s.height + 20 + _rng.nextDouble() * s.height * .7 : -20 - _rng.nextDouble() * s.height * .7),
          Offset((_rng.nextDouble() - .5) * 80, (up ? -1 : 1) * speed * (.7 + _rng.nextDouble() * .6)),
          cols[i % cols.length],
          up ? 4 : 4.8,
          size * (.6 + _rng.nextDouble() * .8),
          g: up ? -g : g,
          spin: 1 + _rng.nextDouble() * 4,
        ),
      );
    }
    _wake();
  }

  /// Effet de victoire équipé par le gagnant.
  void victory(String id, Size s) {
    final o = Offset(s.width / 2, s.height * .34), many = app.settings.fx;
    switch (id) {
      case 'stars':
        for (var i = 0; i < 6; i++) {
          Timer(Duration(milliseconds: 260 * i), () {
            if (_dead) return;
            burst(
              Offset(s.width * (.15 + _rng.nextDouble() * .7), s.height * (.12 + _rng.nextDouble() * .35)),
              [C.gold, C.blue, C.violet][i % 3],
              n: 34,
              speed: 240,
              size: 7,
              life: 1.3,
              kind: Bit.star,
              g: 120,
            );
          });
        }
      case 'lightning':
        for (var i = 0; i < 5; i++) {
          Timer(Duration(milliseconds: 300 * i), () {
            if (_dead) return;
            final x = s.width * (.1 + _rng.nextDouble() * .8);
            final pts = [for (var j = 0; j <= 9; j++) Offset(x + (_rng.nextDouble() - .5) * 90, j * s.height * .07)];
            shapeFx(.35, (c, t) {
              final p = Path()..addPolygon(pts, false);
              c
                ..drawPath(p, line(const Color(0xFF7FD6FF).withValues(alpha: (1 - t) * .5), 18))
                ..drawPath(p, line(Colors.white.withValues(alpha: 1 - t), 5));
            });
            flash(s, const Color(0xFF7FD6FF), dur: .25, alpha: .5);
            burst(pts.last, const Color(0xFF7FD6FF), n: 26);
          });
        }
      case 'embers':
        for (var i = 0; i < (150 * many).round(); i++) {
          _ps.add(
            _Particle(
              Bit.ember,
              Offset(_rng.nextDouble() * s.width, s.height + _rng.nextDouble() * 260),
              Offset((_rng.nextDouble() - .5) * 70, -230 - _rng.nextDouble() * 260),
              [C.red, const Color(0xFFFF8A1F), C.gold][i % 3],
              2.4 + _rng.nextDouble() * 1.6,
              3 + _rng.nextDouble() * 5,
              g: -60,
            ),
          );
        }
        _wake();
      case 'hearts':
        _rain(s, Bit.heart, const [C.red, Color(0xFFFF7AA8), Colors.white], n: 90, up: true, speed: 170, size: 10);
      case 'snow':
        _rain(s, Bit.snow, const [Colors.white, Color(0xFFDDF4FF)], n: 150, speed: 70, size: 6, g: 10);
      case 'bubbles':
        _rain(s, Bit.bubble, const [Color(0xFFBFE6FF), Color(0xFFE8F6FF), Color(0xFFC78BFF)], n: 90, up: true, speed: 110, size: 11, g: 20);
      case 'petals':
        _rain(s, Bit.petal, const [Color(0xFFFFC2D6), Color(0xFFFF8FB8), Colors.white], n: 140, speed: 110, size: 12, g: 15);
      case 'cards':
        _rain(s, Bit.card, const [C.red, C.blue, C.green, C.gold], n: 70, speed: 230, size: 20, g: 60);
      case 'coins':
        for (var i = 0; i < 3; i++) {
          Timer(Duration(milliseconds: 350 * i), () {
            if (_dead) return;
            burst(Offset(s.width * (.3 + .2 * i), s.height * .9), C.gold, n: 45, speed: 620, size: 9, life: 2.6, kind: Bit.coin, g: 800, angle: -pi / 2, spread: 1.1);
          });
        }
      case 'fireworks':
        for (var i = 0; i < 7; i++) {
          Timer(Duration(milliseconds: 280 * i), () {
            if (_dead) return;
            final p = Offset(s.width * (.15 + _rng.nextDouble() * .7), s.height * (.12 + _rng.nextDouble() * .4)), k = [C.red, C.blue, C.gold, C.green, C.violet][i % 5];
            ring(p, k, 90, width: 6);
            burst(p, k, n: 60, speed: 340, size: 3.5, life: 1.4, g: 90);
            burst(p, Colors.white, n: 14, speed: 200, size: 4, life: 1.1, kind: Bit.star, g: 60);
          });
        }
      case 'goldrain':
        flash(s, C.gold, dur: .8, alpha: .35);
        _rain(s, Bit.coin, const [C.gold], n: 80, speed: 280, size: 9, g: 120);
        burst(o, C.gold, n: 50, speed: 380, size: 6, life: 1.4, kind: Bit.star, g: 60);
      case 'vortex':
        for (var i = 0; i < 3; i++) {
          Timer(Duration(milliseconds: 700 * i), () {
            if (!_dead) chaos(o, s.shortestSide * .55);
          });
        }
      default:
        for (var i = 0; i < (170 * many).round(); i++) {
          _ps.add(
            _Particle(
              Bit.confetti,
              Offset(_rng.nextDouble() * s.width, -20 - _rng.nextDouble() * s.height * .6),
              Offset((_rng.nextDouble() - .5) * 90, 150 + _rng.nextDouble() * 130),
              [C.red, C.blue, C.gold, C.green, C.violet][i % 5],
              4.5,
              6 + _rng.nextDouble() * 6,
              g: 30,
              spin: 3 + _rng.nextDouble() * 8,
            ),
          );
        }
        _wake();
    }
  }

  // ------------------------------------------------------------ Rendu

  void paint(Canvas c, {bool flights = true}) {
    if (flights) {
      for (final f in _flights) {
        if (f.t < f.delay) continue;
        final t = Curves.easeInOutCubic.transform(((f.t - f.delay) / f.dur).clamp(0, 1));
        final p = Offset.lerp(f.from, f.to, t)! - Offset(0, sin(t * pi) * f.arc), w = f.w0 + (f.w1 - f.w0) * t;
        c
          ..save()
          ..translate(p.dx, p.dy)
          ..rotate(f.turn * t);
        drawCard(
          c,
          Rect.fromCenter(center: Offset.zero, width: w, height: w / cardRatio),
          f.card,
          back: f.back,
          attack: f.attack,
        );
        c.restore();
      }
    }
    for (final s in _shapes) {
      if (s.t >= s.delay) s.draw(c, ((s.t - s.delay) / s.dur).clamp(0, 1));
    }
    for (final p in _ps) {
      final k = p.t / p.life, a = (k < .7 ? 1.0 : (1 - k) / .3).clamp(0.0, 1.0), col = p.color.withValues(alpha: a);
      switch (p.kind) {
        case Bit.dot:
          c.drawCircle(p.p, p.size * (1 - k * .5), fill(col));
        case Bit.ember:
          c
            ..drawCircle(p.p, p.size * 1.9, fill(p.color.withValues(alpha: a * .25)))
            ..drawCircle(p.p, p.size * (1 - k * .6), fill(col));
        case Bit.spark || Bit.bolt:
          c.drawLine(p.p, p.p - p.v * .045, line(col, p.size * (1 - k * .6)));
        case Bit.confetti:
          final s = sin(p.t * p.spin);
          c
            ..save()
            ..translate(p.p.dx + s * 10, p.p.dy)
            ..rotate(p.t * p.spin * .4)
            ..drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 1.7 * s.abs()), fill(col))
            ..restore();
        case Bit.heart:
          drawHeart(c, p.p + Offset(sin(p.t * p.spin) * 8, 0), p.size, col);
        case Bit.coin:
          c
            ..save()
            ..translate(p.p.dx, p.p.dy)
            ..scale(cos(p.t * p.spin * 2).abs().clamp(.15, 1).toDouble(), 1);
          drawCoin(c, Offset.zero, p.size);
          c.restore();
        case Bit.card:
          c
            ..save()
            ..translate(p.p.dx, p.p.dy)
            ..rotate(p.t * p.spin)
            ..drawRRect(RRect.fromRectXY(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 1.4), 2.5, 2.5), fill(Colors.white.withValues(alpha: a)))
            ..drawRRect(RRect.fromRectXY(Rect.fromCenter(center: Offset.zero, width: p.size * .78, height: p.size * 1.18), 2, 2), fill(col))
            ..restore();
        case Bit.petal:
          final s = sin(p.t * p.spin);
          c
            ..save()
            ..translate(p.p.dx + s * 14, p.p.dy)
            ..rotate(p.t * p.spin * .5)
            ..drawOval(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .55), fill(col))
            ..restore();
        case Bit.snow:
          drawFlake(c, p.p + Offset(sin(p.t * p.spin) * 10, 0), p.size, col);
        case Bit.bubble:
          c
            ..drawCircle(p.p, p.size, line(col, 1.5))
            ..drawCircle(p.p - Offset(p.size * .35, p.size * .35), p.size * .25, fill(Colors.white.withValues(alpha: a * .7)));
        case Bit.star:
          c
            ..save()
            ..translate(p.p.dx, p.p.dy)
            ..rotate(p.t * p.spin)
            ..drawPath(_star(p.size * (1 - k * .4)), fill(col))
            ..restore();
      }
    }
  }

  static Path _star(double r) => Path()..addPolygon([for (var i = 0; i < 8; i++) Offset(cos(i * pi / 4), sin(i * pi / 4)) * (i.isEven ? r * 1.5 : r * .45)], true);
}

class FxLayer extends StatelessWidget {
  const FxLayer(this.fx, {super.key});
  final Fx fx;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _FxPainter(fx)),
    ),
  );
}

class _FxPainter extends CustomPainter {
  _FxPainter(this.fx) : super(repaint: fx);
  final Fx fx;
  @override
  void paint(Canvas canvas, Size size) => fx.paint(canvas);
  @override
  bool shouldRepaint(_FxPainter o) => o.fx != fx;
}
