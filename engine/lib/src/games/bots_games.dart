part of '../bots.dart';

int _gameThink(GameView v, Random rng) => switch (v.game) {
  Game.bataille => 400 + rng.nextInt(500) + (v.me >= 0 && v.fronts.isNotEmpty && v.fronts[v.me].isNotEmpty ? 800 : 0),
  Game.chevaux => v.die == 0 ? 600 + rng.nextInt(500) : 500 + rng.nextInt(600),
  Game.menteur => 1400 + rng.nextInt(1600),
  Game.puissance4 || Game.reversi || Game.morpion => 700 + rng.nextInt(900),
  Game.dames => 900 + rng.nextInt(1200),
  Game.navale => 600 + rng.nextInt(700),
  Game.yams => (v.info['rl'] ?? 0) == 0 ? 500 + rng.nextInt(400) : 900 + rng.nextInt(900),
  Game.rami => 900 + rng.nextInt(900),
  _ => 850 + rng.nextInt(1000) + min(v.plays.length, 8) * 50,
};

/// Décisions des bots dans les vrais jeux.
extension GameBots on BotBrain {
  Map<String, dynamic>? _gameDecide(GameView v) {
    if (v.me < 0) return null;
    if (v.mustExchange) return v.game == Game.dame ? _dameGive(v) : _giveBack(v);
    if (!v.myTurn) return null;
    final a = switch (v.game) {
      Game.quinze || Game.huit => _matchTurn(v),
      Game.president => _trickTurn(v),
      Game.menteur => _lieTurn(v),
      Game.bataille => <String, dynamic>{'a': 'flip'},
      Game.chevaux => _horseTurn(v),
      Game.belote => _beloteTurn(v),
      Game.dame => _dameTurn(v),
      Game.rami => _ramiTurn(v),
      Game.puissance4 => _p4Turn(v),
      Game.dames => _damesTurn(v),
      Game.reversi => _reversiTurn(v),
      Game.morpion => _morpionTurn(v),
      Game.navale => _navaleTurn(v),
      Game.yams => _yamsTurn(v),
      Game.chaos => <String, dynamic>{},
    };
    return v.game == Game.bataille ? a : (a..['tn'] = v.turnNo);
  }

  double get _blur => (rng.nextDouble() - .5) * _noise * 1.6;

  // ------------------------------------------------------------ +15 et 8 américain

  int _suitOf(GameCard c) => c.suit?.index ?? c.pip?.index ?? -1;

  Map<String, dynamic> _matchTurn(GameView v) {
    final hand = v.hand, blackLoses = v.config.house.contains(HouseRule.blackLoses);
    var next = v.me;
    do {
      next = (next + v.direction + v.players.length) % v.players.length;
    } while (!v.players[next].active && next != v.me);
    final danger = v.players[next].count <= 2;
    List<GameCard> without(List<GameCard> c) => [
      for (final x in hand)
        if (!c.contains(x)) x,
    ];
    int bestSuit(List<GameCard> l) {
      final n = List.filled(4, 0);
      for (final c in l) {
        if (_suitOf(c) >= 0) n[_suitOf(c)]++;
      }
      var b = rng.nextInt(4);
      for (var i = 0; i < 4 && level != BotLevel.easy; i++) {
        if (n[i] > n[b]) b = i;
      }
      return b;
    }

    List<GameCard>? best;
    var score = double.negativeInfinity;
    for (final p in v.plays) {
      final c = p.last, e = effectOf(c), rest = without(p);
      var s = _blur + (p.length - 1) * 6;
      if (rest.isEmpty) {
        s += c.black && blackLoses ? -10000 : 10000;
      } else if (blackLoses && rest.every((x) => x.black) && level != BotLevel.easy) {
        s -= 600; // ne garder que des cartes noires, c'est perdre
      }
      if (e.wild) {
        // Les cartes noires se gardent, mais il faut s'en débarrasser avant la fin.
        s += c.black && blackLoses && hand.length <= 4 ? 14 : -12;
      } else {
        s += rest.where((x) => _suitOf(x) == _suitOf(c)).length * 1.5;
      }
      if (e.draw > 0) s += (danger ? 16 : 4) + e.draw * .4;
      if (e.skip || e.turn) s += danger ? 12 : 3;
      if (e.again) s += 5;
      if (v.debt > 0) s += 30;
      if (c.pip == null && c.special == null) s += c.value * .3;
      if (s > score) {
        score = s;
        best = p;
      }
    }
    if (best == null || score < -400) return {'a': v.drew ? 'pass' : 'draw'};
    final rest = without(best);
    return {
      'a': 'play',
      'c': GameCard.codes(best),
      if (effectOf(best.first).wild) 's': bestSuit(rest),
      if (v.config.lastCardRule && rest.length == 1 && remembersCall) 'call': true,
    };
  }

  // ------------------------------------------------------------ Président

  Map<String, dynamic> _giveBack(GameView v) {
    final n = v.exchanges.firstWhere((e) => e[0] == v.me)[2];
    int count(GameCard c) => v.hand.where((x) => x.value == c.value).length;
    int cost(GameCard c) => (c.value == 2 ? 15 : c.value) + (count(c) - 1) * 3;
    final l = List.of(v.hand)..sort((a, b) => cost(a).compareTo(cost(b)));
    return {'a': 'give', 'c': GameCard.codes(l.take(n))};
  }

