/// Amis, demandes, recherche, messages, fiche publique, notifications.
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/cloud.dart';
import '../core/session.dart';
import '../core/updater.dart';
import '../game/parts.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'play.dart';
import 'rewards.dart';
import 'settings.dart';

String statusText(String s) => switch (s) {
  'game' => tr('En partie', 'In game'),
  'room' => tr('Dans un salon', 'In a room'),
  'on' => tr('En ligne', 'Online'),
  _ => tr('Hors ligne', 'Offline'),
};
Color statusColor(String s) => switch (s) {
  'game' => C.gold,
  'room' => C.violet,
  'on' => C.green,
  _ => C.grey,
};

void _result(String? e, String ok) => toast(e == null ? ok : errText(e), color: e == null ? C.panel2 : C.red);

/// Invite de connexion affichée quand une page a besoin du compte.
class NeedAccount extends StatelessWidget {
  const NeedAccount({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Column(
      children: [
        Empty(Icons.cloud_off_rounded, cloudText()),
        Btn(tr('SE CONNECTER', 'CONNECT'), () => unawaited(needOnline(context)), busy: app.cloud.state == CloudState.connecting),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.avatar, this.frame = 'plain', required this.name, required this.sub, this.subColor = C.grey, this.onTap, this.trailing = const [], this.grey = false});
  final String avatar, frame, name, sub;
  final Color subColor;
  final VoidCallback? onTap;
  final List<Widget> trailing;
  final bool grey;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      cut: 12,
      pad: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      onTap: onTap,
      child: Row(
        children: [
          AvatarView(avatar, frame: frame, size: 46, grey: grey),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(16, w: FontWeight.w800),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(13.5, color: subColor),
                ),
              ],
            ),
          ),
          for (final t in trailing) Padding(padding: const EdgeInsets.only(left: 7), child: t),
        ],
      ),
    ),
  );
}

List<Widget> _requestLines(BuildContext context) => [
  for (final r in app.cloud.requests.entries)
    _Line(
      avatar: 'ghost',
      name: r.value.name,
      sub: tr('Demande d’ami', 'Friend request'),
      onTap: () => go(context, PlayerScreen(r.key, r.value.name)),
      trailing: [
        IconBtn(Icons.check_rounded, () async => _result(await app.cloud.accept(r.key), tr('Ami ajouté', 'Friend added')), label: tr('Accepter', 'Accept'), color: C.green, size: 42),
        IconBtn(Icons.close_rounded, () async => _result(await app.cloud.refuse(r.key), tr('Demande refusée', 'Request declined')), label: tr('Refuser', 'Decline'), color: C.red, size: 42),
      ],
    ),
];

