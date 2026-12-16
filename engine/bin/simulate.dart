/// Simulation de masse : `dart run bin/simulate.dart [manches] [fichier.md]`.
/// Contrôle l'intégrité du paquet et des tours après CHAQUE action, puis rédige le rapport d'équilibrage.
library;

import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';

class Tally {
  int rounds = 0, actions = 0, turns = 0, timeouts = 0, seconds = 0, maxTurns = 0;
  final wins = <String, int>{}, seats = <String, int>{};
  final powerPlays = <String, int>{}, powerWins = <String, int>{};
  final errors = <String>[];

  void merge(Tally o) {
    rounds += o.rounds;
    actions += o.actions;
    turns += o.turns;
    timeouts += o.timeouts;
    seconds += o.seconds;
    maxTurns = max(maxTurns, o.maxTurns);
    for (final (a, b) in [(wins, o.wins), (seats, o.seats), (powerPlays, o.powerPlays), (powerWins, o.powerWins)]) {
      b.forEach((k, v) => a[k] = (a[k] ?? 0) + v);
    }
    errors.addAll(o.errors);
  }
}

void bump(Map<String, int> m, String k, [int n = 1]) => m[k] = (m[k] ?? 0) + n;

/// Joue une partie complète et vérifie les invariants.
Tally playGame(RulesConfig c, List<BotLevel> levels, int seed) {
  final t = Tally(), rng = Random(seed);
  final ids = [for (var i = 0; i < levels.length; i++) 'p$i'];
  final brains = [for (final l in levels) BotBrain(l, rng)];
  final e = GameEngine.start(c, ids, rng, 0), s = e.state;
  final deck = {for (final x in buildDeck(c)) x.id};
  var now = 0, roundStart = 0, turnStart = s.turnNo;
  final used = <int, Set<String>>{};
  void check(String where) {
    final all = s.allCards;
    if (all.length != deck.length || all.map((x) => x.id).toSet().length != deck.length) {
      throw StateError('$where : ${all.length} cartes au lieu de ${deck.length}');
    }
    if (s.phase == Phase.turn && !s.players[s.current].active) throw StateError('$where : tour d’un joueur inactif');
    if (s.players.any((p) => p.active && p.hand.isEmpty && s.phase == Phase.turn)) {
      throw StateError('$where : joueur sans carte encore actif');
    }
  }

  try {
    for (var guard = 0; s.phase != Phase.gameEnd; guard++) {
      if (guard > 60000) throw StateError('partie sans fin');
      if (s.phase == Phase.roundEnd) {
        e.startRound(now);
        roundStart = now;
        turnStart = s.turnNo;
        used.clear();
        continue;
      }
      final seat = switch (s.phase) {
        Phase.exchange => s.exchanges.first[0],
        Phase.reaction => s.pending!.target,
        _ => s.current,
      };
      final a = brains[seat].decide(GameView.fromJson(s.viewFor(ids[seat], now)));
      if (a == null) throw StateError('bot sans décision en ${s.phase}');
      final before = s.round;
      final err = e.apply(ids[seat], a, now);
      if (err != null) throw StateError('action refusée $a : $err');
      now += 4000 + rng.nextInt(3000); // rythme humain
      t.actions++;
      for (final ev in e.takeEvents()) {
        if (ev.type == 'play' && ev.cards.first.isPower) {
          final k = ev.cards.first.power!.name;
          bump(t.powerPlays, k);
          (used[ev.player] ??= {}).add(k);
        }
      }
      check('manche $before, action ${t.actions}');
      if (s.phase != Phase.roundEnd && s.phase != Phase.gameEnd && now >= s.roundDeadline) {
        e.tick(now);
        t.timeouts++;
      }
      if (s.phase == Phase.roundEnd || s.phase == Phase.gameEnd) {
        t.rounds++;
        t.turns += s.turnNo - turnStart;
        t.maxTurns = max(t.maxTurns, s.turnNo - turnStart);
        t.seconds += (now - roundStart) ~/ 1000;
        final o = s.roundOrder;
        final expected = c.survival ? s.players.length - s.round + 1 : s.players.length;
        if (o.length != expected || o.toSet().length != o.length) throw StateError('classement incohérent $o');
        bump(t.wins, levels[o.first].name);
        bump(t.seats, 'siège ${o.first + 1}');
        for (final k in used[o.first] ?? const <String>{}) {
          bump(t.powerWins, k);
        }
      }
    }
  } on Object catch (x) {
    t.errors.add('${c.mode.name} graine $seed : $x');
  }
  return t;
}

(RulesConfig, List<BotLevel>) scenario(int i) {
  final rng = Random(i);
  final m = GameMode.values[i % GameMode.values.length];
  var n = 2 + (i ~/ GameMode.values.length) % 7;
  if (m == GameMode.duel) n = 2;
  if (m == GameMode.teams) n = const [4, 6, 8][i ~/ 10 % 3];
  if (m == GameMode.survival) n = max(3, n);
  var c = RulesConfig.preset(m, seats: n, rounds: 2);
  if (m == GameMode.custom) {
    // Variantes aléatoires valides.
    do {
      c = RulesConfig(
        mode: m,
        seats: n,
        rounds: 2,
        handSize: 4 + rng.nextInt(7),
        copies: 1 + rng.nextInt(2),
        drawRule: DrawRule.values[rng.nextInt(3)],
        drawAnytime: rng.nextBool(),
        stackAttacks: rng.nextBool(),
        passLocksOut: rng.nextBool(),
        powersInCombos: rng.nextBool(),
        matchEqual: rng.nextBool(),
        matchColor: rng.nextBool(),
        maxCombo: 1 + rng.nextInt(4),
        hierarchy: rng.nextBool(),
        hierarchyPowers: rng.nextBool(),
        lastCardRule: rng.nextBool(),
        powers: {for (final p in Power.values) p: rng.nextInt(7)},
        events: rng.nextBool() ? {...ChaosEvent.values} : const {},
        eventPercent: rng.nextInt(25),
      );
    } while (c.validate().isNotEmpty);
  }
  return (c, [for (var k = 0; k < n; k++) BotLevel.values[rng.nextInt(3)]]);
}

