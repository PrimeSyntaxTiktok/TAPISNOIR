part of '../bots.dart';

/// Bots de la Belote, de la Dame de pique, du Rami et du Puissance 4.
extension NewGameBots on BotBrain {
  // ------------------------------------------------------------ Plis

  /// Pli en cours vu par le bot.
  List<GameCard> _trickOf(GameView v) => v.trick;

  GameCard _lowest(List<GameCard> l, int Function(GameCard) cost) => l.reduce((a, b) => cost(b) < cost(a) ? b : a);
  GameCard _highest(List<GameCard> l, int Function(GameCard) cost) => l.reduce((a, b) => cost(b) > cost(a) ? b : a);

  Map<String, dynamic> _card(GameCard c) => {
    'a': 'play',
    'c': [c.code],
  };

  // ------------------------------------------------------------ Belote

  Map<String, dynamic> _beloteTurn(GameView v) {
    final bid = v.info['bid'] ?? 0;
    if (bid > 0) return _beloteBid(v, bid);
    final trump = v.trump, legal = v.plays.map((x) => x.first).toList(), t = _trickOf(v);
    if (legal.length == 1 || _chance(35, 10, 2, 0)) return _card(legal[rng.nextInt(legal.length)]);
    int pts(GameCard c) => belotePoints(c, trump) * 10 + beloteRank(c, trump);
    if (t.isEmpty) {
      // On entame avec un as hors atout, sinon avec la plus petite carte.
      final aces = legal.where((c) => c.value == 14 && c.pip!.index != trump).toList();
      if (aces.isNotEmpty) return _card(aces.first);
      final plain = legal.where((c) => c.pip!.index != trump).toList();
      return _card(_lowest(plain.isEmpty ? legal : plain, pts));
    }
    final partnerWins = t.length >= 2 && trickWinner(t, trump, beloteRank) == t.length - 2;
    if (partnerWins) {
      final plain = legal.where((c) => c.pip!.index != trump).toList();
      return _card(_highest(plain.isEmpty ? legal : plain, (c) => belotePoints(c, trump) * 10 - beloteRank(c, trump)));
    }
    final winners = [
      for (final c in legal)
        if (trickWinner([...t, c], trump, beloteRank) == t.length) c,
    ];
    if (winners.isNotEmpty) return _card(_lowest(winners, (c) => beloteRank(c, trump) + (c.pip!.index == trump ? 200 : 0)));
    return _card(_lowest(legal, pts));
  }

  Map<String, dynamic> _beloteBid(GameView v, int round) {
    final up = v.pile.isEmpty ? null : v.pile.first.first;
    double strength(int suit) {
      final hand = [...v.hand, ?up];
      var s = 0.0;
      for (final c in hand) {
        if (c.pip!.index == suit) {
          s += switch (c.value) {
            11 => 3.5,
            9 => 2.5,
            14 => 1.5,
            10 => 1.2,
            _ => 0.7,
          };
        } else if (c.value == 14) {
          s += 1;
        }
      }
      return s + _blur * .15;
    }

    final need = const [4.0, 4.8, 5.2, 5.2][level.index];
    if (up == null) return {'a': 'bid'};
    if (round == 1) return strength(up.pip!.index) >= need ? {'a': 'bid', 's': up.pip!.index} : {'a': 'bid'};
    var best = -1, bestS = 0.0;
    for (var s = 0; s < 4; s++) {
      if (s == up.pip!.index) continue;
      final x = strength(s);
      if (x > bestS) {
        best = s;
        bestS = x;
      }
    }
    return bestS >= need ? {'a': 'bid', 's': best} : {'a': 'bid'};
  }

  // ------------------------------------------------------------ Dame de pique

  int _danger(GameCard c) => c.pip == Pip.spade && c.value >= 12 ? 40 + c.value : (c.pip == Pip.heart ? 20 + c.value : c.value);

  Map<String, dynamic> _dameGive(GameView v) {
    final l = List.of(v.hand)..sort((a, b) => _danger(b).compareTo(_danger(a)));
    if (_chance(40, 10, 0, 0)) l.shuffle(rng);
    return {'a': 'give', 'c': GameCard.codes(l.take(3))};
  }

