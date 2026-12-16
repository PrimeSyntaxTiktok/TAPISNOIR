/// Parcours complets : tutoriel joué du début à la fin, coupe entière, salon Wi-Fi à deux appareils.
library;

import 'dart:math';

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/core/session.dart';
import 'package:card_chaos/game/game_screen.dart';
import 'package:card_chaos/main.dart';
import 'package:card_chaos/screens/cup.dart';
import 'package:card_chaos/screens/lobby.dart';
import 'package:card_chaos/screens/tutorial.dart';
import 'package:card_chaos/ui/cards.dart';
import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Future<GlobalKey> open(WidgetTester t, Widget home, [Size size = const Size(412, 892)]) async {
    setScreen(t, size);
    final k = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: k,
        child: CardChaos(home: home),
      ),
    );
    await live(t, 600);
    return k;
  }

  testWidgets('tutoriel : les quatorze étapes', (t) async {
    await t.runAsync(bootApp);
    final k = await open(t, const TutorialScreen());
    Finder card(int id) => find.byWidgetPredicate((w) => w is CardView && w.card?.id == id);
    Future<void> tap(Finder f) async {
      await t.tap(f.last);
      await live(t, 250);
    }

    Future<void> step(int n) async {
      for (var i = 0; i < 40 && find.text('$n/14').evaluate().isEmpty; i++) {
        await live(t, 100);
      }
      expect(find.text('$n/14'), findsOneWidget);
      await live(t, 400);
      await shot(t, find.byKey(k), 'parcours/tuto_${'$n'.padLeft(2, '0')}');
    }

    Future<void> play(List<int> ids) async {
      for (final i in ids) {
        await tap(card(i));
      }
      await tap(find.text('JOUER'));
    }

    await step(1);
    await tap(card(0));
    await step(2);
    await play([1]); // Bleu 5 sur rouge 7 : refusé, on reste sur l'étape.
    await live(t, 1200);
    expect(find.text('2/14'), findsOneWidget);
    await tap(card(1));
    await play([0]);
    await step(3);
    await play([2]);
    await step(4);
    await play([0, 1]);
    await step(5);
    await play([0, 1, 2]);
    await step(6);
    await play([0, 1, 2, 3]);
    await step(7);
    await tap(find.text('PASSER'));
    await step(8);
    await tap(find.text('PIOCHER'));
    await tap(find.text('JOUER'));
    await step(9);
    await play([0]);
    await step(10);
    await tap(find.text('BOUCLIER').last);
    await step(11);
    await play([0]);
    await step(12);
    await tap(find.text('CHAOS !'));
    await step(13);
    await play([1]);
    await step(14);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('coupe : du quart de finale au classement', timeout: const Timeout(Duration(minutes: 9)), (t) async {
    await t.runAsync(bootApp);
    final k = await open(t, const CupScreen());
    await shot(t, find.byKey(k), 'parcours/coupe_0');
    await t.tap(find.text('COMMENCER'));
    await live(t, 400);
    final brain = BotBrain(BotLevel.expert, Random(3));
    var stage = 0;
    while (find.text('NOUVELLE COUPE').evaluate().isEmpty) {
      await shot(t, find.byKey(k), 'parcours/coupe_${++stage}');
      expect(stage, lessThan(4));
      await t.tap(find.textContaining('JOUER ·'));
      await live(t, 1500);
      final s = session!;
      var acted = -1;
      for (var i = 0; i < 5000 && s.client.over == null; i++) {
        await live(t, 100);
        final v = s.client.view;
        if (v == null || v.version == acted) continue;
        final a = brain.decide(v);
        if (a == null) continue;
        acted = v.version;
        s.client.act(a);
      }
      expect(s.client.over, isNotNull);
      for (var i = 0; i < 80 && find.text('CONTINUER').evaluate().isEmpty; i++) {
        await live(t, 100);
      }
      await t.tap(find.text('CONTINUER'));
      await live(t, 1200);
    }
    await shot(t, find.byKey(k), 'parcours/coupe_fin');
    expect(app.profile.history.first.mode, 'tournament');
    expect(app.profile.history.length, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });

  testWidgets('salon Wi-Fi : invité, bots, départ, partie à deux appareils', timeout: const Timeout(Duration(minutes: 9)), (t) async {
    late GameSession s;
    late RoomClient guest;
    await t.runAsync(() async {
      await bootApp();
      s = await GameSession.hostLan(RulesConfig.preset(GameMode.classic, seats: 4, rounds: 1));
    });
    final k = await open(t, LobbyScreen(s));
    await shot(t, find.byKey(k), 'parcours/salon_1');
    await t.runAsync(() async {
      guest = RoomClient(LanLink('127.0.0.1:${s.server!.port}'), const PlayerCard(name: 'Lina', avatar: 'cat'));
    });
    for (var i = 0; i < 60 && !guest.joined; i++) {
      await live(t, 100);
    }
    expect(guest.joined, isTrue);
    await live(t, 600);
    expect(find.text('Lina'), findsWidgets);
    guest.send({'t': 'ready', 'v': true});
    await t.ensureVisible(find.text('AJOUTER UN BOT'));
    await live(t, 300);
    await t.tap(find.text('AJOUTER UN BOT'));
    await live(t, 700);
    expect(s.client.members.where((m) => m.isBot).length, 1);
    await shot(t, find.byKey(k), 'parcours/salon_2');
    await t.tap(find.textContaining('LANCER').last);
    await live(t, 2500);
    expect(find.byType(GameScreen), findsOneWidget);
    final brain = BotBrain(BotLevel.hard, Random(5));
    final acted = [-1, -1];
    for (var i = 0; i < 5000 && s.client.over == null; i++) {
      await live(t, 100);
      for (final (j, c) in [s.client, guest].indexed) {
        final v = c.view;
        if (v == null || v.version == acted[j]) continue;
        final a = brain.decide(v);
        if (a == null) continue;
        acted[j] = v.version;
        c.act(a);
      }
    }
    expect(s.client.over, isNotNull);
    expect(guest.over, isNotNull);
    expect(guest.over!['order'], s.client.over!['order']);
    await live(t, 4500);
    await shot(t, find.byKey(k), 'parcours/salon_3');
    await t.tap(find.text('RETOUR AU SALON'));
    await live(t, 1500);
    expect(find.byType(LobbyScreen), findsOneWidget);
    await shot(t, find.byKey(k), 'parcours/salon_4');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await guest.dispose();
      await s.close();
    });
    await t.pump(const Duration(seconds: 30));
  });
}
