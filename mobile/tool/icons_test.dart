/// Exporte les icônes Android depuis le dessin vectoriel du jeu : `flutter test tool/icons_test.dart`.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:card_chaos/ui/art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers.dart';

void main() => testWidgets('icônes', (t) async {
  await t.runAsync(loadFonts);
  Future<void> png(String path, int px, void Function(Canvas, Rect) f) async {
    final r = Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble());
    final img = rasterize(r.size, (c) => f(c, r));
    final d = await t.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png));
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  }

  void bg(Canvas c, Rect r) {
    c
      ..drawRect(r, grad(r, const [Color(0xFF26346B), Color(0xFF151B36), Color(0xFF2A1140)], a: Alignment.topLeft, b: Alignment.bottomRight))
      ..drawCircle(
        r.center,
        r.width * .42,
        Paint()..shader = RadialGradient(colors: [C.violet.withValues(alpha: .55), C.violet.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: r.center, radius: r.width * .42)),
      );
  }

  // Silhouette blanche : contour de carte et tourbillon, sans fond plein.
  void white(Canvas c, Rect r, double k) {
    final b = Rect.fromCenter(center: r.center, width: r.width * k, height: r.width * k);
    final card = Rect.fromCenter(center: Offset.zero, width: b.width * .64, height: b.width * .92);
    c
      ..save()
      ..translate(b.center.dx, b.center.dy)
      ..rotate(-.16)
      ..drawRRect(
        RRect.fromRectXY(card, b.width * .13, b.width * .13),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b.width * .07
          ..color = Colors.white,
      )
      ..restore()
      ..saveLayer(r, Paint()..colorFilter = const ColorFilter.mode(Colors.white, BlendMode.srcIn));
    paintVortex(c, b.deflate(b.width * .22));
    c
      ..drawCircle(b.center, b.width * .06, Paint()..color = Colors.white)
      ..restore();
  }

  const res = 'android/app/src/main/res';
  for (final (d, k) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
    final full = (108 * k).round();
    await png('$res/mipmap-$d/ic_launcher_background.png', full, bg);
    await png('$res/mipmap-$d/ic_launcher_foreground.png', full, (c, r) => paintMark(c, Rect.fromCenter(center: r.center, width: r.width * .6, height: r.width * .6)));
    await png('$res/mipmap-$d/ic_launcher_mono.png', full, (c, r) => white(c, r, .56));
    await png('$res/mipmap-$d/ic_launcher.png', (48 * k).round(), (c, r) {
      c
        ..save()
        ..clipRRect(RRect.fromRectXY(r, r.width * .22, r.width * .22));
      bg(c, r);
      paintMark(c, r.deflate(r.width * .12));
      c.restore();
    });
    await png('$res/drawable-$d/ic_notify.png', (24 * k).round(), (c, r) => white(c, r, .96));
  }
  await png('../assets/icone-512.png', 512, (c, r) {
    bg(c, r);
    paintMark(c, r.deflate(60));
  });
  await png('../assets/symbole-1024.png', 1024, (c, r) => paintMark(c, r.deflate(20)));
  final logo = rasterize(const Size(1600, 864), (c) => paintLogo(c, const Size(1600, 864)));
  final d = await t.runAsync(() => logo.toByteData(format: ui.ImageByteFormat.png));
  File('../assets/logo.png').writeAsBytesSync(d!.buffer.asUint8List());
});
