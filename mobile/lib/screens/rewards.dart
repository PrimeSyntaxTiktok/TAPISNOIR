/// Récompense quotidienne et défis.
library;

import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';

/// Récompenses prêtes à être récupérées.
int claimCount() {
  final p = app.profile, now = DateTime.now();
  return [...dailyChallenges(now), ...weeklyChallenges(now), ...monthlyChallenges(now)].where((c) => p.progressOf(c) >= c.goal && !p.claimed.contains(c.id)).length + (p.canClaimDaily(now) ? 1 : 0);
}

class ChallengeTile extends StatelessWidget {
  const ChallengeTile(this.c, {super.key});
  final Challenge c;
  @override
  Widget build(BuildContext context) {
    final p = app.profile;
    final v = min(p.progressOf(c), c.goal), got = p.claimed.contains(c.id);
    final game = c.stat.length > 2 && c.stat[1] == '.' ? Game.values.asNameMap()[c.stat.substring(2)] : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        cut: 12,
        border: v >= c.goal && !got ? C.gold : null,
        child: Row(
          children: [
            if (game != null) ...[PaintBox(38, (x, r) => paintGame(x, r, game), id: 'g${game.name}'), const SizedBox(width: 11)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(statGoal(c.stat, c.goal), style: body(16)),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(child: Bar(v / c.goal, color: v >= c.goal ? C.green : C.blue)),
                      const SizedBox(width: 9),
                      Text('$v/${c.goal}', style: body(13, color: C.grey)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (got)
              const Icon(Icons.check_circle_rounded, color: C.green, size: 30)
            else if (v >= c.goal)
              Btn(
                '+${c.coins}',
                () {
                  if (!p.claim(c, DateTime.now())) return;
                  audio.play('coin');
                  app.touchProfile();
                },
                color: C.gold,
                expand: false,
                height: 44,
                size: 17,
                paint: paintCoin,
              )
            else
              Coins(c.coins, plus: true),
          ],
        ),
      ),
    );
  }
}

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = app.profile, now = DateTime.now(), can = p.canClaimDaily(now);
      final alive = !can || p.lastDaily == dayKey(now.subtract(const Duration(days: 1)));
      final done = alive ? p.dailyStreak : 0, start = max(0, can ? done : done - 1) ~/ 7 * 7;
      return Screen(
        title: tr('Récompenses', 'Rewards'),
        actions: [Coins(p.coins, size: 19)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Section(tr('CHAQUE JOUR', 'EVERY DAY')),
            Panel(
              border: can ? C.gold : null,
              child: Column(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Opacity(
                            opacity: start + i < done ? .45 : 1,
                            child: Container(
                              margin: EdgeInsets.only(left: i == 0 ? 0 : 5),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: can && start + i == done ? const Color(0xFF5A4110) : const Color(0xFF0C1120),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: can && start + i == done ? C.gold : Colors.transparent, width: 2),
                              ),
                              child: Column(
                                children: [
                                  Text('${tr('J', 'D')}${i + 1}', style: body(12, color: C.grey)),
                                  const SizedBox(height: 4),
                                  start + i < done ? const Icon(Icons.check_rounded, color: C.green, size: 24) : const PaintBox(24, paintCoin, id: 'coin'),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    child: Text('${dailyRewards[i]}', style: display(15, color: C.gold)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Btn(
                    can ? tr('RÉCUPÉRER', 'CLAIM') : tr('À DEMAIN', 'SEE YOU TOMORROW'),
                    can
                        ? () {
                            final n = p.claimDaily(DateTime.now());
                            if (n == 0) return;
                            audio.play('reward');
                            app.touchProfile();
                            toast('+$n Chaos Coins', color: C.green);
                          }
                        : null,
                    color: C.gold,
                  ),
                ],
              ),
            ),
            Section(tr('DÉFIS DU JOUR', 'DAILY QUESTS')),
            for (final c in dailyChallenges(now)) ChallengeTile(c),
            Section(tr('DÉFIS DE LA SEMAINE', 'WEEKLY QUESTS')),
            for (final c in weeklyChallenges(now)) ChallengeTile(c),
            Section(tr('DÉFIS DU MOIS', 'MONTHLY QUESTS')),
            for (final c in monthlyChallenges(now)) ChallengeTile(c),
          ],
        ),
      );
    },
  );
}
