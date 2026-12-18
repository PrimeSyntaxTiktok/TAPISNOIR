/// Inviter un ami : section du salon, liste d'amis, choix du jeu.
library;

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/core/cloud.dart';
import 'package:card_chaos/core/session.dart';
import 'package:card_chaos/main.dart';
import 'package:card_chaos/screens/lobby.dart';
import 'package:card_chaos/screens/play.dart';
import 'package:card_chaos/screens/social.dart';
import 'package:card_chaos/ui/widgets.dart';
import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Friend friend(String uid, String name, String avatar, String status) => Friend(PublicProfile(uid, {'n': name, 'av': avatar, 'lv': 12}))..status = status;

  void friends() {
    app.cloud
      ..state = CloudState.ready
      ..friends = {
        for (final f in [friend('a', 'Zoé', 'cat', 'off'), friend('b', 'Lina', 'owl', 'on'), friend('c', 'Hugo', 'wolf', 'game'), friend('d', 'Mehdi', 'fox', 'room')]) f.profile.uid: f,
      };
  }

  Future<GlobalKey> open(WidgetTester t, Widget home, Size size) async {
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

  for (final (name, size) in [('tel', const Size(412, 892)), ('pc', const Size(1440, 900))]) {
    testWidgets('salon : amis à inviter ($name)', (t) async {
      late GameSession s;
      await t.runAsync(() async {
        await bootApp();
        s = await GameSession.hostLan(RulesConfig.preset(GameMode.quinze));
      });
      friends();
      s.invited.add('c');
      final k = await open(t, Screen(title: 'Salon', child: FriendInvites(s)), size);
      expect(find.text('INVITER DES AMIS'), findsOneWidget);
      expect(find.text('Inviter'), findsNWidgets(3));
      expect(find.text('Invité'), findsOneWidget);
      // En ligne d'abord, hors ligne en dernier.
      expect(t.getTopLeft(find.text('Mehdi')).dy, lessThan(t.getTopLeft(find.text('Lina')).dy));
      expect(t.getTopLeft(find.text('Hugo')).dy, lessThan(t.getTopLeft(find.text('Zoé')).dy));
      await shot(t, find.byKey(k), 'invite/salon_$name');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(s.close);
      await t.pump(const Duration(seconds: 30));
    });

    testWidgets('liste d’amis : inviter puis choisir le jeu ($name)', (t) async {
      await t.runAsync(bootApp);
      friends();
      expect(session, isNull);
      final k = await open(t, const FriendsScreen(), size);
      await shot(t, find.byKey(k), 'invite/amis_$name');
      await t.tap(find.byIcon(Icons.sports_esports_rounded).first);
      await live(t, 600);
      expect(find.byType(ModePicker), findsOneWidget);
      await shot(t, find.byKey(k), 'invite/jeu_$name');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
