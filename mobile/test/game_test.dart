/// Vraies parties hors ligne, arbitre et bots compris, jouées dans l'écran de jeu.
/// Tout débordement ou exception fait échouer le test ; captures dans build/jeu.
library;

import 'dart:math';

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/core/session.dart';
import 'package:card_chaos/game/game_screen.dart';
import 'package:card_chaos/main.dart';
import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Future<(GameSession, GlobalKey)> open(WidgetTester t, RulesConfig cfg, Size size, {double scale = 1, bool calm = false}) async {
    setScreen(t, size);
    late GameSession s;
    await t.runAsync(() async {
      await bootApp(settings: {'reduceMotion': calm, 'textScale': scale});
      s = await GameSession.offline(cfg);
    });
    final k = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: k,
        child: CardChaos(home: GameScreen(s)),
      ),
    );
    return (s, k);
  }

  Future<void> end(WidgetTester t, GameSession s) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(s.close);
    await t.pump(const Duration(seconds: 30));
  }

  for (final seats in [2, 3, 4, 5, 6, 7, 8]) {
    for (final (tag, size, scale) in [('p', const Size(412, 892), 1.0), ('l', const Size(892, 412), 1.0), ('s', const Size(320, 568), 1.3)]) {
      testWidgets('$seats joueurs · $tag', (t) async {
        final (s, k) = await open(t, RulesConfig.preset(GameMode.classic, seats: seats), size, scale: scale);
        await live(t, 4200);
        await shot(t, find.byKey(k), 'jeu/table_${tag}_$seats');
        await end(t, s);
      });
    }
  }

  for (final (name, cfg, size) in [
    ('extreme', RulesConfig.preset(GameMode.extreme, seats: 4, rounds: 1), const Size(412, 892)),
    ('president', RulesConfig.preset(GameMode.president, seats: 4, rounds: 2), const Size(892, 412)),
    ('equipes', RulesConfig.preset(GameMode.teams, seats: 4, rounds: 1), const Size(360, 700)),
    ('survie', RulesConfig.preset(GameMode.survival, seats: 3), const Size(412, 892)),
  ]) {
    testWidgets('partie complète · $name', timeout: const Timeout(Duration(minutes: 9)), (t) async {
      final (s, k) = await open(t, cfg, size);
      final brain = BotBrain(BotLevel.hard, Random(7));
      var n = 0, acted = -1, seen = <String>{};
      for (var i = 0; i < 4000 && s.client.over == null; i++) {
        await live(t, 100);
        final v = s.client.view;
        if (v == null || v.version == acted) continue;
        final kind = v.mustReact
            ? 'reaction'
            : v.mustExchange
            ? 'tribut'
            : v.phase == Phase.turn
            ? (v.myTurn ? 'tour' : '')
            : v.phase.name;
        if (kind.isNotEmpty && seen.add('$kind${v.round}')) {
          await live(t, 900);
          await shot(t, find.byKey(k), 'jeu/${name}_${n++}_$kind');
        }
        final a = brain.decide(v);
        if (a == null) continue;
        acted = v.version;
        await live(t, 700);
        s.client.act(a);
      }
      expect(s.client.over, isNotNull, reason: 'partie terminée');
      await live(t, 4500);
      await shot(t, find.byKey(k), 'jeu/${name}_z_fin');
      expect(app.profile.history, isNotEmpty);
      expect(app.profile.history.first.mode, cfg.mode.name);
      await end(t, s);
    });
  }
}
