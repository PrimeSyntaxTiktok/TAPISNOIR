/// Profil, statistiques, historique, succès et classements.
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'boot.dart';
import 'shop.dart';
import 'social.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0;
  bool _online = false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([app, app.cloud]),
    builder: (context, _) {
      final p = app.profile, l = levelOf(p.xp);
      return Screen(
        title: tr('Profil', 'Profile'),
        actions: [
          IconBtn(Icons.style_rounded, () => go(context, const InventoryScreen()), label: 'Style'),
          IconBtn(Icons.edit_rounded, () => app.cloud.online ? askName(context) : go<bool>(context, const ProfileSetup()), label: tr('Modifier', 'Edit')),
          IconBtn(Icons.manage_accounts_rounded, () => go(context, const AccountScreen()), label: tr('Compte', 'Account')),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileCard(
              name: p.name,
              avatar: p.equipped['avatar']!,
              frame: p.equipped['frame']!,
              title: p.equipped['title']!,
              banner: p.equipped['banner']!,
              level: l.level,
              xp: l.into / l.need,
              rating: p.rating,
              rankedGames: p.rankedGames,
              pid: app.cloud.pid,
            ),
            const SizedBox(height: 12),
            Choice({0: 'Stats', 1: tr('Historique', 'History'), 2: '${tr('Succès', 'Awards')} ${p.unlocked.length}/${achievements.length}'}, _tab, (v) => setState(() => _tab = v), height: 46),
            const SizedBox(height: 12),
            ...switch (_tab) {
              0 => _stats(p),
              1 => _history(p),
              _ => _awards(p),
            },
          ],
        ),
      );
    },
  );

  List<Widget> _stats(Profile p) {
    final m = _online ? p.online : p.offline;
    int v(String k) => m[k] ?? 0;
    final h = v('seconds') ~/ 3600, min = v('seconds') ~/ 60 % 60;
    return [
      Choice({false: tr('Hors ligne', 'Offline'), true: tr('En ligne', 'Online')}, _online, (x) => setState(() => _online = x), color: C.violet),
      const SizedBox(height: 10),
      StatGrid([
        ('${v('games')}', tr('Parties', 'Games')),
        ('${v('wins')}', tr('Victoires', 'Wins')),
        ('${(p.winRate(m) * 100).round()} %', tr('Réussite', 'Win rate')),
        (v('games') == 0 ? '—' : p.avgRank(m).toStringAsFixed(1), tr('Place moyenne', 'Average rank')),
        ('${v('bestStreak')}', tr('Série max', 'Best streak')),
        ('${h}h${min.toString().padLeft(2, '0')}', tr('Temps de jeu', 'Play time')),
        ('${v('played')}', tr('Cartes posées', 'Cards played')),
        ('${v('combos')}', tr('Combinaisons', 'Combos')),
        ('${v('quads')}', tr('Carrés', 'Quads')),
        ('${v('attacks')}', tr('Attaques', 'Attacks')),
        ('${v('podiums')}', tr('Podiums', 'Podiums')),
        ('${v('onlineGames')}', tr('En ligne', 'Online')),
        ('${v('tricks')}', tr('Plis', 'Tricks')),
        ('${v('reports')}', tr('Dénonciations', 'Reports')),
        ('${v('abandons')}', tr('Abandons', 'Abandons')),
      ]),
      if (p.favoriteMode case final f?) ...[
        const SizedBox(height: 10),
        Panel(
          cut: 12,
          child: Row(
            children: [
              PaintBox(34, (c, r) => paintMode(c, r, GameMode.values.asNameMap()[f] ?? GameMode.quinze), id: f),
              const SizedBox(width: 12),
              Expanded(
                child: Text(tr('Mode favori', 'Favorite mode'), style: body(15, color: C.grey)),
              ),
              Text(modeNameOf(f), style: display(17)),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _history(Profile p) => [
    if (p.history.isEmpty) Empty(Icons.history_rounded, tr('Aucune partie', 'No games yet')),
    for (final h in p.history)
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Panel(
          cut: 11,
          pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              PaintBox(32, (c, r) => paintTitle(c, r, titleIndex(h.rank, h.players)), id: 'h${h.rank}${h.players}'),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${modeNameOf(h.mode)} · ${h.rank}/${h.players}', style: body(15.5, w: FontWeight.w800)),
                    Text('${_date(h.at)} · ${h.online ? tr('En ligne', 'Online') : tr('Hors ligne', 'Offline')}', style: body(13, color: C.grey)),
                  ],
                ),
              ),
              if (h.ratingDelta != 0)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text('${h.ratingDelta > 0 ? '+' : ''}${h.ratingDelta}', style: display(15, color: h.ratingDelta > 0 ? C.green : C.red)),
                ),
              Coins(h.coins, plus: true, size: 14),
            ],
          ),
        ),
      ),
  ];

  static String _date(int at) {
    final d = DateTime.fromMillisecondsSinceEpoch(at);
    String z(int n) => n.toString().padLeft(2, '0');
    return '${z(d.day)}/${z(d.month)} ${z(d.hour)}:${z(d.minute)}';
  }

  List<Widget> _awards(Profile p) => [
    for (final a in achievements)
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Panel(
          cut: 11,
          pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          border: p.unlocked.contains(a.id) ? C.gold : null,
          child: Row(
            children: [
              Opacity(
                opacity: p.unlocked.contains(a.id) ? 1 : .3,
                child: const PaintBox(36, paintTrophy, id: 'trophy'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(achievementName(a.id), style: body(15.5, w: FontWeight.w800)),
                    Text(statGoal(a.stat, a.goal), style: body(13, color: C.grey)),
                    if (!p.unlocked.contains(a.id)) Padding(padding: const EdgeInsets.only(top: 5), child: Bar(p.stat2(a.stat) / a.goal, height: 6)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              p.unlocked.contains(a.id) ? const Icon(Icons.check_circle_rounded, color: C.green) : Coins(a.coins, plus: true, size: 14),
            ],
          ),
        ),
      ),
  ];
}

// ------------------------------------------------------------------ Classements

typedef _Score = ({String uid, String name, String avatar, int level, int score});

class BoardsScreen extends StatefulWidget {
  const BoardsScreen({super.key});
  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  int _tab = 0;
  List<_Score>? _l;
  String? _err;
  bool _was = false;

  @override
  void initState() {
    super.initState();
    _was = app.cloud.online;
    app.cloud.addListener(_cloud);
    unawaited(_load());
  }

  @override
  void dispose() {
    app.cloud.removeListener(_cloud);
    super.dispose();
  }

  void _cloud() {
    if (!mounted) return;
    if (app.cloud.online && !_was) unawaited(_load());
    _was = app.cloud.online;
    setState(() {});
  }

  Future<void> _load() async {
    if (!app.cloud.online) return;
    final t = _tab, now = DateTime.now(), c = app.cloud;
    setState(() {
      _l = null;
      _err = null;
    });
    try {
      final l = t == 1
          ? <_Score>[
              for (final f in c.friends.values) (uid: f.profile.uid, name: f.profile.name, avatar: f.profile.avatar, level: f.profile.level, score: f.profile.rating),
              (uid: c.fb.uid, name: c.cloudName, avatar: app.profile.equipped['avatar']!, level: app.profile.level, score: app.profile.rating),
            ]
          : await c.board(['rating', '', weekKey(now), monthKey(now), seasonKey(now), 'all'][t]);
      l.sort((a, b) => b.score.compareTo(a.score));
      if (mounted && t == _tab) setState(() => _l = l);
    } on FirebaseFailure catch (e) {
      if (mounted && t == _tab) setState(() => _err = errText(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ranked = _tab < 2, l = _l;
    return Screen(
      title: tr('Classements', 'Rankings'),
      child: !app.cloud.online
          ? const NeedAccount()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final (i, t) in [tr('Classé', 'Ranked'), tr('Amis', 'Friends'), tr('Semaine', 'Week'), tr('Mois', 'Month'), tr('Saison', 'Season'), 'Global'].indexed)
                        Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: Panel(
                            cut: 10,
                            pad: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            color: i == _tab ? C.blue : C.panel,
                            onTap: () {
                              _tab = i;
                              unawaited(_load());
                            },
                            child: Text(t, style: body(15)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_err != null)
                  Empty(Icons.error_outline_rounded, _err!)
                else if (l == null)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (l.isEmpty)
                  Empty(Icons.leaderboard_rounded, tr('Personne pour l’instant', 'Nobody yet'))
                else
                  for (final (i, s) in l.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Panel(
                        cut: 10,
                        pad: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        color: s.uid == app.cloud.fb.uid ? const Color(0xFF22407E) : C.panel,
                        onTap: s.uid == app.cloud.fb.uid ? null : () => go(context, PlayerScreen(s.uid, s.name)),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: i < 3
                                  ? PaintBox(30, (c, r) => paintTitle(c, r, i), id: 'b$i')
                                  : Text(
                                      '${i + 1}',
                                      textAlign: TextAlign.center,
                                      style: display(16, color: C.grey),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            AvatarView(s.avatar, size: 40),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: body(15.5, w: FontWeight.w800),
                                  ),
                                  Text('${tr('Niv.', 'Lv.')} ${s.level}', style: body(12.5, color: C.grey)),
                                ],
                              ),
                            ),
                            if (ranked) PaintBox(28, (c, r) => paintDivision(c, r, Division.of(s.score).index), id: 'bd${Division.of(s.score).index}'),
                            const SizedBox(width: 8),
                            Text('${s.score}', style: display(18, color: C.gold)),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
