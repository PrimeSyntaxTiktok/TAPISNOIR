/// Éléments de la table : sièges, minuteur, discussion, fiche d'un joueur.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/session.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/deck.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';
import 'geo.dart';

/// Anneau de temps autour de l'avatar du joueur actif.
class TimerRing extends StatefulWidget {
  const TimerRing(this.session, {super.key, required this.size, required this.total});
  final GameSession session;
  final double size;
  final int total;
  @override
  State<TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<TimerRing> {
  late final Timer _t = Timer.periodic(const Duration(milliseconds: 66), (_) => setState(() {}));
  @override
  void initState() {
    super.initState();
    _t;
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session, k = s.paused ? 1.0 : (s.client.leftMs() / widget.total).clamp(0.0, 1.0);
    return CustomPaint(size: Size.square(widget.size), painter: _RingPainter(k));
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.k);
  final double k;
  @override
  void paint(Canvas c, Size s) {
    final r = (Offset.zero & s).deflate(3), col = k > .5 ? Color.lerp(C.gold, C.green, (k - .5) * 2)! : Color.lerp(C.red, C.gold, k * 2)!;
    c
      ..drawOval(r, line(const Color(0x66000000), 6))
      ..drawArc(r, -pi / 2, 2 * pi * k, false, line(col.withValues(alpha: .35), 10))
      ..drawArc(r, -pi / 2, 2 * pi * k, false, line(col, 5));
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.k != k;
}

class SeatView extends StatelessWidget {
  const SeatView({
    super.key,
    required this.session,
    required this.view,
    required this.seat,
    required this.scale,
    this.tag,
    this.emote,
    this.bubble,
    this.targetable = false,
    this.onTap,
    this.onReport,
  });
  final GameSession session;
  final GameView view;
  final int seat;
  final double scale;
  final (String, Color)? tag;
  final String? emote, bubble;
  final bool targetable;
  final VoidCallback? onTap, onReport;

  @override
  Widget build(BuildContext context) {
    final p = view.players[seat], m = session.client.member(p.id), k = scale;
    final active = view.game == Game.bataille
        ? view.phase == Phase.turn && view.waiting.contains(seat)
        : (view.phase == Phase.turn && view.current == seat) || (view.phase == Phase.reaction && view.pending?.target == seat);
    final team = view.config.teams ? [C.blue, C.red, C.green, C.gold][p.team % 4] : null;
    final off = m != null && !m.isBot && (!m.connected || m.left);
    final passed = view.passed.contains(seat);
    return Semantics(
      label: '${m?.name ?? '?'}, ${p.count} ${tr('cartes', 'cards')}',
      button: targetable,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            if (active)
              Positioned(
                top: -3 * k,
                child: TimerRing(session, size: 62 * k, total: 1000 * (view.phase == Phase.reaction ? view.config.reactionSeconds : view.config.turnSeconds)),
              ),
            if (targetable)
              Positioned(
                top: -6 * k,
                child: Pulse(
                  child: Container(
                    width: 68 * k,
                    height: 68 * k,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: C.gold, width: 4),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 3 * k,
              child: AvatarView(m?.avatar ?? 'robot', frame: m?.frame ?? 'plain', size: 50 * k, grey: !p.active || off),
            ),
            if (p.active && view.game != Game.chevaux && !gridGame(view.game))
              Positioned(
                top: 32 * k,
                left: 46 * k,
                child: CustomPaint(
                  painter: _MiniCards(m?.back ?? 'classic'),
                  child: Container(
                    width: 26 * k,
                    height: 27 * k,
                    alignment: Alignment.center,
                    child: Text(
                      '${p.count}',
                      textScaler: TextScaler.noScaling,
                      style: display(17 * k, color: p.count <= 2 ? C.gold : C.white).copyWith(shadows: const [Shadow(blurRadius: 4), Shadow(blurRadius: 2)]),
                    ),
                  ),
                ),
              ),
            if (p.rank > 0)
              Positioned(
                top: 14 * k,
                child: PaintBox(34 * k, (c, r) => paintTitle(c, r, titleOf(view.config, p.rank, view.players.length)), id: 't${p.rank}${view.players.length}'),
              )
            else if (p.lastRank > 0 && view.config.hierarchy)
              Positioned(
                top: -7 * k,
                left: 8 * k,
                child: PaintBox(23 * k, (c, r) => paintTitle(c, r, titleOf(view.config, p.lastRank, view.players.length)), id: 'l${p.lastRank}${view.players.length}'),
              ),
            if (off)
              Positioned(
                top: 4 * k,
                left: 4 * k,
                child: Icon(Icons.wifi_off_rounded, size: 18 * k, color: C.red),
              ),
            Positioned(
              top: 58 * k,
              child: Container(
                constraints: BoxConstraints(maxWidth: 80 * k, minWidth: 40 * k),
                padding: EdgeInsets.symmetric(horizontal: 7 * k, vertical: 2 * k),
                decoration: BoxDecoration(color: active ? C.gold : team?.withValues(alpha: .85) ?? const Color(0xC0080B14), borderRadius: BorderRadius.circular(7 * k)),
                child: Text(
                  m?.name ?? '?',
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: body(11.5 * k, color: active ? C.bg : C.white, w: FontWeight.w800),
                ),
              ),
            ),
            if (tag != null)
              Positioned(
                top: 22 * k,
                child: IgnorePointer(child: _Tag(tag!.$1, tag!.$2, 12 * k)),
              )
            else if (passed)
              Positioned(
                top: -5 * k,
                right: 0,
                child: IgnorePointer(child: _Tag(tr('PASSE', 'PASS'), const Color(0xFF56617E), 10 * k)),
              ),
            if (p.windowOpen && onReport != null)
              Positioned(
                top: 14 * k,
                child: Tap(
                  onTap: onReport,
                  label: tr('Dénoncer', 'Report'),
                  child: Pulse(child: _Tag(tr('DÉNONCER', 'REPORT'), C.red, 14 * k)),
                ),
              ),
            if (emote != null)
              Positioned(
                top: -8 * k,
                child: IgnorePointer(
                  child: Pop(
                    key: ValueKey(emote),
                    child: PaintBox(64 * k, (c, r) => paintEmote(c, r, emote!), id: emote!),
                  ),
                ),
              ),
            if (bubble != null)
              Positioned(
                top: 78 * k,
                child: IgnorePointer(child: Bubble(bubble!)),
              ),
          ],
        ),
      ),
    );
  }
}

