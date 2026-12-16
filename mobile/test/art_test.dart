/// Planches d'illustrations : `flutter test test/art_test.dart` écrit des PNG dans build/art.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/ui/art.dart';
import 'package:card_chaos/ui/cards.dart';
import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('planche des dessins', (tester) async {
    await loadFonts();
    app.settings = Settings({'lang': 'fr'});
    Future<void> sheet(String name, Size s, void Function(Canvas) f) async {
      final img = rasterize(s, f);
      final data = await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png));
      File('build/art/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    }

    await sheet('symboles', const Size(1400, 900), (c) {
      c.drawRect(const Rect.fromLTWH(0, 0, 1400, 900), fill(C.bg2));
      paintLogo(c, const Size(400, 208));
      paintMark(c, const Rect.fromLTWH(430, 10, 180, 180));
      for (final s in Suit.values) {
        paintSuit(c, Rect.fromLTWH(640 + s.index * 110, 20, 90, 90), s, color: suitColor(s));
      }
      for (final p in Power.values) {
        paintPower(c, Rect.fromLTWH(20 + p.index * 120, 240, 100, 100), p);
      }
      for (var i = 0; i < 8; i++) {
        paintTitle(c, Rect.fromLTWH(20 + i * 120, 370, 90, 90), i);
        paintDivision(c, Rect.fromLTWH(20 + i * 120, 480, 100, 100), i);
      }
      var i = 0;
      const frames = ['plain', 'blue', 'violet', 'spikes', 'laurel', 'flame', 'crown'];
      for (final a in cosmetics.where((x) => x.kind == CosmeticKind.avatar)) {
        final r = Rect.fromLTWH(30 + i % 10 * 135, 620 + i ~/ 10 * 140, 90, 90);
        paintAvatar(c, r, a.id);
        paintFrame(c, r, frames[i % 7]);
        i++;
      }
      i = 0;
      for (final a in cosmetics.where((x) => x.kind == CosmeticKind.emote)) {
        paintEmote(c, Rect.fromLTWH(1000 + i % 4 * 95, 240 + i ~/ 4 * 95, 80, 80), a.id);
        i++;
      }
    });
    final cards = [
      for (final s in Suit.values) ...[GameCard.number(1, s, 6 + s.index), GameCard.number(2, s, 12 - s.index)],
      for (final p in Power.values) GameCard.power(3, p),
    ];
    final backs = cosmetics.where((x) => x.kind == CosmeticKind.back).toList();
    await tester.binding.setSurfaceSize(const Size(1300, 900));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: const Key('s'),
          child: ColoredBox(
            color: C.bg2,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in cards) CardView(card: c, width: 130),
                for (final b in backs) CardView(back: b.id, width: 130),
              ],
            ),
          ),
        ),
      ),
    );
    await shot(tester, find.byKey(const Key('s')), 'art/cartes');
    final tables = cosmetics.where((x) => x.kind == CosmeticKind.table).toList();
    await sheet('tapis', const Size(1300, 720), (c) {
      for (var i = 0; i < tables.length; i++) {
        c
          ..save()
          ..translate(i % 5 * 260.0, i ~/ 5 * 360.0)
          ..clipRect(const Rect.fromLTWH(0, 0, 255, 355));
        paintTable(c, const Size(255, 355), tables[i].id);
        c.restore();
      }
    });
  });
}
