/// Accueil.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/cloud.dart';
import '../core/native.dart';
import '../core/session.dart';
import '../core/updater.dart';
import '../game/game_screen.dart';
import '../game/parts.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'play.dart';
import 'profile.dart';
import 'rewards.dart';
import 'settings.dart';
import 'shop.dart';
import 'social.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  bool _hideNews = false;

  @override
  void initState() {
    super.initState();
    if (!app.settings.reduceMotion) unawaited(_spin.repeat());
    app.pendingJoin.addListener(_link);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    app.pendingJoin.removeListener(_link);
    _spin.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (app.pendingJoin.value != null) return _link();
    if (Native.iosBrowser && !app.settings.iosTip) {
      app.settings.set('iosTip', true);
      return iosInstall(context);
    }
    final last = GameSession.lastRoom;
    if (!mounted || last == null || session != null) return;
    final ok = await confirm(context, tr('Reprendre la partie en ligne ?', 'Resume your online game?'), tr('Reprendre', 'Resume'), color: C.blue, text: last);
    if (ok && mounted) {
      await joinRoom(context, last);
    } else {
      app.store('room', null);
    }
  }

  void _link() {
    final code = app.pendingJoin.value;
    if (code == null || !mounted || session != null) return;
    app.pendingJoin.value = null;
    unawaited(joinRoom(context, code));
  }

  Future<void> _resume() async {
    final s = app.savedGame;
    if (s == null) return;
    try {
      final g = await GameSession.offline(RulesConfig.fromJson(s['cfg'] as Map), restore: s);
      if (mounted) await go(context, GameScreen(g));
    } on Object {
      app.savedGame = null; // sauvegarde d'une ancienne version
      toast(tr('Sauvegarde illisible.', 'Unreadable save.'));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Backdrop(
      child: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([app, app.cloud, updater]),
          builder: (_, _) => LayoutBuilder(
            builder: (_, box) {
              if (pcNav.shown) return _pc(box);
              final wide = box.maxWidth > box.maxHeight * 1.05;
              final logo = AnimatedBuilder(
                animation: _spin,
                builder: (_, _) => LogoView(width: wide ? min(box.maxWidth * .4, box.maxHeight * .95) : min(box.maxWidth * .84, box.maxHeight * .5), turn: _spin.value * 2 * pi),
              );
              final news = _news();
              if (wide) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Column(
                    children: [
                      _header(),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: Center(child: FittedBox(child: logo)),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Center(
                                child: SingleChildScrollView(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 460),
                                    child: Column(children: [?news, ..._main(compact: true)]),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: _dock()),
                    ],
                  ),
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      children: [
                        _header(),
                        ?news,
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(child: FittedBox(child: logo)),
                          ),
                        ),
                        ..._main(),
                        const SizedBox(height: 14),
                        _dock(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _pc(BoxConstraints box) {
    final now = DateTime.now(), c = app.cloud;
    final friends = c.friends.values.toList()..sort((a, b) => (a.status == 'off' ? 1 : 0) - (b.status == 'off' ? 1 : 0));
    final button = box.maxHeight > 760 ? 64.0 : 54.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _news() ?? const SizedBox()),
              const SizedBox(width: 16),
              Panel(cut: 10, pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), color: const Color(0xFF1B2440), onTap: () => pcNav.open('shop'), child: Coins(app.profile.coins)),
              const SizedBox(width: 10),
              IconBtn(Icons.notifications_rounded, () => go(context, const NotificationsScreen()), label: 'Notifications', badge: c.alerts),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedBuilder(
                                animation: _spin,
                                builder: (_, _) => LogoView(width: 640, turn: _spin.value * 2 * pi),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (app.savedGame != null) ...[
                            SizedBox(
                              width: 440,
                              child: Btn(tr('REPRENDRE LA PARTIE', 'RESUME GAME'), _resume, icon: Icons.history_rounded, color: C.gold, height: button, size: 18),
                            ),
                            const SizedBox(height: 12),
                          ],
                          SizedBox(
                            width: 440,
                            child: Pulse(
                              child: Btn(tr('JOUER', 'PLAY'), () => pcNav.open('play'), size: 40, height: button * 1.4, color: C.red, icon: Icons.play_arrow_rounded),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              for (final (i, (t, k, f)) in [
                                (tr('PARTIE PRIVÉE', 'PRIVATE GAME'), C.violet, () => go(context, const CreateRoomScreen())),
                                (tr('REJOINDRE', 'JOIN'), C.blue, () => go(context, const JoinScreen())),
                                (tr('HORS LIGNE', 'OFFLINE'), const Color(0xFF12976A), () => go(context, const OfflineScreen())),
                              ].indexed)
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: i == 0 ? 0 : 12),
                                    child: Btn(t, f, height: button, size: 17, color: k),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (box.maxWidth > 980) ...[
                  const SizedBox(width: 32),
                  SizedBox(
                    width: 340,
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Section(tr('DÉFIS DU JOUR', 'DAILY QUESTS')),
                            for (final c in dailyChallenges(now)) ChallengeTile(c),
                            Section(tr('AMIS', 'FRIENDS')),
                            if (!c.online)
                              Btn(tr('Se connecter', 'Sign in'), () => go(context, const AccountScreen()), icon: Icons.person_rounded, color: C.panel2)
                            else if (friends.isEmpty)
                              Btn(tr('Ajouter des amis', 'Add friends'), () => pcNav.open('friends'), icon: Icons.person_add_rounded, color: C.panel2)
                            else
                              for (final f in friends.take(8)) FriendLine(f),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final p = app.profile, l = levelOf(p.xp);
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Panel(
                cut: 12,
                pad: const EdgeInsets.fromLTRB(6, 5, 12, 5),
                color: const Color(0xFF1B2440),
                onTap: () => go(context, const ProfileScreen()),
                child: LayoutBuilder(
                  builder: (_, b) => Row(
                    children: [
                      AvatarView(p.equipped['avatar']!, frame: p.equipped['frame']!, size: min(46, b.maxWidth)),
                      if (b.maxWidth > 105) const SizedBox(width: 9),
                      if (b.maxWidth > 105)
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
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Panel(cut: 10, pad: const EdgeInsets.symmetric(horizontal: 11, vertical: 12), color: const Color(0xFF1B2440), onTap: () => go(context, const ShopScreen()), child: Coins(p.coins)),
        const SizedBox(width: 8),
        IconBtn(Icons.notifications_rounded, () => go(context, const NotificationsScreen()), label: 'Notifications', badge: app.cloud.alerts),
        const SizedBox(width: 8),
        IconBtn(Icons.settings_rounded, () => go(context, const SettingsScreen()), label: tr('Réglages', 'Settings'), badge: updater.step == UpdateStep.available ? 1 : 0),
      ],
    );
  }

  Widget? _news() {
    final c = app.cloud;
    final t = c.state == CloudState.banned
        ? '${tr('Accès en ligne suspendu', 'Online access suspended')}${c.banReason.isEmpty ? '' : ' : ${c.banReason}'}'
        : c.maintenance
        ? tr('Maintenance : seul le jeu hors ligne est ouvert.', 'Maintenance: offline play only.')
        : _hideNews
        ? null
        : c.announcement ?? boostText();
    if (t == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Panel(
        cut: 10,
        color: const Color(0xFF3A2A12),
        border: C.gold,
        pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        onTap: () => setState(() => _hideNews = true),
        child: Row(
          children: [
            const Icon(Icons.campaign_rounded, color: C.gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(t, maxLines: 3, overflow: TextOverflow.ellipsis, style: body(14.5)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _main({bool compact = false}) {
    final h = compact ? 48.0 : 58.0;
    return [
      if (app.savedGame != null) ...[Btn(tr('REPRENDRE LA PARTIE', 'RESUME GAME'), _resume, icon: Icons.history_rounded, color: C.gold, height: h - 4, size: 17), const SizedBox(height: 10)],
      Pulse(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Btn(tr('JOUER', 'PLAY'), () => go(context, const OnlineScreen()), size: compact ? 30 : 38, height: compact ? 66 : 84, color: C.red, icon: Icons.play_arrow_rounded),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Btn(tr('PARTIE PRIVÉE', 'PRIVATE GAME'), () => go(context, const CreateRoomScreen()), height: h, size: 16, color: C.violet),
          ),
          const SizedBox(width: 10),
          Expanded(child: Btn(tr('REJOINDRE', 'JOIN'), () => go(context, const JoinScreen()), height: h, size: 16)),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: Btn(tr('HORS LIGNE', 'OFFLINE'), () => go(context, const OfflineScreen()), height: h, size: 16, color: const Color(0xFF12976A)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Btn(tr('AMIS', 'FRIENDS'), () => go(context, const FriendsScreen()), height: h, size: 16, color: C.panel2, icon: Icons.group_rounded),
          ),
        ],
      ),
    ];
  }

  Widget _dock() {
    return Row(
      children: [
        for (final (icon, t, n, f) in [
          (Icons.card_giftcard_rounded, tr('Défis', 'Quests'), claimCount(), () => go(context, const RewardsScreen())),
          (Icons.storefront_rounded, tr('Boutique', 'Shop'), 0, () => go(context, const ShopScreen())),
          (Icons.style_rounded, tr('Style', 'Style'), 0, () => go(context, const InventoryScreen())),
          (Icons.leaderboard_rounded, tr('Classement', 'Ranking'), 0, () => go(context, const BoardsScreen())),
          (Icons.emoji_events_rounded, tr('Coupe', 'Cup'), 0, () => openCup(context)),
        ])
          Expanded(
            child: Tap(
              onTap: f,
              label: t,
              child: Column(
                children: [
                  Badged(n, Icon(icon, size: 29, color: C.white)),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t, style: body(12.5, color: C.grey)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