class Bubble extends StatelessWidget {
  const Bubble(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Pop(
    key: ValueKey(text),
    child: Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: C.white, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: body(12.5, color: C.bg),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.color, this.size);
  final String text;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.09,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: size * .7, vertical: size * .3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * .4),
        border: Border.all(color: C.white, width: 1.5),
      ),
      child: Text(text, textScaler: TextScaler.noScaling, style: display(size)),
    ),
  );
}

class _MiniCards extends CustomPainter {
  _MiniCards(this.back);
  final String back;
  @override
  void paint(Canvas c, Size s) {
    for (final a in [-.22, .16]) {
      c
        ..save()
        ..translate(s.width / 2, s.height / 2)
        ..rotate(a);
      drawCard(
        c,
        Rect.fromCenter(center: Offset.zero, width: s.width * .72, height: s.width * .72 / cardRatio),
        null,
        back: back,
      );
      c.restore();
    }
    c.drawCircle(s.center(Offset.zero), s.width * .42, fill(const Color(0xB3080B14)));
  }

  @override
  bool shouldRepaint(_MiniCards o) => o.back != back;
}

class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});
  final Widget child;
  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  @override
  void initState() {
    super.initState();
    if (!app.settings.reduceMotion) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(begin: 1.0, end: 1.12).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

class Pop extends StatelessWidget {
  const Pop({super.key, required this.child, this.delay = 0});
  final Widget child;
  final int delay;
  @override
  Widget build(BuildContext context) => app.settings.reduceMotion
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: -delay / 320, end: 1),
          duration: Duration(milliseconds: 320 + delay),
          builder: (_, t, w) => t <= 0 ? Opacity(opacity: 0, child: w) : Transform.scale(scale: Curves.easeOutBack.transform(t.clamp(0, 1)), child: w),
          child: child,
        );
}

// ------------------------------------------------------------------ Discussion

Future<void> openChat(BuildContext context, GameSession s) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: C.bg2, constraints: const BoxConstraints(maxWidth: 640), builder: (_) => _Chat(s));