  Map<String, dynamic> _trickTurn(GameView v) {
    final t = v.table, twoLoses = v.config.house.contains(HouseRule.twoLoses);
    int count(int value) => v.hand.where((c) => c.value == value).length;
    var danger = false;
    for (final i in v.activeSeats) {
      if (i != v.me && v.players[i].count <= 2) danger = true;
    }
    List<GameCard>? best;
    var score = double.negativeInfinity;
    for (final p in v.plays) {
      final value = p.first.value, f = t.strength(value), left = v.hand.length - p.length;
      var s = _blur;
      if (left == 0) s += value == 2 && twoLoses ? -10000 : 10000;
      if (left > 0 && twoLoses && level != BotLevel.easy && v.hand.where((c) => !p.contains(c)).every((c) => c.value == 2)) s -= 60;
      // Les petites d'abord, sans casser les paires.
      s -= f * (t.open ? 2.2 : 1.5);
      s += p.length * 7;
      s -= (count(value) - p.length) * 6;
      if (f >= 14) s -= v.hand.length > 5 && !danger ? 14 : 2;
      if (p.length == 4) s += 6;
      if (s > score) {
        score = s;
        best = p;
      }
    }
    if (best == null) return {'a': 'pass'};
    final limit = danger || v.hand.length <= 4 ? -60.0 : -30.0;
    if (v.canPass && score < limit) return {'a': 'pass'};
    return {'a': 'play', 'c': GameCard.codes(best)};
  }

  // ------------------------------------------------------------ Menteur

  Map<String, dynamic> _lieTurn(GameView v) {
    final by = <int, List<GameCard>>{};
    for (final c in v.hand) {
      (by[c.value] ??= []).add(c);
    }
    if (v.claim == 0) {
      final ranks = by.keys.toList()
        ..sort((a, b) {
          final r = by[b]!.length.compareTo(by[a]!.length);
          return r != 0 ? r : a.compareTo(b);
        });
      final r = ranks[_chance(45, 25, 10, 5) ? rng.nextInt(ranks.length) : 0];
      final cards = List.of(by[r]!);
      // Un mensonge glissé parmi les vraies cartes.
      if (cards.length < 3 && v.hand.length > cards.length + 1 && _chance(25, 30, 30, 25)) {
        cards.add(v.hand.firstWhere((c) => !cards.contains(c)));
      }
      return {'a': 'play', 'c': GameCard.codes(cards), 'r': r};
    }
    final mine = by[v.claim] ?? const <GameCard>[], laid = v.sizes.last, total = v.sizes.fold(0, (a, b) => a + b);
    var doubt = 4.0 + laid * 9 + max(0, total - 4) * 14 + mine.length * 16 - min(30, total * 2);
    if (mine.isEmpty) doubt += 12;
    if (v.players[v.lastPlayer].count == 0) doubt += 45;
    if (level == BotLevel.easy) doubt = doubt * .6 + 10;
    if (laid + mine.length > 4) doubt = 100; // impossible : il ment
    if (rng.nextInt(100) < doubt) return {'a': 'doubt', 'v': v.sizes.length};
    if (mine.isNotEmpty) return {'a': 'play', 'c': GameCard.codes(mine)};
    final lone = List.of(v.hand)..sort((a, b) => by[a.value]!.length.compareTo(by[b.value]!.length));
    final n = v.hand.length > 6 && _chance(15, 25, 30, 25) ? 2 : 1;
    return {'a': 'play', 'c': GameCard.codes(lone.take(n))};
  }

  // ------------------------------------------------------------ Petits chevaux

  Map<String, dynamic> _horseTurn(GameView v) {
    if (v.die == 0) return {'a': 'roll'};
    final exact = v.config.house.contains(HouseRule.exactHome), n = v.players.length;
    // Adversaires à moins de six cases derrière une case commune.
    int threats(int square) {
      var k = 0;
      for (var o = 0; o < n && square >= 0; o++) {
        if (o == v.me || !v.players[o].active) continue;
        for (final step in v.horses[o]) {
          final at = horseSquare(o, n, step);
          if (at < 0) continue;
          final gap = (square - at + horseLoop) % horseLoop;
          if (gap >= 1 && gap <= 6 && step + gap <= horseLoop) k++;
        }
      }
      return k;
    }

    var best = -1;
    var score = double.negativeInfinity;
    for (final m in horseMoves(v.horses, v.me, v.die, exact: exact)) {
      final from = v.horses[v.me][m], to = horseTarget(v.horses, v.me, m, v.die, exact: exact);
      final square = horseSquare(v.me, n, to);
      var s = _blur + to * .12;
      if (from == 0) s += 16;
      if (to == horseHome) s += 22;
      if (from <= horseLoop && to > horseLoop) s += 14;
      for (var o = 0; o < n && square >= 0; o++) {
        if (o == v.me) continue;
        for (final step in v.horses[o]) {
          if (horseSquare(o, n, step) == square) s += 18 + step * .5;
        }
      }
      s += threats(horseSquare(v.me, n, from)) * 5 - threats(square) * 6;
      if (s > score) {
        score = s;
        best = m;
      }
    }
    return {'a': 'move', 'h': best};
  }
}