List<Widget> _inviteLines(BuildContext context) => [
  for (final i in app.cloud.invites.entries)
    _Line(
      avatar: app.cloud.friends[i.key]?.profile.avatar ?? 'ghost',
      frame: app.cloud.friends[i.key]?.profile.frame ?? 'plain',
      name: i.value.name,
      sub: tr('T’invite à jouer', 'Invites you to play'),
      subColor: C.gold,
      trailing: [
        Btn(
          tr('Jouer', 'Play'),
          () {
            unawaited(app.cloud.dropInvite(i.key));
            unawaited(joinRoom(context, i.value.code));
          },
          height: 42,
          size: 15,
          expand: false,
        ),
        IconBtn(Icons.close_rounded, () => app.cloud.dropInvite(i.key), label: tr('Refuser', 'Decline'), color: C.red, size: 42),
      ],
    ),
];

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  int _tab = 0;
  final _q = TextEditingController();
  List<PublicProfile>? _found;
  bool _busy = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _busy = true);
    try {
      final l = await app.cloud.search(_q.text);
      if (mounted) setState(() => _found = l);
    } on FirebaseFailure catch (e) {
      _result(e.code, '');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app.cloud,
    builder: (context, _) {
      final c = app.cloud;
      final friends = c.friends.values.toList()..sort((a, b) => a.status == b.status ? a.profile.name.compareTo(b.profile.name) : (a.status == 'off' ? 1 : 0) - (b.status == 'off' ? 1 : 0));
      return Screen(
        title: tr('Amis', 'Friends'),
        child: !c.online
            ? const NeedAccount()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Choice(
                    {
                      0: '${tr('Amis', 'Friends')} ${friends.length}',
                      1: '${tr('Demandes', 'Requests')}${c.requests.isEmpty ? '' : ' ${c.requests.length}'}',
                      2: tr('Ajouter', 'Add'),
                      3: tr('Bloqués', 'Blocked'),
                    },
                    _tab,
                    (v) => setState(() => _tab = v),
                    height: 46,
                  ),
                  const SizedBox(height: 14),
                  if (_tab == 0) ...[
                    ..._inviteLines(context),
                    if (friends.isEmpty) Empty(Icons.group_rounded, tr('Aucun ami pour l’instant', 'No friends yet')),
                    for (final f in friends)
                      _Line(
                        avatar: f.profile.avatar,
                        frame: f.profile.frame,
                        name: f.profile.name,
                        sub: statusText(f.status),
                        subColor: statusColor(f.status),
                        grey: f.status == 'off',
                        onTap: () => go(context, PlayerScreen(f.profile.uid, f.profile.name)),
                        trailing: [IconBtn(Icons.chat_rounded, () => go(context, ThreadScreen(f.profile.uid, f.profile.name)), label: 'Message', badge: f.unread > 0 ? 1 : 0, size: 42)],
                      ),
                  ] else if (_tab == 1) ...[
                    if (c.requests.isEmpty) Empty(Icons.person_add_rounded, tr('Aucune demande', 'No requests')),
                    ..._requestLines(context),
                  ] else if (_tab == 2) ...[
                    if (c.pid.isNotEmpty)
                      Panel(
                        onTap: () => copy(c.cloudName),
                        child: Row(
                          children: [
                            Expanded(child: Text('${tr('Ton pseudo', 'Your name')} : ${c.cloudName}', style: body(15.5))),
                            const Icon(Icons.copy_rounded, size: 20, color: C.grey),
                          ],
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Field(_q, tr('Pseudo', 'Name'), icon: Icons.search_rounded, max: 16, onSubmit: (_) => _search()),
                        ),
                        const SizedBox(width: 10),
                        IconBtn(Icons.search_rounded, _busy ? null : _search, label: tr('Chercher', 'Search'), size: 52),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_found?.isEmpty ?? false) Empty(Icons.person_search_rounded, tr('Aucun joueur trouvé', 'No player found')),
                    for (final p in _found ?? const <PublicProfile>[])
                      _Line(
                        avatar: p.avatar,
                        frame: p.frame,
                        name: p.name,
                        sub: '${tr('Niveau', 'Level')} ${p.level}',
                        onTap: () => go(context, PlayerScreen(p.uid, p.name)),
                        trailing: [
                          if (!c.friends.containsKey(p.uid) && !p.flags.contains('noreq'))
                            IconBtn(Icons.person_add_rounded, () async => _result(await c.request(p.uid), tr('Demande envoyée', 'Request sent')), label: tr('Ajouter', 'Add'), size: 42),
                        ],
                      ),
                  ] else ...[
                    if (c.blocked.isEmpty) Empty(Icons.block_rounded, tr('Personne', 'Nobody')),
                    for (final b in c.blocked.entries)
                      _Line(
                        avatar: 'skull',
                        name: b.value,
                        sub: tr('Bloqué', 'Blocked'),
                        trailing: [Btn(tr('Débloquer', 'Unblock'), () async => _result(await c.unblock(b.key), tr('Débloqué', 'Unblocked')), height: 40, size: 14, expand: false, color: C.panel2)],
                      ),
                  ],
                ],
              ),
      );
    },
  );
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen(this.uid, this.name, {super.key});
  final String uid, name;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  PublicProfile? _p;
  String? _err;
  @override
  void initState() {
    super.initState();
    unawaited(
      app.cloud
          .profileOf(widget.uid)
          .then(
            (p) => mounted ? setState(() => p == null ? _err = tr('Profil introuvable.', 'Profile not found.') : _p = p) : null,
            onError: (Object e) => mounted ? setState(() => _err = errText(e is FirebaseFailure ? e.code : 'network')) : null,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _p, c = app.cloud;
    return Screen(
      title: widget.name,
      maxWidth: 520,
      child: p == null
          ? Padding(
              padding: const EdgeInsets.only(top: 60),
              child: _err != null ? Empty(Icons.error_outline_rounded, _err!) : const Center(child: CircularProgressIndicator()),
            )
          : ListenableBuilder(
              listenable: c,
              builder: (context, _) {
                final friend = c.friends[p.uid], me = c.signedIn && p.uid == c.fb.uid, blocked = c.blocked.containsKey(p.uid);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileCard(name: p.name, avatar: p.avatar, frame: p.frame, title: p.title, banner: p.banner, level: p.level, rating: p.rating, rankedGames: p.rankedGames, pid: p.pid),
                    const SizedBox(height: 12),
                    if (p.stats case final s?)
                      StatGrid([
                        ('${s['games'] ?? 0}', tr('Parties', 'Games')),
                        ('${s['wins'] ?? 0}', tr('Victoires', 'Wins')),
                        ('${s['bestStreak'] ?? 0}', tr('Série max', 'Best streak')),
                        ('${s['combos'] ?? 0}', tr('Combinaisons', 'Combos')),
                        ('${s['attacks'] ?? 0}', tr('Attaques', 'Attacks')),
                        ('${s['shields'] ?? 0}', tr('Boucliers', 'Shields')),
                      ])
                    else
                      Text(
                        tr('Statistiques privées', 'Private stats'),
                        textAlign: TextAlign.center,
                        style: body(15, color: C.grey),
                      ),
                    const SizedBox(height: 16),
                    if (!me) ...[
                      if (friend != null) ...[
                        Btn('Message', () => go(context, ThreadScreen(p.uid, p.name)), icon: Icons.chat_rounded),
                        const SizedBox(height: 8),
                        if (session?.online ?? false) ...[
                          Btn(tr('Inviter', 'Invite'), () async => _result(await c.invite(p.uid, session!.client.code), tr('Invitation envoyée', 'Invitation sent')), color: C.violet),
                          const SizedBox(height: 8),
                        ],
                        Btn(tr('Retirer des amis', 'Remove friend'), () async {
                          if (await confirm(context, tr('Retirer ${p.name} ?', 'Remove ${p.name}?'), tr('Retirer', 'Remove'))) _result(await c.unfriend(p.uid), tr('Retiré', 'Removed'));
                        }, color: C.panel2),
                      ] else if (!blocked)
                        Btn(
                          tr('Ajouter en ami', 'Add friend'),
                          p.flags.contains('noreq') ? null : () async => _result(await c.request(p.uid), tr('Demande envoyée', 'Request sent')),
                          icon: Icons.person_add_rounded,
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: Btn(tr('Signaler', 'Report'), () => reportPlayer(context, p.uid, p.name), color: C.panel2, size: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Btn(
                              blocked ? tr('Débloquer', 'Unblock') : tr('Bloquer', 'Block'),
                              () async {
                                if (blocked) return _result(await c.unblock(p.uid), tr('Débloqué', 'Unblocked'));
                                if (await confirm(context, tr('Bloquer ${p.name} ?', 'Block ${p.name}?'), tr('Bloquer', 'Block'))) _result(await c.block(p.uid, p.name), tr('Bloqué', 'Blocked'));
                              },
                              color: blocked ? C.panel2 : C.red,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

/// Bandeau de profil, pour soi comme pour les autres.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.name,
    required this.avatar,
    required this.frame,
    required this.title,
    required this.banner,
    required this.level,
    required this.rating,
    required this.rankedGames,
    this.pid = '',
    this.xp,
  });
  final String name, avatar, frame, title, banner, pid;
  final int level, rating, rankedGames;
  final double? xp;
  @override
  Widget build(BuildContext context) {
    final b = bannerColors[banner] ?? bannerColors['night']!, d = Division.of(rating);
    return CustomPaint(
      painter: _Banner(b),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            AvatarView(avatar, frame: frame, size: 88),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(name, style: display(26)),
                  ),
                  Text(playerTitle(title), style: body(15, color: const Color(0xFFFFE9B8))),
                  if (pid.isNotEmpty) Text(pid, style: body(12.5, color: const Color(0xB3FFFFFF))),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('${tr('Niv.', 'Lv.')} $level', style: display(16)),
                      if (xp != null) ...[const SizedBox(width: 8), Expanded(child: Bar(xp!, color: C.gold))],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                PaintBox(54, (c, r) => paintDivision(c, r, d.index), id: 'd${d.index}'),
                Text(rankedGames == 0 ? '—' : '$rating', style: display(16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends CustomPainter {
  _Banner(this.k);
  final List<Color> k;
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, p = shard(r, 20);
    c
      ..drawPath(p, grad(r, k))
      ..save()
      ..clipPath(p);
    for (var i = 0; i < 4; i++) {
      final x = s.width * (.45 + i * .17);
      c.drawPath(Path()..addPolygon([Offset(x, 0), Offset(x + 26, 0), Offset(x - 34, s.height), Offset(x - 60, s.height)], true), fill(Colors.white.withValues(alpha: .06)));
    }
    c
      ..restore()
      ..drawPath(shard(r.deflate(1), 20), line(Colors.white24, 2));
  }

  @override
  bool shouldRepaint(_Banner o) => o.k != k;
}

class StatGrid extends StatelessWidget {
  const StatGrid(this.l, {super.key});
  final List<(String, String)> l;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (v, t) in l)
          SizedBox(
            width: (b.maxWidth - 16.5) / 3,
            child: Panel(
              cut: 10,
              pad: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Column(
                children: [
                  FittedBox(child: Text(v, style: display(22))),
                  FittedBox(
                    child: Text(t, style: body(12.5, color: C.grey)),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ Messages privés

class ThreadScreen extends StatefulWidget {
  const ThreadScreen(this.uid, this.name, {super.key});
  final String uid, name;
  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  late final RtdbWatch _w = app.cloud.thread(widget.uid);
  final _ctrl = TextEditingController();
  List<MapEntry<String, Map<dynamic, dynamic>>>? _l;

  @override
  void initState() {
    super.initState();
    _w.stream.listen((v) {
      if (!mounted) return;
      final l = [
        for (final e in (v is Map ? v : const <dynamic, dynamic>{}).entries)
          if (e.value is Map) MapEntry('${e.key}', e.value as Map),
      ]..sort((a, b) => a.key.compareTo(b.key));
      setState(() => _l = l);
      // Seuls les 60 derniers messages sont conservés.
      app.cloud.readThread(widget.uid, [for (final e in l.take(l.length > 60 ? l.length - 60 : 0)) e.key]);
    });
  }

  @override
  void dispose() {
    unawaited(_w.close());
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    _ctrl.clear();
    final e = await app.cloud.sendMessage(widget.uid, t);
    if (e != null) {
      _ctrl.text = t;
      _result(e, '');
    }
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: widget.name,
    scroll: false,
    actions: [IconBtn(Icons.person_rounded, () => go(context, PlayerScreen(widget.uid, widget.name)), label: tr('Profil', 'Profile'))],
    bottom: Row(
      children: [
        Expanded(child: Field(_ctrl, 'Message', max: 300, onSubmit: (_) => _send())),
        const SizedBox(width: 10),
        IconBtn(Icons.send_rounded, _send, label: tr('Envoyer', 'Send'), size: 52),
      ],
    ),
    child: _l == null
        ? const Center(child: CircularProgressIndicator())
        : _l!.isEmpty
        ? Center(child: Empty(Icons.forum_rounded, tr('Dis bonjour !', 'Say hi!')))
        : ListView(
            reverse: true,
            children: [
              for (final e in _l!.reversed)
                Align(
                  alignment: e.value['f'] == app.cloud.fb.uid ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(color: e.value['f'] == app.cloud.fb.uid ? C.blue : C.panel2, borderRadius: BorderRadius.circular(12)),
                    child: Text('${e.value['m']}', style: body(15.5)),
                  ),
                ),
            ],
          ),
  );
}

// ------------------------------------------------------------------ Notifications

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([app.cloud, app, updater]),
    builder: (context, _) {
      final c = app.cloud, unread = c.friends.values.where((f) => f.unread > 0), now = DateTime.now();
      final l = [
        ..._inviteLines(context),
        ..._requestLines(context),
        for (final f in unread)
          _Line(
            avatar: f.profile.avatar,
            frame: f.profile.frame,
            name: f.profile.name,
            sub: tr('Nouveau message', 'New message'),
            subColor: C.blue,
            onTap: () => go(context, ThreadScreen(f.profile.uid, f.profile.name)),
          ),
        if (updater.step == UpdateStep.available) _Note(Icons.system_update_rounded, 'Version ${updater.latest}', C.gold, () => go(context, const UpdateScreen())),
        if (app.profile.canClaimDaily(now)) _Note(Icons.card_giftcard_rounded, tr('Récompense du jour', 'Daily reward'), C.gold, () => go(context, const RewardsScreen())),
        if (boostText() case final e?) _Note(Icons.celebration_rounded, e, C.violet, null),
        if (c.announcement case final a?) _Note(Icons.campaign_rounded, a, C.blue, null),
      ];
      return Screen(
        title: 'Notifications',
        child: l.isEmpty ? Empty(Icons.notifications_none_rounded, tr('Rien de neuf', 'Nothing new')) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: l),
      );
    },
  );
}

class _Note extends StatelessWidget {
  const _Note(this.icon, this.text, this.color, this.onTap);
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      cut: 12,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 13),
          Expanded(child: Text(text, style: body(16))),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: C.grey),
        ],
      ),
    ),
  );
}

class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});
  @override
  Widget build(BuildContext context) => Screen(title: tr('Mise à jour', 'Update'), child: const VersionPanel());
}
