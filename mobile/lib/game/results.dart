/// Résultats de manche et classement final.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../core/session.dart';
import '../ui/art.dart';
import '../ui/fx.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';
import 'parts.dart';

class _Shade extends StatelessWidget {
  const _Shade({required this.child, this.maxWidth = 460});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: app.settings.reduceMotion ? 0 : 260),
      builder: (_, t, w) => ColoredBox(
        color: Color.fromRGBO(5, 8, 16, .86 * t),
        child: Opacity(opacity: t, child: w),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.s, this.v, this.seat, this.place, {this.title = false, this.gain, this.delta, this.delay = 0});
  final GameSession s;
  final GameView v;
  final int seat, place, delay;
  final bool title;
  final int? gain, delta;
  @override
  Widget build(BuildContext context) {
    final p = v.players[seat], m = s.client.member(p.id), me = seat == v.me, n = v.players.length;
    final i = titleOf(v.config, place, n);
    return Pop(
      delay: delay,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Panel(
          cut: 10,
          pad: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          color: me ? const Color(0xFF22407E) : C.panel,
          border: me ? C.blue : null,
          child: Row(
            children: [
              if (title)
                PaintBox(34, (c, r) => paintTitle(c, r, i), id: 'r$i')
              else
                SizedBox(
                  width: 30,
                  child: Text(
                    '$place',
                    textAlign: TextAlign.center,
                    style: display(20, color: place == 1 ? C.gold : C.grey),
                  ),
                ),
              const SizedBox(width: 8),
              AvatarView(m?.avatar ?? 'robot', frame: m?.frame ?? 'plain', size: 36, grey: m?.left ?? false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m?.name ?? '?',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(15.5, w: FontWeight.w800),
                    ),
                    if (title) Text(placeName(v.config, place, n), style: body(12.5, color: titleColors[i])),
                  ],
                ),
              ),
              if (delta != null && delta != 0)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text('${delta! > 0 ? '+' : ''}$delta', style: display(16, color: delta! > 0 ? C.green : C.red)),
                ),
              if (gain != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text('+$gain', style: display(15, color: C.green)),
                ),
              if (v.config.survival)
                Text(p.eliminatedRound > 0 ? tr('ÉLIMINÉ', 'OUT') : tr('EN LICE', 'ALIVE'), style: display(13, color: p.eliminatedRound > 0 ? C.red : C.green))
              else
                Text('${p.points}', style: display(20)),
            ],
          ),
        ),
      ),
    );
  }
}

class RoundResults extends StatefulWidget {
  const RoundResults(this.s, this.v, {super.key});
  final GameSession s;
  final GameView v;
  @override
  State<RoundResults> createState() => _RoundResultsState();
}

class _RoundResultsState extends State<RoundResults> {
  bool _sent = false;
  @override
  Widget build(BuildContext context) {
    final v = widget.v, s = widget.s, n = v.roundOrder.length, spect = v.me < 0;
    final waiting = s.client.members.where((m) => !m.isBot && !m.left && !m.spectator && m.connected && !m.ready).length;
    return _Shade(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${tr('MANCHE', 'ROUND')} ${v.round}', textAlign: TextAlign.center, style: display(34)),
          const SizedBox(height: 14),
          for (final (i, seat) in v.roundOrder.indexed) _Row(s, v, seat, i + 1, title: true, gain: v.config.survival ? null : roundPoints(i + 1, n), delay: i * 70),
          const SizedBox(height: 12),
          if (!spect)
            Btn(
              _sent && waiting > 0 ? tr('En attente…', 'Waiting…') : tr('CONTINUER', 'CONTINUE'),
              _sent
                  ? null
                  : () {
                      s.client.send({'t': 'ready'});
                      setState(() => _sent = true);
                    },
            ),
        ],
      ),
    );
  }
}

class GameResults extends StatefulWidget {
  const GameResults(this.s, this.v, this.fx, {super.key, required this.onQuit});
  final GameSession s;
  final GameView v;
  final Fx fx;
  final VoidCallback onQuit;
  @override
  State<GameResults> createState() => _GameResultsState();
}

