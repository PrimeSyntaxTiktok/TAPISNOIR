/// Bots. Ils ne reçoivent qu'une [GameView] : les mains adverses leur sont inconnues,
/// exactement comme pour un joueur humain.
library;

import 'dart:math';

import 'boards.dart';
import 'cards.dart';
import 'config.dart';
import 'engine.dart';
import 'rules.dart';
import 'state.dart';

part 'games/bots_games.dart';
part 'games/bots_new.dart';
part 'games/bots_boards.dart';

/// Informations publiques nécessaires à une décision de tour.
class _Sight {
  _Sight({
    required this.config,
    required this.table,
    required this.hand,
    required this.me,
    required this.counts,
    required this.teams,
    required this.direction,
    required this.canDraw,
    required this.canPass,
    required this.drawPlayable,
  });

  final RulesConfig config;
  final TableContext table;
  final List<GameCard> hand;
  final int me;

  /// Nombre de cartes par siège, −1 si le joueur n'est plus en jeu.
  final List<int> counts;
  final List<int> teams;
  final int direction;
  final bool canDraw, canPass;

  /// Probabilité estimée qu'une carte piochée soit jouable.
  final double drawPlayable;

  bool ally(int i) => config.teams && teams[i] == teams[me];

  int next(int from, int dir) {
    final n = counts.length;
    var i = from;
    for (var k = 0; k < n; k++) {
      i = (i + dir + n) % n;
      if (counts[i] >= 0 && i != me) return i;
    }
    return from;
  }

  List<int> get opponents => [
    for (var i = 0; i < counts.length; i++)
      if (i != me && counts[i] >= 0) i,
  ];

  /// Adversaire le plus proche de la victoire (un allié seulement s'il n'y a pas d'autre choix).
  int get leader {
    final o = opponents;
    final foes = o.where((i) => !ally(i)).toList();
    final pool = foes.isEmpty ? o : foes;
    return pool.reduce((a, b) => counts[b] < counts[a] ? b : a);
  }
}

class _Option {
  _Option(this.cards, this.target, this.score);
  final List<GameCard> cards; // vide = passer, voir [draw]
  final int target;
  double score;
  bool draw = false;
}

class BotBrain {
  BotBrain(this.level, this.rng);

  final BotLevel level;
  final Random rng;

  double get _noise => switch (level) {
    BotLevel.easy => 20,
    BotLevel.normal => 6,
    BotLevel.hard => 1,
    BotLevel.expert => 0.5,
  };

  bool _chance(int easy, int normal, int hard, int expert) => rng.nextInt(100) < [easy, normal, hard, expert][level.index];

  /// Temps de réflexion naturel, en millisecondes.
  int thinkMs(GameView v) {
    final turn = v.config.turnSeconds * 1000;
    if (v.game != Game.chaos) return min(_gameThink(v, rng), (turn * 0.5).round());
    final base = 650 + rng.nextInt(900) + min(v.plays.length, 10) * 55;
    return min(base, (turn * 0.5).round());
  }

  bool get noticesForgottenCall => _chance(12, 35, 60, 75);
  bool get remembersCall => _chance(55, 85, 96, 100);

  /// Décision complète, ou `null` si ce n'est pas au bot d'agir.
  Map<String, dynamic>? decide(GameView v) {
    if (v.game != Game.chaos) return _gameDecide(v);
    if (v.mustExchange) {
      return {'a': 'give', 'c': _gift(v.hand).code};
    }
    if (v.mustReact) return _react(v);
    if (!v.myTurn) return null;
    final unseen = _unseen(v);
    final playable = v.config.drawRule == DrawRule.none || unseen.isEmpty ? 0.0 : unseen.where((c) => checkPlay(_noDrawn(v.table), [c]) == null).length / unseen.length;
    final sight = _Sight(
      config: v.config,
      table: v.table,
      hand: v.hand,
      me: v.me,
      counts: [for (final p in v.players) p.active ? p.count : -1],
      teams: [for (final p in v.players) p.team],
      direction: v.direction,
      canDraw: v.canDraw,
      canPass: v.canPass,
      drawPlayable: playable,
    );
    final options = _options(sight, v.plays);
    var best = options.first;
    if (level.index >= BotLevel.hard.index && options.length > 1) {
      final deep = level == BotLevel.expert;
      best = _lookAhead(v, options.take(deep ? 6 : 3).toList(), unseen, worlds: deep ? 14 : 3);
    }
    final a = <String, dynamic>{'tn': v.turnNo};
    if (best.cards.isEmpty) return a..['a'] = best.draw ? 'draw' : 'pass';
    a
      ..['a'] = 'play'
      ..['c'] = GameCard.codes(best.cards);
    if (best.target >= 0) a['g'] = best.target;
    if (v.config.lastCardRule && v.hand.length - best.cards.length == 1 && remembersCall) a['call'] = true;
    return a;
  }