Future<void> main(List<String> args) async {
  final target = args.isEmpty ? 12000 : int.parse(args[0]);
  final sw = Stopwatch()..start();
  final cores = max(2, Platform.numberOfProcessors - 4);
  final byMode = <String, Tally>{}, bySize = <int, Tally>{}, total = Tally();
  final parts = await Future.wait([
    for (var w = 0; w < cores; w++)
      Isolate.run(() {
        final out = <(String, int, Tally)>[];
        var rounds = 0;
        for (var i = w; rounds * cores < target; i += cores) {
          final (c, lv) = scenario(i);
          final t = playGame(c, lv, 1000 + i);
          rounds += max(1, t.rounds);
          out.add((c.mode.name, lv.length, t));
        }
        return out;
      }),
  ]);
  for (final (m, n, t) in parts.expand((x) => x)) {
    (byMode[m] ??= Tally()).merge(t);
    (bySize[n] ??= Tally()).merge(t);
    total.merge(t);
  }
  // Duels de niveaux : même table, un bot de chaque niveau, positions tournantes.
  final ladder = (await Future.wait([
    for (var w = 0; w < cores; w++)
      Isolate.run(() {
        final t = Tally();
        for (var i = w; i < 4000; i += cores) {
          final lv = [for (var k = 0; k < 4; k++) BotLevel.values[(k + i) % 4]];
          t.merge(playGame(const RulesConfig(rounds: 2), lv, 500000 + i));
        }
        return t;
      }),
  ])).reduce((a, b) => a..merge(b));
  total.errors.addAll(ladder.errors);

  final b = StringBuffer()
    ..writeln('# Rapport d’équilibrage')
    ..writeln()
    ..writeln('Généré par `dart run bin/simulate.dart $target` en ${sw.elapsed.inSeconds} s.')
    ..writeln()
    ..writeln('- Manches simulées : **${total.rounds + ladder.rounds}** (dont ${ladder.rounds} pour comparer les bots)')
    ..writeln('- Actions contrôlées une par une : **${total.actions + ladder.actions}**')
    ..writeln('- Erreurs (carte perdue ou en double, tour incohérent, blocage) : **${total.errors.length}**')
    ..writeln('- Manches terminées à la limite de temps : ${total.timeouts} (${pct(total.timeouts, total.rounds)})')
    ..writeln()
    ..writeln('## Par mode')
    ..writeln()
    ..writeln('| Mode | Manches | Tours (moy.) | Tours (max) | Durée moy. | Limite de temps |')
    ..writeln('|---|---|---|---|---|---|');
  byMode.forEach((k, t) => b.writeln(row(k, t)));
  b
    ..writeln()
    ..writeln('## Par nombre de joueurs')
    ..writeln()
    ..writeln('| Joueurs | Manches | Tours (moy.) | Tours (max) | Durée moy. | Limite de temps |')
    ..writeln('|---|---|---|---|---|---|');
  for (final k in bySize.keys.toList()..sort()) {
    b.writeln(row('$k', bySize[k]!));
  }
  b
    ..writeln()
    ..writeln('La durée suppose 4 à 7 secondes par action.')
    ..writeln()
    ..writeln('## Niveaux des bots (une table, un bot de chaque niveau)')
    ..writeln()
    ..writeln('| Niveau | Victoires | Part |')
    ..writeln('|---|---|---|');
  for (final l in BotLevel.values) {
    b.writeln('| ${l.name} | ${ladder.wins[l.name] ?? 0} | ${pct(ladder.wins[l.name] ?? 0, ladder.rounds)} |');
  }
  b
    ..writeln()
    ..writeln('## Avantage de siège (4 joueurs)')
    ..writeln()
    ..writeln('| Siège | Part des victoires |')
    ..writeln('|---|---|');
  for (final k in ladder.seats.keys.toList()..sort()) {
    b.writeln('| $k | ${pct(ladder.seats[k]!, ladder.rounds)} |');
  }
  b
    ..writeln()
    ..writeln('## Pouvoirs (table de 4, mode classique)')
    ..writeln()
    ..writeln('« Vainqueur » : part des manches où le gagnant a joué ce pouvoir au moins une fois.')
    ..writeln()
    ..writeln('| Pouvoir | Utilisations par manche | Vainqueur |')
    ..writeln('|---|---|---|');
  for (final p in Power.values) {
    b.writeln(
      '| ${p.name} | ${((ladder.powerPlays[p.name] ?? 0) / ladder.rounds).toStringAsFixed(2)} '
      '| ${pct(ladder.powerWins[p.name] ?? 0, ladder.rounds)} |',
    );
  }
  stdout.write(b);
  total.errors.take(10).forEach(stderr.writeln);
  if (args.length > 1) File(args[1]).writeAsStringSync(b.toString());
  exit(total.errors.isEmpty ? 0 : 1);
}

String pct(int a, int b) => b == 0 ? '–' : '${(100 * a / b).toStringAsFixed(1)} %';

String row(String k, Tally t) =>
    '| $k | ${t.rounds} | ${(t.turns / t.rounds).toStringAsFixed(1)} | ${t.maxTurns} '
    '| ${t.seconds ~/ t.rounds ~/ 60} min ${(t.seconds ~/ t.rounds % 60).toString().padLeft(2, '0')} '
    '| ${pct(t.timeouts, t.rounds)} |';
