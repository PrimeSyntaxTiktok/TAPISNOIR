/// Les vrais jeux joués dans l'écran de partie, sur téléphone et sur PC.
/// Tout débordement ou exception fait échouer le test ; captures dans build/jeu.
library;

import 'dart:math';

import 'package:card_chaos/core/session.dart';
import 'package:card_chaos/game/game_screen.dart';
import 'package:card_chaos/main.dart';
import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  for (final (mode, seats) in [
    (GameMode.quinze, 4),
    (GameMode.pres, 4),
    (GameMode.huit, 3),
    (GameMode.menteur, 4),
    (GameMode.bataille, 3),
    (GameMode.chevaux, 4),
    (GameMode.belote, 4),
    (GameMode.dame, 4),
    (GameMode.rami, 3),
    (GameMode.puissance4, 2),
    (GameMode.dames, 2),
    (GameMode.reversi, 2),
    (GameMode.morpion, 2),
    (GameMode.navale, 2),
    (GameMode.yams, 3),
  ]) {
    for (final (tag, size) in [('p', const Size(412, 892)), ('l', const Size(1280, 720))]) {
      testWidgets('${mode.name} · $tag', timeout: const Timeout(Duration(minutes: 4)), (t) async {
        setScreen(t, size);
        late GameSession s;
        await t.runAsync(() async {
          await bootApp(settings: {'reduceMotion': false});
          s = await GameSession.offline(RulesConfig.preset(mode, seats: seats));
        });
        final k = GlobalKey();
        await t.pumpWidget(
          RepaintBoundary(
            key: k,
            child: CardChaos(home: GameScreen(s)),
          ),
        );
        final brain = BotBrain(BotLevel.hard, Random(3));
        var acted = -1, n = 0, after = 0;
        final clock = Stopwatch()..start();
        while (clock.elapsedMilliseconds < 45000 && s.client.over == null) {
          await live(t, 150);
          final v = s.client.view;
          if (v == null || v.version == acted) continue;
          final mine = v.myTurn || v.mustExchange || v.canDoubt;
          if (!mine) continue;
          if (n < 4 && clock.elapsedMilliseconds > n * 9000) {
            await live(t, 600);
            await shot(t, find.byKey(k), 'jeu/vrai_${mode.name}_${tag}_${n++}');
          }
          final a = brain.decide(v);
          if (a == null) continue;
          acted = v.version;
          await live(t, 400);
          s.client.act(a);
          if (after < 2 && clock.elapsedMilliseconds > 6000 + after * 12000) {
            await live(t, 850);
            await shot(t, find.byKey(k), 'jeu/vrai_${mode.name}_${tag}_a${after++}');
          }
        }
        await live(t, 1200);
        await shot(t, find.byKey(k), 'jeu/vrai_${mode.name}_${tag}_z');
        await t.pumpWidget(const SizedBox());
        await t.runAsync(s.close);
        await t.pump(const Duration(seconds: 30));
      });
    }
  }
}