  static TableContext _noDrawn(TableContext t) => TableContext(config: t.config, pile: t.pile, revolution: t.revolution, silence: t.silence);

  static List<GameCard> _unseen(GameView v) {
    final known = {for (final c in v.hand) c.id, for (final c in v.seen) c.id, for (final p in v.pile) ...p.map((c) => c.id)};
    return buildDeck(v.config).where((c) => !known.contains(c.id)).toList();
  }

  GameCard _gift(List<GameCard> hand) {
    if (level == BotLevel.easy) return hand[rng.nextInt(hand.length)];
    final groups = <int, int>{};
    for (final c in hand) {
      if (!c.isPower) groups[c.value] = (groups[c.value] ?? 0) + 1;
    }
    double cost(GameCard c) => c.isPower ? 20 : c.value + (groups[c.value]! - 1) * 4.0;
    return hand.reduce((a, b) => cost(b) < cost(a) ? b : a);
  }

  Map<String, dynamic> _react(GameView v) {
    final x = v.pending!;
    final shield = v.hand.any((c) => c.power == Power.shield);
    final stack = v.config.stackAttacks && v.silence == 0 && x.power == Power.attack && v.hand.any((c) => c.power == Power.attack);
    if (stack && _chance(35, 60, 90, 95)) return {'a': 'react', 'k': 'stack'};
    if (shield) {
      final danger = v.players.any((p) => p.active && p.count <= 3);
      final use = x.power == Power.attack || v.hand.length <= 4 || danger ? _chance(65, 92, 100, 100) : _chance(50, 70, 55, 50);
      if (use) return {'a': 'react', 'k': 'shield'};
    }
    return {'a': 'react', 'k': 'accept'};
  }

  // ------------------------------------------------------------ Évaluation