class _Chat extends StatefulWidget {
  const _Chat(this.s);
  final GameSession s;
  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final _ctrl = TextEditingController();
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    widget.s.client.send({'t': 'chat', 'm': t});
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s, solo = s.kind == SessionKind.offline;
    final emotes = cosmetics.where((c) => c.kind == CosmeticKind.emote && app.profile.owned.contains(c.key));
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 62,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final e in emotes)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Tap(
                        label: cosmeticName(e),
                        onTap: () {
                          s.client.send({'t': 'emote', 'e': e.id});
                          Navigator.pop(context);
                        },
                        child: PaintBox(54, (c, r) => paintEmote(c, r, e.id), id: e.id),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final q in quickKeys)
                  Panel(
                    pad: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    cut: 9,
                    color: C.panel2,
                    onTap: () {
                      s.client.send({'t': 'quick', 'k': q});
                      Navigator.pop(context);
                    },
                    child: Text(quickText(q), style: body(14)),
                  ),
              ],
            ),
            if (!solo) ...[
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: s,
                builder: (_, _) {
                  final l = s.client.chat.where((c) => !s.muted.contains(c.from) && !app.cloud.blocked.containsKey(c.from)).toList();
                  return ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: max(90, MediaQuery.sizeOf(context).height * .28)),
                    child: ListView(
                      reverse: true,
                      shrinkWrap: true,
                      children: [
                        for (final c in l.reversed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${c.name}  ',
                                    style: body(14, color: c.from == s.client.myId ? C.blue : C.gold, w: FontWeight.w800),
                                  ),
                                  TextSpan(
                                    text: c.quick != null ? quickText(c.quick!) : c.text ?? '',
                                    style: body(14.5, w: FontWeight.w400),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Field(_ctrl, 'Message', max: 160, onSubmit: (_) => _send())),
                  const SizedBox(width: 10),
                  IconBtn(Icons.send_rounded, _send, label: tr('Envoyer', 'Send'), size: 50),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Fiche d'un joueur

Future<void> openMember(BuildContext context, GameSession s, RoomMember m) => popup<void>(context, (x) {
  final c = s.client, me = m.id == c.myId, human = !m.isBot && !me;
  final cloud = app.cloud, lobby = c.room == RoomStatus.lobby, admin = c.isHost && !me;
  return StatefulBuilder(
    builder: (x, set) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AvatarView(m.avatar, frame: m.frame, size: 84),
        const SizedBox(height: 8),
        Text(m.name, style: display(24)),
        Text(m.isBot ? 'Bot' : '${playerTitle(m.title)} · ${tr('Niveau', 'Level')} ${m.level}', style: body(14, color: C.grey)),
        if (c.ranked) Text('${m.rating}', style: display(18, color: C.gold)),
        const SizedBox(height: 14),
        if (human) ...[
          Btn(
            s.muted.contains(m.id) ? tr('Réactiver ses messages', 'Unmute') : tr('Masquer ses messages', 'Mute'),
            () => set(() => s.muted.contains(m.id) ? s.muted.remove(m.id) : s.muted.add(m.id)),
            color: C.panel2,
            size: 16,
            height: 46,
          ),
          if (s.online && cloud.online) ...[
            const SizedBox(height: 8),
            if (!cloud.friends.containsKey(m.id)) ...[
              Btn(
                tr('Ajouter en ami', 'Add friend'),
                () async {
                  Navigator.pop(x);
                  final e = await cloud.request(m.id);
                  toast(e == null ? tr('Demande envoyée', 'Request sent') : errText(e));
                },
                size: 16,
                height: 46,
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: Btn(
                    tr('Signaler', 'Report'),
                    () {
                      Navigator.pop(x);
                      unawaited(reportPlayer(context, m.id, m.name));
                    },
                    color: C.panel2,
                    size: 15,
                    height: 44,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Btn(
                    tr('Bloquer', 'Block'),
                    () async {
                      Navigator.pop(x);
                      final e = await cloud.block(m.id, m.name);
                      toast(e == null ? tr('${m.name} est bloqué', '${m.name} is blocked') : errText(e));
                    },
                    color: C.red,
                    size: 15,
                    height: 44,
                  ),
                ),
              ],
            ),
          ],
        ],
        if (admin && lobby) ...[
          const SizedBox(height: 8),
          if (human) ...[
            Btn(
              tr('Donner le rôle d’hôte', 'Make host'),
              () {
                c.send({'t': 'host', 'who': m.id});
                Navigator.pop(x);
              },
              color: C.gold,
              size: 16,
              height: 46,
            ),
            const SizedBox(height: 8),
          ],
          Btn(
            m.isBot ? tr('Retirer', 'Remove') : tr('Exclure', 'Kick'),
            () {
              c.send({'t': 'kick', 'who': m.id});
              Navigator.pop(x);
            },
            color: C.red,
            size: 16,
            height: 46,
          ),
        ],
      ],
    ),
  );
});

Future<void> reportPlayer(BuildContext context, String uid, String name) async {
  final reasons = [tr('Insultes', 'Insults'), tr('Triche', 'Cheating'), tr('Antijeu', 'Griefing'), tr('Pseudo déplacé', 'Offensive name')];
  final why = await popup<String>(
    context,
    (x) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(tr('Signaler $name', 'Report $name'), style: display(22)),
        const SizedBox(height: 14),
        for (final r in reasons)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Btn(r, () => Navigator.pop(x, r), color: C.panel2, size: 16, height: 46),
          ),
      ],
    ),
  );
  if (why == null) return;
  final e = await app.cloud.report(uid, name, why);
  toast(e == null ? tr('Signalement envoyé', 'Report sent') : errText(e));
}

/// Grande carte et effet du pouvoir.
Future<void> showCard(BuildContext context, GameCard c, RulesConfig cfg) => popup<void>(
  context,
  width: 300,
  (x) => GestureDetector(
    onTap: () => Navigator.pop(x),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CardView(card: c, width: min(190, MediaQuery.sizeOf(context).height * .34), attack: cfg.attackCount),
        const SizedBox(height: 16),
        Text(cardLabel(c), style: display(22, color: c.isPower ? shade(powerColor(c.power!), .3) : C.white)),
        if (c.isPower || c.special != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              c.special != null ? specialText(c) : powerText(c.power!, cfg),
              textAlign: TextAlign.center,
              style: body(15.5, color: C.grey),
            ),
          ),
      ],
    ),
  ),
);
