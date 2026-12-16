/// Cadre PC : barre latérale fixe à gauche, écrans du jeu à droite.
library;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/updater.dart';
import '../screens/play.dart';
import '../screens/profile.dart';
import '../screens/rewards.dart';
import '../screens/settings.dart';
import '../screens/shop.dart';
import '../screens/social.dart';
import 'art.dart';
import 'widgets.dart';

final PcNav pcNav = PcNav();

/// Suit les écrans ouverts, pour savoir quoi surligner et quand cacher la barre.
class PcNav extends NavigatorObserver with ChangeNotifier {
  final List<Route<dynamic>> _stack = [];
  String section = 'home';
  int _full = 0;

  /// Barre affichée : l'accueil prend alors sa forme PC.
  bool shown = false;

  bool get full => _full > 0;
  bool get popup => _stack.lastOrNull is PopupRoute;

  /// Une fenêtre qui ne se ferme pas d'elle-même bloque aussi la barre.
  bool get locked => switch (_stack.lastOrNull) {
    final PopupRoute<dynamic> r => !r.barrierDismissible,
    _ => false,
  };

  // Le navigateur prévient parfois pendant une construction : on attend la fin de l'image.
  void _later([VoidCallback? f]) => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      f?.call();
      notifyListeners();
    })
    ..ensureVisualUpdate();

  void _moved() {
    if (_stack.whereType<PageRoute<dynamic>>().length < 2) section = 'home';
    _later();
  }

  void fullScreen(int d) => _later(() => _full += d);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route);
    _moved();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => didRemove(route, previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _moved();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (newRoute != null && i >= 0) _stack[i] = newRoute;
    _moved();
  }

  /// Ouvre une rubrique à la place de la précédente.
  void open(String id) {
    final nav = navKey.currentState;
    if (nav == null || locked) return;
    nav.popUntil((r) => r.isFirst);
    if (id == 'cup') {
      openCup(nav.context);
    } else if (id != 'home') {
      go<void>(nav.context, switch (id) {
        'play' => const OnlineScreen(),
        'friends' => const FriendsScreen(),
        'quests' => const RewardsScreen(),
        'shop' => const ShopScreen(),
        'style' => const InventoryScreen(),
        'boards' => const BoardsScreen(),
        'profile' => const ProfileScreen(),
        _ => const SettingsScreen(),
      });
    }
    section = id;
    _later();
  }
}

/// Écran qui occupe toute la fenêtre : partie, salon, tutoriel, démarrage.
class FullScreen extends StatefulWidget {
  const FullScreen({super.key, required this.child});
  final Widget child;
  @override
  State<FullScreen> createState() => _FullScreenState();
}

class _FullScreenState extends State<FullScreen> {
  @override
  void initState() {
    super.initState();
    pcNav.fullScreen(1);
  }

  @override
  void dispose() {
    pcNav.fullScreen(-1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class PcShell extends StatelessWidget {
  const PcShell({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([pcNav, app, app.cloud, updater]),
    builder: (context, _) {
      final m = MediaQuery.of(context), s = m.size;
      final show = pcNav.shown = app.ready && app.settings.introDone && !updater.mandatory && !pcNav.full && s.width >= 900 && s.height >= 520;
      final w = !show
          ? 0.0
          : s.width < 1200
          ? 78.0
          : 226.0;
      return Row(
        children: [
          if (show)
            SizedBox(
              width: w,
              child: IgnorePointer(
                ignoring: pcNav.locked,
                child: Material(
                  color: const Color(0xFF0B0F1C),
                  child: _Side(wide: w > 100),
                ),
              ),
            ),
          Expanded(
            key: const ValueKey('page'),
            child: MediaQuery(
              data: m.copyWith(size: Size(s.width - w, s.height)),
              child: ClipRect(child: child),
            ),
          ),
        ],
      );
    },
  );
}

class _Side extends StatelessWidget {
  const _Side({required this.wide});
  final bool wide;

  Widget _item(String id, IconData icon, String t, {int badge = 0}) {
    final on = pcNav.section == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Panel(
        cut: 11,
        pad: EdgeInsets.symmetric(horizontal: wide ? 13 : 0, vertical: 10),
        color: on ? C.blue : const Color(0xFF0B0F1C),
        border: const Color(0x00000000),
        flat: !on,
        onTap: () => pcNav.open(id),
        child: Row(
          mainAxisAlignment: wide ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            Badged(badge, Icon(icon, size: 23, color: on ? C.white : C.grey, semanticLabel: wide ? null : t)),
            if (wide) ...[
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  t,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(15.5, color: on ? C.white : const Color(0xFFC3CBE2)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = app.profile, l = levelOf(p.xp), avatar = AvatarView(p.equipped['avatar']!, frame: p.equipped['frame']!, size: 46);
    return Container(
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Color(0x14FFFFFF))),
      ),
      padding: EdgeInsets.fromLTRB(wide ? 14 : 10, 16, wide ? 14 : 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            cut: 12,
            pad: EdgeInsets.all(wide ? 8 : 4),
            color: pcNav.section == 'profile' ? C.blue : const Color(0xFF1B2440),
            onTap: () => pcNav.open('profile'),
            child: !wide
                ? Center(child: avatar)
                : Row(
                    children: [
                      avatar,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: body(15.5, w: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text('${l.level}', style: display(14, color: C.gold)),
                                const SizedBox(width: 6),
                                Expanded(child: Bar(l.into / l.need, color: C.violet)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _item('home', Icons.home_rounded, tr('Accueil', 'Home')),
                  _item('play', Icons.play_arrow_rounded, tr('Jouer', 'Play')),
                  _item('friends', Icons.group_rounded, tr('Amis', 'Friends'), badge: app.cloud.requests.length),
                  _item('quests', Icons.card_giftcard_rounded, tr('Défis', 'Quests'), badge: claimCount()),
                  _item('shop', Icons.storefront_rounded, tr('Boutique', 'Shop')),
                  _item('style', Icons.style_rounded, 'Style'),
                  _item('boards', Icons.leaderboard_rounded, tr('Classement', 'Ranking')),
                  _item('cup', Icons.emoji_events_rounded, tr('Coupe', 'Cup')),
                ],
              ),
            ),
          ),
          _item('settings', Icons.settings_rounded, tr('Réglages', 'Settings'), badge: updater.step == UpdateStep.available || updater.step == UpdateStep.ready ? 1 : 0),
        ],
      ),
    );
  }
}

/// Touches utilisables pendant une partie.
class KeysPanel extends StatelessWidget {
  const KeysPanel({super.key});
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 18,
    runSpacing: 10,
    children: [
      for (final (k, t) in [
        ('1 – 9', tr('Choisir', 'Select')),
        ('← →', tr('Autre carte', 'Other card')),
        (tr('Entrée', 'Enter'), tr('Jouer', 'Play')),
        (tr('Espace', 'Space'), tr('Piocher, passer', 'Draw, pass')),
        ('C', 'Chaos !'),
        ('B', tr('Bouclier', 'Shield')),
        (tr('Échap', 'Esc'), tr('Menu, retour', 'Menu, back')),
        ('F11', tr('Plein écran', 'Full screen')),
        (tr('Clic droit', 'Right click'), tr('Détail d’une carte', 'Card details')),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: C.panel2, borderRadius: BorderRadius.circular(7)),
              child: Text(k, style: body(13)),
            ),
            const SizedBox(width: 8),
            Text(t, style: body(14, color: C.grey)),
          ],
        ),
    ],
  );
}