  List<_Option> _options(_Sight s, List<List<GameCard>> plays) {
    final out = <_Option>[];
    final seen = <String>{};
    for (final p in plays) {
      final c = p.first;
      // Deux pouvoirs identiques ou deux paires équivalentes : une seule évaluation suffit.
      if (c.isPower && !seen.add(c.power!.code)) continue;
      out.add(_score(s, p));
    }
    if (s.canDraw) {
      final urgent = s.counts[s.leader] <= 2 ? 5.0 : 0.0;
      final keen = level == BotLevel.easy ? 3.0 : -6.0;
      out.add(_Option(const [], -1, s.drawPlayable * 10 - (1 - s.drawPlayable) * 8 + urgent + keen)..draw = true);
    }
    // Garder la main vide vite : passer avec un coup jouable n'est rentable que par exception.
    if (s.canPass) out.add(_Option(const [], -1, const [0.0, -4.0, -9.0, -9.0][level.index]));
    for (final o in out) {
      o.score += (rng.nextDouble() - 0.5) * 2 * _noise;
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    return out;
  }

  _Option _score(_Sight s, List<GameCard> play) {
    final c = play.first, left = s.hand.length - play.length;
    final smart = level.index >= BotLevel.hard.index;
    final next = s.next(s.me, s.direction), nextCount = s.counts[next];
    final leader = s.leader, lead = s.counts[leader];
    final nextFoe = !s.ally(next);
    if (!c.isPower) {
      var v = 10.0 * play.length;
      final strength = s.table.strength(c.value);
      v -= strength * (s.table.open ? 0.75 : 0.45);
      final group = s.hand.where((x) => !x.isPower && x.value == c.value).length;
      // Casser une paire ou un triple coûte cher tant que la main est longue.
      if (group > play.length) v -= (smart ? 3.0 : 2.0) * (group - play.length);
      if (smart && s.config.matchColor && play.length == 1) {
        // Garder plusieurs couleurs rend la suite plus souple.
        final same = s.hand.where((x) => x.suit == c.suit).length;
        if (same == 1) v -= 1.5;
      }
      // Quand un adversaire va finir, mieux vaut monter haut pour garder la main.
      if (smart && lead <= 3) v += strength * 0.7;
      if (left == 0) v += 1000;
      return _Option(play, -1, v);
    }
    var v = 1.0;
    var target = -1;
    final stuckPile = !s.table.open && s.table.size == 1 && s.table.strength(s.table.pile.last.value) >= 9;
    switch (c.power!) {
      case Power.attack:
        v += nextFoe
            ? (nextCount <= 2
                  ? 15
                  : nextCount <= 4
                  ? 8
                  : 4)
            : -12;
      case Power.block:
        v += nextFoe ? (nextCount <= 2 ? 12 : 3) : -10;
        if (s.opponents.length == 1) v += 4;
      case Power.reverse:
        final prev = s.next(s.me, -s.direction);
        v += 2;
        if (s.opponents.length == 1) {
          v += 5;
        } else if (nextCount < s.counts[prev]) {
          v += nextCount <= 2 ? 9 : 3;
        }
      case Power.domination:
        v += stuckPile ? 6 : 1;
        if (left <= 4) v += 4;
        if (left == 0) v += 2;
      case Power.shield:
        v -= smart ? 6 : 2;
        if (left <= 1) v += 6;
      case Power.swap:
        target = leader;
        final gain = left - lead;
        v += gain * 4.5 - 4;
        if (left == 0) v -= 1500; // donnerait la victoire à la cible
      case Power.chaos:
        final others = s.opponents.map((i) => s.counts[i]).toList();
        final avg = others.reduce((a, b) => a + b) / others.length;
        v += (left - avg) * 4 - 3;
        if (lead <= 1) v += 10;
        if (left == 0) v -= 1300;
      case Power.steal:
        target = leader;
        v += 10 + (lead <= 2 ? 8 : 0);
        if (left <= 1) v += 10;
    }
    if (smart && left <= 3 && left > 0 && c.power != Power.swap) v += 4; // finir avant tout
    if (s.table.open && left > 3) v -= 3; // une ouverture se fait plutôt avec une petite carte
    if (left == 0) v += 1000;
    return _Option(play, target, v);
  }

  // ------------------------------------------------------------ Anticipation (Difficile et Expert)

  /// Imagine plusieurs répartitions possibles des cartes inconnues et joue la suite.
  _Option _lookAhead(GameView v, List<_Option> options, List<GameCard> unseen, {required int worlds}) {
    if (options.first.score > 500) return options.first;
    final totals = List.filled(options.length, 0.0);
    final rollout = BotBrain(BotLevel.hard, rng);
    for (var w = 0; w < worlds; w++) {
      final pool = List.of(unseen)..shuffle(rng);
      for (var o = 0; o < options.length; o++) {
        final st = _imagine(v, List.of(pool));
        final e = GameEngine(st, rng);
        final opt = options[o];
        final id = v.players[v.me].id;
        e.apply(id, opt.cards.isEmpty ? {'a': opt.draw ? 'draw' : 'pass'} : {'a': 'play', 'c': GameCard.codes(opt.cards), 'g': opt.target, 'call': true}, 0);
        final steps = v.activeSeats.length * 3;
        for (var k = 0; k < steps && st.phase != Phase.roundEnd && st.phase != Phase.gameEnd; k++) {
          if (!st.players[v.me].active) break;
          rollout._quickStep(e);
        }
        totals[o] += _evaluate(st, v.me);
      }
    }
    var best = 0;
    double value(int i) => totals[i] / worlds + options[i].score * 0.12;
    for (var i = 1; i < options.length; i++) {
      if (value(i) > value(best)) best = i;
    }
    return options[best];
  }

  GameState _imagine(GameView v, List<GameCard> pool) {
    final st = GameState(v.config.copyWith(eventPercent: 0), [
      for (final p in v.players)
        PlayerState(p.id, team: p.team)
          ..rank = p.rank
          ..eliminatedRound = p.eliminatedRound,
    ]);
    for (var i = 0; i < v.players.length; i++) {
      if (i == v.me) {
        st.players[i].hand = List.of(v.hand);
      } else {
        final n = min(v.players[i].count, pool.length);
        st.players[i].hand = [for (var k = 0; k < n; k++) pool.removeLast()];
      }
    }
    return st
      ..draw = pool
      ..discard = List.of(v.seen)
      ..pile = [for (final p in v.pile) List.of(p)]
      ..current = v.current
      ..direction = v.direction
      ..lastPlayer = v.lastPlayer
      ..passed = {...v.passed}
      ..drawnIds = {...v.drawnIds}
      ..round = v.round
      ..turnNo = v.turnNo
      ..revolutionUntil = v.turnNo + v.revolution
      ..silenceUntil = v.turnNo + v.silence
      ..doublePower = v.doublePower
      ..roundOrder = List.of(v.roundOrder)
      ..deadline = 1099511627776
      ..roundDeadline = 2199023255552;
  }

  static double _evaluate(GameState st, int me) {
    final p = st.players[me];
    final n = st.players.length;
    if (p.rank > 0) return 14.0 + (n - p.rank) * 3;
    var best = 99, sum = 0, k = 0;
    for (var i = 0; i < n; i++) {
      if (i == me || !st.players[i].active) continue;
      if (st.config.teams && st.players[i].team == p.team) continue;
      best = min(best, st.players[i].hand.length);
      sum += st.players[i].hand.length;
      k++;
    }
    final power = p.hand.where((c) => c.isPower).length;
    return -1.6 * p.hand.length + (k == 0 ? 0 : sum / k * 0.5 + min(best, 6) * 0.5) + power * 0.35;
  }

  /// Coup rapide joué directement sur un état imaginé.
  void _quickStep(GameEngine e) {
    final st = e.state;
    if (st.phase == Phase.reaction) {
      final t = st.players[st.pending!.target];
      final has = t.hand.any((c) => c.power == Power.shield);
      e.apply(t.id, {'a': 'react', 'k': has ? 'shield' : 'accept'}, 0);
      e.takeEvents();
      return;
    }
    final p = st.players[st.current];
    final table = st.table();
    final plays = legalPlays(table, p.hand);
    final o = _options(
      _Sight(
        config: st.config,
        table: table,
        hand: p.hand,
        me: st.current,
        counts: [for (final x in st.players) x.active ? x.hand.length : -1],
        teams: [for (final x in st.players) x.team],
        direction: st.direction,
        canDraw: false,
        canPass: st.pile.isNotEmpty || plays.isEmpty,
        drawPlayable: 0,
      ),
      plays,
    ).first;
    e.apply(p.id, o.cards.isEmpty ? {'a': 'pass'} : {'a': 'play', 'c': GameCard.codes(o.cards), 'g': o.target, 'call': true}, 0);
    e.takeEvents();
  }
}

/// Noms proposés pour les bots.
const List<String> botNames = [
  'Nova', 'Pixel', 'Orion', 'Luna', 'Rico', 'Maya', 'Axel', 'Zephyr', 'Iris', 'Kenzo', 'Jade', 'Milo', //
  'Saphir', 'Echo', 'Nyx', 'Tango', 'Vega', 'Oscar', 'Ruby', 'Blaze', 'Yuki', 'Loki', 'Alba', 'Dash',
];