  Map<String, dynamic> _dameTurn(GameView v) {
    final legal = v.plays.map((x) => x.first).toList(), t = _trickOf(v);
    if (legal.length == 1 || _chance(35, 10, 2, 0)) return _card(legal[rng.nextInt(legal.length)]);
    if (t.isEmpty) {
      final safe = legal.where((c) => !(c.pip == Pip.spade && c.value >= 12)).toList();
      return _card(_lowest(safe.isEmpty ? legal : safe, _danger));
    }
    final lead = t.first.pip, follow = legal.first.pip == lead;
    if (!follow) {
      // Défausse : la dame de pique d'abord, puis le cœur le plus fort, puis la plus grosse carte.
      return _card(_highest(legal, _danger));
    }
    final top = t.where((c) => c.pip == lead).map((c) => c.value).reduce(max);
    final under = legal.where((c) => c.value < top).toList();
    if (under.isNotEmpty) return _card(_highest(under, (c) => c.value));
    final last = t.length == v.players.length - 1, clean = t.every((c) => damePoints(c) == 0);
    final noQueen = legal.where((c) => !(c.pip == Pip.spade && c.value == 12)).toList();
    final pool = noQueen.isEmpty ? legal : noQueen;
    return _card(last && clean ? _highest(pool, (c) => c.value) : _lowest(pool, (c) => c.value));
  }

  // ------------------------------------------------------------ Rami

  Map<String, dynamic> _ramiTurn(GameView v) {
    final opened = v.info['o${v.me}'] == 1, hand = v.hand;
    if (!v.drew) {
      final top = v.seen.isEmpty ? null : v.seen.last;
      if (top != null && !isJoker(top) && _chance(10, 50, 85, 95)) {
        final with_ = _findMelds([...hand, top]).where((m) => m.contains(top));
        if (with_.isNotEmpty) return {'a': 'take'};
      }
      return {'a': 'draw'};
    }
    final melds = _findMelds(hand);
    final score = melds.fold(0, (a, m) => a + meldScore(arrangeMeld(m) ?? m));
    if (melds.isNotEmpty && (opened || score >= RamiEngine.openPoints) && _chance(60, 90, 100, 100)) {
      return {
        'a': 'meld',
        'm': [for (final m in melds) GameCard.codes(m)],
      };
    }
    if (opened && hand.length > 1) {
      for (var k = 0; k < v.pile.length; k++) {
        for (final c in hand) {
          if (arrangeMeld([...v.pile[k], c]) != null) {
            return {
              'a': 'add',
              'k': k,
              'c': [c.code],
            };
          }
        }
      }
    }
    final taken = v.info['tk'];
    final pool = hand.where((c) => c.id != taken && !isJoker(c)).toList();
    final l = pool.isEmpty ? hand : pool;
    int keep(GameCard c) {
      var s = 0;
      for (final o in hand) {
        if (o.id == c.id || isJoker(o)) continue;
        if (o.value == c.value && o.pip != c.pip) s += 6;
        if (o.pip == c.pip && (o.value - c.value).abs() == 1) s += 6;
        if (o.pip == c.pip && (o.value - c.value).abs() == 2) s += 3;
      }
      return s * 10 - ramiPenalty(c) + (_blur * 4).round();
    }

    return _card(_lowest(l, keep));
  }

