/// Ouvre chaque écran en portrait, paysage, petit téléphone, texte agrandi et sur PC.
/// Le moindre débordement fait échouer le test ; les captures vont dans build/ecrans.
library;

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/core/native.dart';
import 'package:card_chaos/main.dart';
import 'package:card_chaos/screens/account.dart';
import 'package:card_chaos/screens/boot.dart';
import 'package:card_chaos/screens/cup.dart';
import 'package:card_chaos/screens/home.dart';
import 'package:card_chaos/screens/play.dart';
import 'package:card_chaos/screens/profile.dart';
import 'package:card_chaos/screens/rewards.dart';
import 'package:card_chaos/screens/rules.dart';
import 'package:card_chaos/screens/settings.dart';
import 'package:card_chaos/screens/shop.dart';
import 'package:card_chaos/screens/social.dart';
import 'package:card_chaos/screens/tutorial.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

final screens = <String, Widget Function()>{
  'intro': () => const IntroScreen(),
  'profil_creation': () => const ProfileSetup(),
  'accueil': () => const HomeScreen(),
  'hors_ligne': () => const OfflineScreen(),
  'creer': () => const CreateRoomScreen(),
  'en_ligne': () => const OnlineScreen(),
  'rejoindre': () => const JoinScreen(),
  'compte': () => const AccountScreen(),
  'connexion': () => const LoginScreen(),
  'oubli': () => const ResetScreen('a@b.fr'),
  'profil': () => const ProfileScreen(),
  'classements': () => const BoardsScreen(),
  'amis': () => const FriendsScreen(),
  'notifications': () => const NotificationsScreen(),
  'boutique': () => const ShopScreen(),
  'style': () => const InventoryScreen(),
  'recompenses': () => const RewardsScreen(),
  'coupe': () => const CupScreen(),
  'regles': () => const RulesScreen(),
  'reglages': () => const SettingsScreen(),
  'confidentialite': () => const PrivacyScreen(),
  'mise_a_jour': () => const UpdateScreen(),
  'bloque': () => const BlockedScreen(update: true),
  'tutoriel': () => const TutorialScreen(),
};

void main() {
  setUpAll(loadFonts);
  for (final (tag, size, scale, lang) in [
    ('portrait', const Size(412, 892), 1.0, 'fr'),
    ('paysage', const Size(892, 412), 1.0, 'fr'),
    ('petit', const Size(320, 568), 1.3, 'fr'),
    ('anglais', const Size(360, 740), 1.15, 'en'),
    ('tablette', const Size(800, 1280), 1.0, 'fr'),
    ('pc', const Size(1440, 860), 1.0, 'fr'),
    ('pc_petit', const Size(960, 560), 1.15, 'en'),
    ('pc_grand', const Size(1920, 1080), 1.0, 'fr'),
  ]) {
    for (final e in screens.entries) {
      testWidgets('${e.key} · $tag', (t) async {
        setScreen(t, size);
        Native.pc = tag.startsWith('pc');
        addTearDown(() => Native.pc = false);
        await t.runAsync(() => bootApp(settings: {'lang': lang, 'textScale': scale}));
        if (app.savedGame != null) app.savedGame = null;
        final k = GlobalKey();
        await t.pumpWidget(
          RepaintBoundary(
            key: k,
            child: CardChaos(home: e.value()),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 120));
        }
        await shot(t, find.byKey(k), 'ecrans/${tag}_${e.key}');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 30));
      });
    }
  }
}
