/// Temps de décision du bot Expert, en microsecondes.
library;

import 'dart:math';
import 'package:chaos_engine/chaos_engine.dart';

void main() {
  final rng = Random(1), times = <int>[];
  final ids = [for (var i = 0; i < 8; i++) 'p$i'];
  final e = GameEngine.start(const RulesConfig(seats: 8), ids, rng, 0), b = BotBrain(BotLevel.expert, rng);
  while (e.state.phase != Phase.roundEnd) {
    final s = e.state, i = s.phase == Phase.reaction ? s.pending!.target : s.current;
    final sw = Stopwatch()..start();
    final a = b.decide(GameView.fromJson(s.viewFor(ids[i], 0)))!;
    times.add(sw.elapsedMicroseconds);
    e.apply(ids[i], a, 0);
  }
  times.sort();
  print('médiane ${times[times.length ~/ 2]} µs, 95 % ${times[times.length * 95 ~/ 100]} µs, max ${times.last} µs');
}