  /// Combinaisons disjointes trouvées dans la main, les plus riches d'abord.
  List<List<GameCard>> _findMelds(List<GameCard> hand) {
    final jokers = hand.where(isJoker).toList(), nat = hand.where((c) => !isJoker(c)).toList();
    final cands = <List<GameCard>>[];
    // Brelans et carrés.
    for (var v = 2; v <= 14; v++) {
      final byPip = <Pip, GameCard>{};
      for (final c in nat) {
        if (c.value == v) byPip.putIfAbsent(c.pip!, () => c);
      }
      final l = byPip.values.toList();
      if (l.length >= 3) cands.add(l);
      if (l.length == 2 && jokers.isNotEmpty) cands.add([...l, jokers.first]);
    }
    // Suites.
    for (final p in Pip.values) {
      final byVal = <int, GameCard>{};
      for (final c in nat) {
        if (c.pip == p) byVal.putIfAbsent(c.value, () => c);
      }
      final vals = byVal.keys.toList()..sort();
      for (var i = 0; i < vals.length; i++) {
        var run = [byVal[vals[i]]!];
        for (var j = i + 1; j < vals.length && vals[j] == vals[j - 1] + 1; j++) {
          run = [...run, byVal[vals[j]]!];
          if (run.length >= 3) cands.add(run);
        }
        if (jokers.isNotEmpty && i + 1 < vals.length && vals[i + 1] - vals[i] <= 2) {
          cands.add([byVal[vals[i]]!, byVal[vals[i + 1]]!, jokers.first]);
        }
      }
    }
    cands.removeWhere((m) => arrangeMeld(m) == null);
    cands.sort((a, b) => meldScore(arrangeMeld(b)!).compareTo(meldScore(arrangeMeld(a)!)));
    final used = <int>{}, out = <List<GameCard>>[];
    for (final m in cands) {
      if (m.any((c) => used.contains(c.id))) continue;
      out.add(m);
      used.addAll(m.map((c) => c.id));
    }
    return out;
  }

  // ------------------------------------------------------------ Puissance 4

  Map<String, dynamic> _p4Turn(GameView v) {
    final g = [for (final r in v.horses) List.of(r)], me = v.me + 1;
    final cols = [for (final c in const [3, 2, 4, 1, 5, 0, 6]) if (p4Drop(g, c) >= 0) c];
    if (_chance(30, 8, 0, 0)) return {'a': 'drop', 'k': cols[rng.nextInt(cols.length)]};
    final depth = const [2, 4, 6, 7][level.index];
    var best = cols.first, bestS = -1 << 30;
    for (final c in cols) {
      final r = p4Drop(g, c);
      g[r][c] = me;
      final s = p4Line(g, r, c).isNotEmpty ? 1 << 20 : -_p4Search(g, 3 - me, depth - 1, -(1 << 30), 1 << 30);
      g[r][c] = 0;
      if (s > bestS) {
        best = c;
        bestS = s;
      }
    }
    return {'a': 'drop', 'k': best};
  }

  int _p4Search(List<List<int>> g, int who, int depth, int alpha, int beta) {
    final cols = [for (final c in const [3, 2, 4, 1, 5, 0, 6]) if (p4Drop(g, c) >= 0) c];
    if (cols.isEmpty) return 0;
    if (depth <= 0) return _p4Eval(g, who);
    var best = -1 << 30;
    for (final c in cols) {
      final r = p4Drop(g, c);
      g[r][c] = who;
      final s = p4Line(g, r, c).isNotEmpty ? (1 << 20) + depth : -_p4Search(g, 3 - who, depth - 1, -beta, -alpha);
      g[r][c] = 0;
      if (s > best) best = s;
      if (best > alpha) alpha = best;
      if (alpha >= beta) break;
    }
    return best;
  }

  /// Valeur de la grille pour [who] : fenêtres de quatre encore ouvertes.
  int _p4Eval(List<List<int>> g, int who) {
    var s = 0;
    for (var r = 0; r < p4Rows; r++) {
      if (g[r][3] == who) s += 3;
      if (g[r][3] == 3 - who) s -= 3;
    }
    for (final (dr, dc) in const [(0, 1), (1, 0), (1, 1), (1, -1)]) {
      for (var r = 0; r < p4Rows; r++) {
        for (var c = 0; c < p4Cols; c++) {
          final er = r + dr * 3, ec = c + dc * 3;
          if (er < 0 || er >= p4Rows || ec < 0 || ec >= p4Cols) continue;
          var mine = 0, theirs = 0;
          for (var k = 0; k < 4; k++) {
            final x = g[r + dr * k][c + dc * k];
            if (x == who) mine++;
            if (x == 3 - who) theirs++;
          }
          if (theirs == 0) s += const [0, 1, 4, 16, 0][mine];
          if (mine == 0) s -= const [0, 1, 5, 20, 0][theirs];
        }
      }
    }
    return s;
  }
}
