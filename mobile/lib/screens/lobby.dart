/// Salon d'attente : joueurs, code, QR, invitations, réglages.
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app.dart';
import '../core/links.dart';
import '../core/native.dart';
import '../core/session.dart';
import '../game/game_screen.dart';
import '../game/parts.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'play.dart';
import 'rules.dart';
import 'settings.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen(this.session, {super.key});
  final GameSession session;
  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  GameSession get s => widget.session;
  RoomClient get c => s.client;
  bool _inGame = false, _left = false;
  List<String> _ips = [];
  final _since = DateTime.now();
  DateTime? _twoAt;
  Timer? _auto;
  int _chatSeen = 0;

  @override
  void initState() {
    super.initState();
    s.addListener(_update);
    c.onError = _error;
    if (s.server != null) unawaited(localAddresses().then((l) => mounted ? setState(() => _ips = l) : null));
    if (s.quickMatch) _auto = Timer.periodic(const Duration(seconds: 1), (_) => _matchmaking());
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _auto?.cancel();
    if (!s.closed) {
      s.removeListener(_update);
      unawaited(s.leave());
    }
    super.dispose();
  }

  void _error(String e) => toast(errText(e), color: C.red);

  /// Partie rapide : l'hôte lance seul dès que la table est prête.
  void _matchmaking() {
    if (!mounted || _inGame || s.closed || c.room != RoomStatus.lobby) return;
    setState(() {});
    final humans = c.members.where((m) => !m.isBot && !m.spectator && m.connected).length;
    _twoAt = humans >= 2 ? _twoAt ?? DateTime.now() : null;
    if (!c.isHost) return;
    final waited = DateTime.now().difference(_since).inSeconds, two = _twoAt == null ? 0 : DateTime.now().difference(_twoAt!).inSeconds;
    if (humans >= c.config.seats || two >= 15 || (!c.ranked && waited >= 20)) {
      _twoAt = DateTime.now();
      c.send({'t': 'start'});
    }
  }

  void _update() {
    if (!mounted || _left) return;
    if (c.bye != null || c.status == LinkStatus.closed) {
      toast(errText(c.bye ?? 'network'), color: C.red);
      unawaited(_quit());
      return;
    }
    if (!_inGame && c.view != null && c.room != RoomStatus.lobby) {
      _inGame = true;
      unawaited(
        go<void>(context, GameScreen(s)).then((_) {
          if (!mounted || s.closed) return;
          _inGame = false;
          c.onError = _error;
          setState(() {});
        }),
      );
    }
    setState(() {});
  }

  Future<void> _quit() async {
    if (_left) return;
    _left = true;
    final nav = Navigator.of(context);
    s.removeListener(_update);
    await s.leave();
    nav.popUntil((r) => r.isFirst);
  }

  String get _link => s.kind == SessionKind.lan ? 'cardchaos://lan/${_ips.firstOrNull ?? ''}:${s.server?.port ?? lanPort}' : joinLink(c.code);

  Future<void> _invite() => popup<void>(
    context,
    (x) => ListenableBuilder(
      listenable: app.cloud,
      builder: (x, _) {
        final l = app.cloud.friends.values.toList()..sort((a, b) => (a.status == 'off' ? 1 : 0).compareTo(b.status == 'off' ? 1 : 0));
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('Inviter', 'Invite'), style: display(23)),
            const SizedBox(height: 12),
            if (l.isEmpty) Empty(Icons.group_rounded, tr('Aucun ami pour l’instant', 'No friends yet')),
            for (final f in l)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    AvatarView(f.profile.avatar, frame: f.profile.frame, size: 42, grey: f.status == 'off'),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(f.profile.name, overflow: TextOverflow.ellipsis, style: body(16)),
                    ),
                    Btn(
                      tr('Inviter', 'Invite'),
                      () async {
                        final e = await app.cloud.invite(f.profile.uid, c.code, c.config.game);
                        toast(e == null ? tr('Invitation envoyée', 'Invitation sent') : errText(e));
                      },
                      height: 40,
                      size: 14,
                      expand: false,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _settings() async {
    var cfg = c.config;
    final r = await popup<RulesConfig>(
      context,
      width: 560,
      (x) => StatefulBuilder(
        builder: (x, set) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ModePicker(cfg.mode, (m) => set(() => cfg = RulesConfig.preset(m, botLevel: cfg.botLevel).copyWith(allowBots: cfg.allowBots, spectators: cfg.spectators))),
            ConfigPanel(cfg, (v) => set(() => cfg = v)),
            const SizedBox(height: 12),
            Btn(tr('APPLIQUER', 'APPLY'), cfg.validate().isEmpty ? () => Navigator.pop(x, cfg) : null),
          ],
        ),
      ),
    );
    if (r != null) c.send({'t': 'cfg', 'cfg': r.toJson()});
  }

  @override
  Widget build(BuildContext context) => FullScreen(child: _page(context));

  Widget _page(BuildContext context) {
    final host = c.isHost, seated = c.members.where((m) => !m.spectator && !m.left).toList(), watch = c.members.where((m) => m.spectator).toList();
    final me = c.member(c.myId), lan = s.kind == SessionKind.lan, unread = c.chat.where((l) => l.seq > _chatSeen && l.from != c.myId).length;
    final ready = seated.where((m) => m.ready || m.id == c.hostId).length;
    final left = c.config.seats - seated.length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) async {
        if (did) return;
        if (await confirm(context, tr('Quitter le salon ?', 'Leave the room?'), tr('Quitter', 'Leave'))) await _quit();
      },
      child: Screen(
        title: s.quickMatch ? (c.ranked ? tr('Partie classée', 'Ranked game') : tr('Partie rapide', 'Quick game')) : tr('Salon', 'Room'),
        onBack: () => Navigator.maybePop(context),
        actions: [
          Badged(
            unread,
            IconBtn(Icons.chat_bubble_rounded, () async {
              await openChat(context, s);
              if (mounted) setState(() => _chatSeen = c.chat.lastOrNull?.seq ?? 0);
            }, label: tr('Discussion', 'Chat')),
          ),
          IconBtn(Icons.menu_book_rounded, () => go(context, RulesScreen(config: c.config)), label: tr('Règles', 'Rules')),
        ],
        bottom: s.quickMatch
            ? null
            : host
            ? Btn(
                tr('LANCER', 'START'),
                seated.length >= c.config.minSeats || c.config.allowBots ? () => c.send({'t': 'start'}) : null,
                size: 24,
                height: 62,
                color: C.red,
                sub: left > 0 && c.config.allowBots && (seated.length < c.config.minSeats || c.config.teams)
                    ? tr('$left bot${left > 1 ? 's' : ''} en renfort', '$left bot${left > 1 ? 's' : ''} will join')
                    : '$ready/${seated.length} ${tr('prêts', 'ready')}',
              )
            : me?.spectator ?? false
            ? null
            : Btn(
                (me?.ready ?? false) ? tr('PRÊT', 'READY') : tr('JE SUIS PRÊT', 'I’M READY'),
                (me?.ready ?? false) ? null : () => c.send({'t': 'ready'}),
                size: 24,
                height: 62,
                color: C.green,
                icon: (me?.ready ?? false) ? Icons.check_rounded : null,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.status == LinkStatus.reconnecting)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  tr('Reconnexion…', 'Reconnecting…'),
                  textAlign: TextAlign.center,
                  style: body(15, color: C.gold),
                ),
              ),
            if (s.quickMatch)
              Panel(
                child: Column(
                  children: [
                    const SizedBox(height: 6),
                    const CircularProgressIndicator(color: C.gold),
                    const SizedBox(height: 14),
                    Text(tr('Recherche de joueurs…', 'Looking for players…'), style: display(20)),
                    const SizedBox(height: 4),
                    Text('${seated.length}/${c.config.seats} · ${DateTime.now().difference(_since).inSeconds} s', style: body(15, color: C.grey)),
                  ],
                ),
              )
            else
              Panel(
                border: C.violet,
                child: Row(
                  children: [
                    Container(
                      color: C.white,
                      padding: const EdgeInsets.all(6),
                      child: lan && _ips.isEmpty && s.server != null
                          ? const SizedBox.square(dimension: 96, child: Icon(Icons.wifi_off_rounded, color: C.bg))
                          : s.server == null && lan
                          ? const SizedBox.square(dimension: 96, child: Icon(Icons.wifi_rounded, color: C.bg, size: 50))
                          : QrImageView(data: _link, size: 96, padding: EdgeInsets.zero),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (lan)
                            Text(
                              s.server == null
                                  ? tr('Wi-Fi local', 'Local Wi-Fi')
                                  : _ips.isEmpty
                                  ? tr('Active le Wi-Fi', 'Turn on Wi-Fi')
                                  : '${_ips.first}${s.server!.port == lanPort ? '' : ':${s.server!.port}'}',
                              style: display(22),
                            )
                          else
                            FittedBox(child: Text(c.code, style: display(38, spacing: 6))),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (!lan || _ips.isNotEmpty) ...[IconBtn(Icons.copy_rounded, () => copy(lan ? _ips.first : c.code), label: tr('Copier', 'Copy'), size: 42), const SizedBox(width: 8)],
                              if (!lan) ...[
                                IconBtn(
                                  Native.pc ? Icons.link_rounded : Icons.share_rounded,
                                  () => Native.pc ? copy(_link) : SharePlus.instance.share(ShareParams(text: '${Brand.name} · ${tr('rejoins ma partie', 'join my game')}\n$_link\nCode : ${c.code}')),
                                  label: Native.pc ? tr('Copier le lien', 'Copy link') : tr('Partager', 'Share'),
                                  size: 42,
                                ),
                                const SizedBox(width: 8),
                                IconBtn(Icons.person_add_rounded, _invite, label: tr('Inviter', 'Invite'), size: 42),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Panel(
              cut: 12,
              pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              onTap: host && !s.quickMatch ? _settings : () => go(context, RulesScreen(config: c.config)),
              child: Row(
                children: [
                  PaintBox(38, (x, r) => paintMode(x, r, c.config.mode), id: c.config.mode.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(modeName(c.config.mode), style: display(18)),
                        Text(
                          [
                            '${c.config.seats} ${tr('places', 'seats')}',
                            if (!c.config.survival) '${c.config.rounds} ${tr('manche${c.config.rounds > 1 ? 's' : ''}', 'round${c.config.rounds > 1 ? 's' : ''}')}',
                            '${c.config.turnSeconds} s',
                          ].join(' · '),
                          style: body(13.5, color: C.grey),
                        ),
                      ],
                    ),
                  ),
                  Icon(host && !s.quickMatch ? Icons.tune_rounded : Icons.info_outline_rounded, color: C.grey),
                ],
              ),
            ),
            if (c.config.mode == GameMode.extreme || c.config.events.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final e in c.config.events)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: eventColor(e)),
                        ),
                        child: Text(eventName(e), style: body(12.5)),
                      ),
                  ],
                ),
              ),
            Section('${tr('JOUEURS', 'PLAYERS')} ${seated.length}/${c.config.seats}'),
            for (final (i, m) in seated.indexed) _member(m, i),
            if (host && !s.quickMatch && left > 0 && c.config.allowBots)
              Btn(tr('AJOUTER UN BOT', 'ADD A BOT'), () => c.send({'t': 'bot'}), icon: Icons.smart_toy_rounded, color: C.panel2, size: 16, height: 48),
            if (watch.isNotEmpty) ...[Section(tr('SPECTATEURS', 'SPECTATORS')), for (final m in watch) _member(m, -1)],
          ],
        ),
      ),
    );
  }

  Widget _member(RoomMember m, int i) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Panel(
      cut: 11,
      pad: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: m.id == c.myId ? const Color(0xFF22407E) : C.panel,
      border: c.config.teams && i >= 0 ? [C.blue, C.red, C.green, C.gold][i % 2] : null,
      onTap: m.id == c.myId ? null : () => openMember(context, s, m),
      child: Row(
        children: [
          AvatarView(m.avatar, frame: m.frame, size: 44, grey: !m.connected),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  overflow: TextOverflow.ellipsis,
                  style: body(16, w: FontWeight.w800),
                ),
                Text(m.isBot ? 'Bot · ${botLevelName(c.config.botLevel)}' : '${playerTitle(m.title)} · ${tr('Niv.', 'Lv.')} ${m.level}', style: body(13, color: C.grey)),
              ],
            ),
          ),
          if (c.ranked)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PaintBox(30, (x, r) => paintDivision(x, r, Division.of(m.rating).index), id: '${Division.of(m.rating).index}'),
            ),
          if (m.id == c.hostId)
            Text(tr('HÔTE', 'HOST'), style: display(13, color: C.gold))
          else if (!m.connected)
            const Icon(Icons.wifi_off_rounded, color: C.red)
          else if (m.ready)
            const Icon(Icons.check_circle_rounded, color: C.green),
        ],
      ),
    ),
  );
}