class _GameResultsState extends State<GameResults> {
  @override
  void initState() {
    super.initState();
    final r = widget.s.reward;
    if (r == null) return;
    if (r.levelAfter > r.levelBefore) Timer(const Duration(milliseconds: 900), () => audio.play('reward'));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s, v = widget.v, o = s.client.over!, r = s.reward;
    final order = (o['order'] as List).cast<int>(), ranks = (o['ranks'] as List).cast<int>(), deltas = (o['deltas'] as List).cast<int>();
    final won = v.me >= 0 && ranks[v.me] == 1, n = order.length;
    final host = s.client.isHost;
    final head = v.me < 0
        ? tr('CLASSEMENT', 'RANKING')
        : won
        ? tr('VICTOIRE !', 'VICTORY!')
        : v.config.teams
        ? tr('DÉFAITE', 'DEFEAT')
        : '${ranks[v.me]}${tr(ranks[v.me] == 1 ? 'er' : 'e', ranks[v.me] == 2
              ? 'nd'
              : ranks[v.me] == 3
              ? 'rd'
              : 'th')} ${tr('SUR', 'OF')} $n';
    final wide = MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height * 1.2;
    final title = [
      Center(
        child: Pop(
          child: Text(head, style: display(wide ? 34 : 42, color: won ? C.gold : C.white)),
        ),
      ),
      const SizedBox(height: 6),
      _Podium(s, v, order, ranks),
      const SizedBox(height: 10),
    ];
    final rows = [for (final (i, seat) in order.indexed) _Row(s, v, seat, ranks[seat], delta: s.client.ranked ? deltas[seat] : null, delay: i * 60)];
    final rewards = [if (r != null) _Rewards(r, s.ratingDelta, s.client.ranked)];
    final buttons = [
      if (s.cupStage)
        Btn(tr('CONTINUER', 'CONTINUE'), widget.onQuit)
      else if (s.kind == SessionKind.offline)
        Btn(tr('REJOUER', 'PLAY AGAIN'), () {
          s.reward = null;
          s.client.send({'t': 'start'});
        }, icon: Icons.replay_rounded)
      else if (host)
        Btn(tr('RETOUR AU SALON', 'BACK TO ROOM'), () => s.client.send({'t': 'lobby'}))
      else
        Center(
          child: Text(tr('L’hôte prépare la suite…', 'The host is setting up…'), style: body(15, color: C.grey)),
        ),
      if (!s.cupStage) Btn(tr('QUITTER', 'LEAVE'), widget.onQuit, color: C.panel2),
    ];
    if (wide) {
      return _Shade(
        maxWidth: 860,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...title,
                  Row(
                    children: [
                      for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(width: 10), Expanded(child: b)],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [...rows, const SizedBox(height: 4), ...rewards]),
            ),
          ],
        ),
      );
    }
    return _Shade(
      maxWidth: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...title,
          ...rows,
          const SizedBox(height: 4),
          ...rewards,
          const SizedBox(height: 14),
          for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(height: 8), b],
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium(this.s, this.v, this.order, this.ranks);
  final GameSession s;
  final GameView v;
  final List<int> order, ranks;
  @override
  Widget build(BuildContext context) {
    final top = order.take(3).toList();
    Widget step(int i, double h, Color k) {
      if (i >= top.length) return const SizedBox(width: 100);
      final m = s.client.member(v.players[top[i]].id);
      return Pop(
        delay: 350 - i * 120,
        child: SizedBox(
          width: 104,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (i == 0) PaintBox(34, (c, r) => paintTitle(c, r, 0), id: 'emp'),
              AvatarView(m?.avatar ?? 'robot', frame: m?.frame ?? 'plain', size: i == 0 ? 74 : 56),
              Text(
                m?.name ?? '?',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(13, w: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Container(
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [k, shade(k, -.55)]),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Text('${ranks[top[i]]}', style: display(h * .55)),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [step(1, 38, const Color(0xFF9FB0D0)), step(0, 56, C.gold), if (top.length > 2) step(2, 28, const Color(0xFFC9804A))],
    );
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards(this.r, this.delta, this.ranked);
  final RewardSummary r;
  final int delta;
  final bool ranked;
  @override
  Widget build(BuildContext context) {
    final p = app.profile, l = levelOf(p.xp), up = r.levelAfter > r.levelBefore;
    return Panel(
      color: const Color(0xFF1C2444),
      child: Column(
        children: [
          Row(
            children: [
              Text('${tr('NIVEAU', 'LEVEL')} ${l.level}', style: display(17, color: up ? C.gold : C.white)),
              const SizedBox(width: 12),
              Expanded(child: Bar(l.into / max(1, l.need), color: C.violet, height: 10)),
              const SizedBox(width: 12),
              Text('+${r.xp} XP', style: display(15, color: shade(C.violet, .35))),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Coins(r.coins, plus: true, size: 18),
              if (ranked)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PaintBox(28, (c, r) => paintDivision(c, r, Division.of(p.rating).index), id: 'd${Division.of(p.rating).index}'),
                    const SizedBox(width: 6),
                    Text('${p.rating} (${delta >= 0 ? '+' : ''}$delta)', style: display(16, color: delta >= 0 ? C.green : C.red)),
                  ],
                ),
              if (up) Text(tr('NIVEAU SUPÉRIEUR !', 'LEVEL UP!'), style: display(17, color: C.gold)),
            ],
          ),
          for (final a in r.achievements)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PaintBox(24, paintTrophy, id: 'trophy'),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      achievementName(a),
                      style: body(15, color: C.gold, w: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          if (r.challenges.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(tr('Défi terminé : à récupérer', 'Challenge done: claim it'), style: body(14.5, color: C.green)),
            ),
        ],
      ),
    );
  }
}
