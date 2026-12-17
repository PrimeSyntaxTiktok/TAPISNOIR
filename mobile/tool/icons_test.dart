/// Exporte les icônes Android depuis le dessin vectoriel du jeu : `flutter test tool/icons_test.dart`.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'dart:typed_data';

import 'package:card_chaos/ui/art.dart';
import 'package:card_chaos/ui/deck.dart';
import 'package:chaos_engine/chaos_engine.dart' show Pip;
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
      ..drawRect(r, Paint()..shader = const RadialGradient(colors: [Color(0xFF256B47), Color(0xFF123A27), Color(0xFF071710)], stops: [0, .6, 1]).createShader(r))
      ..drawCircle(
        r.center,
        r.width * .4,
        Paint()..shader = RadialGradient(colors: [const Color(0xFFF2C552).withValues(alpha: .22), const Color(0x00F2C552)]).createShader(Rect.fromCircle(center: r.center, radius: r.width * .4)),
      );
  }

  // Silhouette blanche : contour de carte et pique, sans fond plein.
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
      ..restore();
    paintPip(c, b.deflate(b.width * .25), Pip.spade, color: Colors.white);
  }

  // Icône complète aux coins arrondis.
  void round(Canvas c, Rect r) {
    c
      ..save()
      ..clipRRect(RRect.fromRectXY(r, r.width * .22, r.width * .22));
    bg(c, r);
    paintMark(c, r.deflate(r.width * .12));
    c.restore();
  }

  Future<Uint8List> bytes(int px, void Function(Canvas, Rect) f) async {
    final r = Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble());
    final d = await t.runAsync(() => rasterize(r.size, (c) => f(c, r)).toByteData(format: ui.ImageByteFormat.png));
    return d!.buffer.asUint8List();
  }

  const res = 'android/app/src/main/res';
  for (final (d, k) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
    final full = (108 * k).round();
    await png('$res/mipmap-$d/ic_launcher_background.png', full, bg);
    await png('$res/mipmap-$d/ic_launcher_foreground.png', full, (c, r) => paintMark(c, Rect.fromCenter(center: r.center, width: r.width * .6, height: r.width * .6)));
    await png('$res/mipmap-$d/ic_launcher_mono.png', full, (c, r) => white(c, r, .56));
    await png('$res/mipmap-$d/ic_launcher.png', (48 * k).round(), round);
    await png('$res/drawable-$d/ic_notify.png', (24 * k).round(), (c, r) => white(c, r, .96));
  }
  await png('../assets/icone-512.png', 512, (c, r) {
    bg(c, r);
    paintMark(c, r.deflate(60));
  });
  await png('../assets/symbole-1024.png', 1024, (c, r) => paintMark(c, r.deflate(20)));
  // Navigateur : icône arrondie, et pleine pour les écrans d'accueil qui découpent eux-mêmes.
  await png('web/icone.png', 512, round);
  await png('web/icone-192.png', 192, round);
  await png('web/icone-pleine.png', 512, (c, r) {
    bg(c, r);
    paintMark(c, r.deflate(r.width * .2));
  });
  // Windows : un .ico de plusieurs tailles, chacune en PNG.
  final sizes = [16, 24, 32, 48, 64, 128, 256], pngs = [for (final s in sizes) await bytes(s, round)];
  final ico = BytesBuilder()
    ..add(
      (ByteData(6)
            ..setUint16(2, 1, Endian.little)
            ..setUint16(4, sizes.length, Endian.little))
          .buffer
          .asUint8List(),
    );
  var at = 6 + 16 * sizes.length;
  for (var i = 0; i < sizes.length; i++) {
    final e = ByteData(16)
      ..setUint8(0, sizes[i] % 256)
      ..setUint8(1, sizes[i] % 256)
      ..setUint16(4, 1, Endian.little)
      ..setUint16(6, 32, Endian.little)
      ..setUint32(8, pngs[i].length, Endian.little)
      ..setUint32(12, at, Endian.little);
    ico.add(e.buffer.asUint8List());
    at += pngs[i].length;
  }
  for (final p in pngs) {
    ico.add(p);
  }
  File('../desktop/build/icon.ico').writeAsBytesSync(ico.toBytes());
  final logo = rasterize(const Size(1600, 864), (c) => paintLogo(c, const Size(1600, 864)));
  final d = await t.runAsync(() => logo.toByteData(format: ui.ImageByteFormat.png));
  File('../assets/logo.png').writeAsBytesSync(d!.buffer.asUint8List());
});
