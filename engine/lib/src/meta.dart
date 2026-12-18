/// Progression : expérience, niveaux, succès, défis, catalogue cosmétique et profil.
library;

import 'dart:math';

import 'config.dart';
import 'rating.dart';

// -------------------------------------------------------------------- Niveaux

/// Nombre de niveaux avant les paliers « prestige » (modifiable sans autre changement).
const int maxLevel = 100;

/// Expérience nécessaire pour passer du niveau [level] au suivant.
int xpForLevel(int level) => 120 + 30 * (min(level, maxLevel) - 1);

({int level, int into, int need}) levelOf(int xp) {
  var level = 1, rest = xp;
  while (rest >= xpForLevel(level)) {
    rest -= xpForLevel(level);
    level++;
  }
  return (level: level, into: rest, need: xpForLevel(level));
}

// ----------------------------------------------------------------- Cosmétiques

enum CosmeticKind { back, table, avatar, frame, title, emote, effect, banner }

class Cosmetic {
  const Cosmetic(this.kind, this.id, this.price, {this.level = 1});
  final CosmeticKind kind;
  final String id;

  /// Prix en Chaos Coins (0 = offert).
  final int price;
  final int level;
  String get key => '${kind.name}.$id';

  /// 0 commun, 1 rare, 2 épique, 3 légendaire.
  int get tier => price >= 2000 ? 3 : price >= 900 ? 2 : price >= 400 ? 1 : 0;
}

const List<Cosmetic> cosmetics = [
  Cosmetic(CosmeticKind.back, 'classic', 0),
  Cosmetic(CosmeticKind.back, 'neon', 300),
  Cosmetic(CosmeticKind.back, 'carbon', 350),
  Cosmetic(CosmeticKind.back, 'royal', 500, level: 5),
  Cosmetic(CosmeticKind.back, 'ice', 600, level: 8),
  Cosmetic(CosmeticKind.back, 'fire', 600, level: 8),
  Cosmetic(CosmeticKind.back, 'cyber', 800, level: 12),
  Cosmetic(CosmeticKind.back, 'galaxy', 1000, level: 18),
  Cosmetic(CosmeticKind.back, 'holo', 1500, level: 25),
  Cosmetic(CosmeticKind.back, 'gold', 2500, level: 40),
  Cosmetic(CosmeticKind.back, 'chess', 400, level: 2),
  Cosmetic(CosmeticKind.back, 'tartan', 450, level: 3),
  Cosmetic(CosmeticKind.back, 'velvet', 500, level: 3),
  Cosmetic(CosmeticKind.back, 'sunburst', 600, level: 4),
  Cosmetic(CosmeticKind.back, 'honeycomb', 550, level: 5),
  Cosmetic(CosmeticKind.back, 'deco', 700, level: 6),
  Cosmetic(CosmeticKind.back, 'waves', 650, level: 7),
  Cosmetic(CosmeticKind.back, 'sakura', 800, level: 9),
  Cosmetic(CosmeticKind.back, 'guilloche', 900, level: 10),
  Cosmetic(CosmeticKind.back, 'scales', 900, level: 12),
  Cosmetic(CosmeticKind.back, 'pearl', 1000, level: 14),
  Cosmetic(CosmeticKind.back, 'emerald', 1200, level: 15),
  Cosmetic(CosmeticKind.back, 'ruby', 1200, level: 15),
  Cosmetic(CosmeticKind.back, 'sapphire', 1200, level: 15),
  Cosmetic(CosmeticKind.back, 'aurora', 1400, level: 20),
  Cosmetic(CosmeticKind.back, 'obsidian', 1800, level: 24),
  Cosmetic(CosmeticKind.back, 'diamond', 3500, level: 50),
  Cosmetic(CosmeticKind.table, 'casino', 0),
  Cosmetic(CosmeticKind.table, 'dark', 0),
  Cosmetic(CosmeticKind.table, 'wood', 350),
  Cosmetic(CosmeticKind.table, 'neon', 450),
  Cosmetic(CosmeticKind.table, 'marble', 600, level: 6),
  Cosmetic(CosmeticKind.table, 'royal', 800, level: 10),
  Cosmetic(CosmeticKind.table, 'future', 900, level: 14),
  Cosmetic(CosmeticKind.table, 'volcano', 1200, level: 20),
  Cosmetic(CosmeticKind.table, 'galaxy', 1500, level: 26),
  Cosmetic(CosmeticKind.table, 'custom', 2000, level: 30),
  Cosmetic(CosmeticKind.table, 'chess', 450, level: 2),
  Cosmetic(CosmeticKind.table, 'velvet', 500, level: 3),
  Cosmetic(CosmeticKind.table, 'desert', 600, level: 5),
  Cosmetic(CosmeticKind.table, 'carbon', 650, level: 6),
  Cosmetic(CosmeticKind.table, 'emerald', 700, level: 7),
  Cosmetic(CosmeticKind.table, 'jungle', 750, level: 8),
  Cosmetic(CosmeticKind.table, 'ocean', 800, level: 9),
  Cosmetic(CosmeticKind.table, 'ice', 900, level: 12),
  Cosmetic(CosmeticKind.table, 'sakura', 900, level: 12),
  Cosmetic(CosmeticKind.table, 'midnight', 1100, level: 16),
  Cosmetic(CosmeticKind.table, 'aurora', 1600, level: 24),
  Cosmetic(CosmeticKind.table, 'gold', 2500, level: 38),
  Cosmetic(CosmeticKind.avatar, 'fox', 0),
  Cosmetic(CosmeticKind.avatar, 'robot', 0),
  Cosmetic(CosmeticKind.avatar, 'cat', 0),
  Cosmetic(CosmeticKind.avatar, 'ghost', 0),
  Cosmetic(CosmeticKind.avatar, 'owl', 0),
  Cosmetic(CosmeticKind.avatar, 'alien', 0),
  Cosmetic(CosmeticKind.avatar, 'panda', 200),
  Cosmetic(CosmeticKind.avatar, 'ninja', 250),
  Cosmetic(CosmeticKind.avatar, 'pirate', 250),
  Cosmetic(CosmeticKind.avatar, 'wizard', 400, level: 5),
  Cosmetic(CosmeticKind.avatar, 'skull', 500, level: 10),
  Cosmetic(CosmeticKind.avatar, 'dragon', 900, level: 18),
  Cosmetic(CosmeticKind.avatar, 'king', 1500, level: 30),
  Cosmetic(CosmeticKind.avatar, 'phoenix', 2200, level: 45),
  Cosmetic(CosmeticKind.avatar, 'rabbit', 200),
  Cosmetic(CosmeticKind.avatar, 'frog', 200),
  Cosmetic(CosmeticKind.avatar, 'bear', 250),
  Cosmetic(CosmeticKind.avatar, 'lion', 300, level: 2),
  Cosmetic(CosmeticKind.avatar, 'wolf', 300, level: 2),
  Cosmetic(CosmeticKind.avatar, 'tiger', 400, level: 4),
  Cosmetic(CosmeticKind.avatar, 'vampire', 700, level: 12),
  Cosmetic(CosmeticKind.avatar, 'unicorn', 900, level: 15),
  Cosmetic(CosmeticKind.avatar, 'astronaut', 1000, level: 16),
  Cosmetic(CosmeticKind.avatar, 'samurai', 1200, level: 20),
  Cosmetic(CosmeticKind.avatar, 'joker', 1500, level: 26),
  Cosmetic(CosmeticKind.avatar, 'queen', 1800, level: 30),
  Cosmetic(CosmeticKind.frame, 'plain', 0),
  Cosmetic(CosmeticKind.frame, 'blue', 150),
  Cosmetic(CosmeticKind.frame, 'violet', 250),
  Cosmetic(CosmeticKind.frame, 'spikes', 500, level: 8),
  Cosmetic(CosmeticKind.frame, 'laurel', 800, level: 15),
  Cosmetic(CosmeticKind.frame, 'flame', 1200, level: 22),
  Cosmetic(CosmeticKind.frame, 'crown', 2000, level: 35),
  Cosmetic(CosmeticKind.frame, 'gold', 600, level: 6),
  Cosmetic(CosmeticKind.frame, 'neon', 700, level: 8),
  Cosmetic(CosmeticKind.frame, 'ice', 800, level: 9),
  Cosmetic(CosmeticKind.frame, 'emerald', 900, level: 10),
  Cosmetic(CosmeticKind.frame, 'ruby', 900, level: 10),
  Cosmetic(CosmeticKind.frame, 'thorns', 1000, level: 14),
  Cosmetic(CosmeticKind.frame, 'stars', 1100, level: 16),
  Cosmetic(CosmeticKind.frame, 'aurora', 1400, level: 20),
  Cosmetic(CosmeticKind.frame, 'wings', 1800, level: 26),
  Cosmetic(CosmeticKind.frame, 'diamond', 2600, level: 40),
  Cosmetic(CosmeticKind.title, 'rookie', 0),
  Cosmetic(CosmeticKind.title, 'bluffer', 150),
  Cosmetic(CosmeticKind.title, 'saboteur', 300, level: 4),
  Cosmetic(CosmeticKind.title, 'strategist', 500, level: 10),
  Cosmetic(CosmeticKind.title, 'untouchable', 800, level: 16),
  Cosmetic(CosmeticKind.title, 'tyrant', 1200, level: 24),
  Cosmetic(CosmeticKind.title, 'chaosLord', 3000, level: 50),
  Cosmetic(CosmeticKind.title, 'lucky', 200),
  Cosmetic(CosmeticKind.title, 'croupier', 250, level: 2),
  Cosmetic(CosmeticKind.title, 'joker', 300, level: 3),
  Cosmetic(CosmeticKind.title, 'jockey', 300, level: 3),
  Cosmetic(CosmeticKind.title, 'gambler', 400, level: 4),
  Cosmetic(CosmeticKind.title, 'detective', 450, level: 5),
  Cosmetic(CosmeticKind.title, 'shark', 500, level: 6),
  Cosmetic(CosmeticKind.title, 'nightOwl', 500, level: 6),
  Cosmetic(CosmeticKind.title, 'ace', 600, level: 8),
  Cosmetic(CosmeticKind.title, 'liar', 600, level: 8),
  Cosmetic(CosmeticKind.title, 'president', 700, level: 10),
  Cosmetic(CosmeticKind.title, 'plusKing', 800, level: 12),
  Cosmetic(CosmeticKind.title, 'warlord', 900, level: 14),
  Cosmetic(CosmeticKind.title, 'maestro', 1000, level: 16),
  Cosmetic(CosmeticKind.title, 'iceCold', 1100, level: 18),
  Cosmetic(CosmeticKind.title, 'virtuoso', 1300, level: 20),
  Cosmetic(CosmeticKind.title, 'mastermind', 1500, level: 24),
  Cosmetic(CosmeticKind.title, 'oracle', 1700, level: 28),
  Cosmetic(CosmeticKind.title, 'magnate', 2000, level: 32),
  Cosmetic(CosmeticKind.title, 'phantom', 2200, level: 36),
  Cosmetic(CosmeticKind.title, 'emperor', 2600, level: 42),
  Cosmetic(CosmeticKind.title, 'immortal', 3200, level: 48),
  Cosmetic(CosmeticKind.title, 'undefeated', 3600, level: 55),
  Cosmetic(CosmeticKind.title, 'blackLegend', 5000, level: 60),
  Cosmetic(CosmeticKind.emote, 'laugh', 0),
  Cosmetic(CosmeticKind.emote, 'cool', 0),
  Cosmetic(CosmeticKind.emote, 'angry', 0),
  Cosmetic(CosmeticKind.emote, 'cry', 0),
  Cosmetic(CosmeticKind.emote, 'wow', 150),
  Cosmetic(CosmeticKind.emote, 'evil', 250),
  Cosmetic(CosmeticKind.emote, 'sleep', 250),
  Cosmetic(CosmeticKind.emote, 'boom', 400, level: 6),
  Cosmetic(CosmeticKind.emote, 'heart', 400, level: 6),
  Cosmetic(CosmeticKind.emote, 'clown', 700, level: 14),
  Cosmetic(CosmeticKind.emote, 'wink', 150),
  Cosmetic(CosmeticKind.emote, 'tongue', 150),
  Cosmetic(CosmeticKind.emote, 'love', 250, level: 2),
  Cosmetic(CosmeticKind.emote, 'sweat', 250, level: 3),
  Cosmetic(CosmeticKind.emote, 'nerd', 300, level: 4),
  Cosmetic(CosmeticKind.emote, 'money', 400, level: 6),
  Cosmetic(CosmeticKind.emote, 'ice', 450, level: 7),
  Cosmetic(CosmeticKind.emote, 'fire', 500, level: 8),
  Cosmetic(CosmeticKind.emote, 'star', 600, level: 10),
  Cosmetic(CosmeticKind.emote, 'crown', 900, level: 16),
  Cosmetic(CosmeticKind.effect, 'confetti', 0),
  Cosmetic(CosmeticKind.effect, 'stars', 300),
  Cosmetic(CosmeticKind.effect, 'lightning', 600, level: 9),
  Cosmetic(CosmeticKind.effect, 'embers', 900, level: 17),
  Cosmetic(CosmeticKind.effect, 'vortex', 1600, level: 28),
  Cosmetic(CosmeticKind.effect, 'hearts', 400, level: 3),
  Cosmetic(CosmeticKind.effect, 'snow', 500, level: 5),
  Cosmetic(CosmeticKind.effect, 'bubbles', 550, level: 6),
  Cosmetic(CosmeticKind.effect, 'petals', 700, level: 10),
  Cosmetic(CosmeticKind.effect, 'cards', 900, level: 13),
  Cosmetic(CosmeticKind.effect, 'coins', 1100, level: 16),
  Cosmetic(CosmeticKind.effect, 'fireworks', 1400, level: 20),
  Cosmetic(CosmeticKind.effect, 'goldrain', 2400, level: 36),
  Cosmetic(CosmeticKind.banner, 'night', 0),
  Cosmetic(CosmeticKind.banner, 'sunset', 200),
  Cosmetic(CosmeticKind.banner, 'ocean', 200),
  Cosmetic(CosmeticKind.banner, 'forest', 300, level: 5),
  Cosmetic(CosmeticKind.banner, 'plasma', 700, level: 12),
  Cosmetic(CosmeticKind.banner, 'gold', 1800, level: 32),
  Cosmetic(CosmeticKind.banner, 'crimson', 250),
  Cosmetic(CosmeticKind.banner, 'rose', 250, level: 2),
  Cosmetic(CosmeticKind.banner, 'jungle', 300, level: 3),
  Cosmetic(CosmeticKind.banner, 'desert', 350, level: 4),
  Cosmetic(CosmeticKind.banner, 'carbon', 400, level: 5),
  Cosmetic(CosmeticKind.banner, 'ice', 450, level: 6),
  Cosmetic(CosmeticKind.banner, 'sakura', 600, level: 8),
  Cosmetic(CosmeticKind.banner, 'storm', 650, level: 9),
  Cosmetic(CosmeticKind.banner, 'lava', 700, level: 10),
  Cosmetic(CosmeticKind.banner, 'emerald', 800, level: 12),
  Cosmetic(CosmeticKind.banner, 'neon', 900, level: 14),
  Cosmetic(CosmeticKind.banner, 'midnight', 1000, level: 16),
  Cosmetic(CosmeticKind.banner, 'royal', 1200, level: 20),
  Cosmetic(CosmeticKind.banner, 'aurora', 1500, level: 24),
  Cosmetic(CosmeticKind.banner, 'cosmos', 1800, level: 28),
  Cosmetic(CosmeticKind.banner, 'diamond', 3000, level: 45),
];

/// Offres du jour : quatre objets payants à -30 %, les mêmes pour tout le monde.
List<Cosmetic> dailyOffers(DateTime d) {
  final l = [for (final c in cosmetics) if (c.price > 0) c];
  l.shuffle(Random(dayKey(d).codeUnits.fold<int>(11, (a, c) => (a * 37 + c) & 0x7fffffff)));
  return l.take(4).toList();
}

int offerPrice(Cosmetic c) => c.price * 7 ~/ 100 * 10;

Cosmetic? cosmeticByKey(String key) {
  for (final c in cosmetics) {
    if (c.key == key) return c;
  }
  return null;
}

// ----------------------------------------------------------------- Résultat de partie

class GameReport {
  const GameReport({
    required this.mode,
    required this.rank,
    required this.players,
    this.online = false,
    this.ranked = false,
    this.won = false,
    this.abandoned = false,
    this.seconds = 0,
    this.rounds = 1,
    this.stats = const {},
    this.opponents = const [],
    this.ratingDelta = 0,
  });

  final String mode;
  final int rank, players, seconds, rounds, ratingDelta;
  final bool online, ranked, won, abandoned;
  final Map<String, int> stats;

  /// Identifiants des adversaires humains (vide contre des bots).
  final List<String> opponents;
}

class RewardSummary {
  int xp = 0, coins = 0, levelBefore = 1, levelAfter = 1;
  List<String> achievements = [];
  List<String> challenges = [];
}

// ----------------------------------------------------------------- Succès

class Achievement {
  const Achievement(this.id, this.stat, this.goal, this.coins);
  final String id, stat;
  final int goal, coins;
}

const List<Achievement> achievements = [
  Achievement('firstGame', 'games', 1, 50),
  Achievement('games10', 'games', 10, 100),
  Achievement('games50', 'games', 50, 250),
  Achievement('games200', 'games', 200, 600),
  Achievement('firstWin', 'wins', 1, 80),
  Achievement('wins10', 'wins', 10, 200),
  Achievement('wins50', 'wins', 50, 500),
  Achievement('streak3', 'bestStreak', 3, 150),
  Achievement('streak7', 'bestStreak', 7, 400),
  Achievement('combo25', 'combos', 25, 150),
  Achievement('combo150', 'combos', 150, 400),
  Achievement('quad1', 'quads', 1, 150),
  Achievement('quad10', 'quads', 10, 500),
  Achievement('attack25', 'attacks', 25, 120),
  Achievement('attack200', 'attacks', 200, 450),
  Achievement('report10', 'reports', 10, 200),
  Achievement('cards1000', 'played', 1000, 300),
  Achievement('online10', 'onlineGames', 10, 250),
  Achievement('tournament1', 'tournamentsWon', 1, 300),
  Achievement('games500', 'games', 500, 1200),
  Achievement('wins100', 'wins', 100, 900),
  Achievement('wins250', 'wins', 250, 2000),
  Achievement('streak12', 'bestStreak', 12, 900),
  Achievement('cards5000', 'played', 5000, 800),
  Achievement('online50', 'onlineGames', 50, 600),
  Achievement('online200', 'onlineGames', 200, 1500),
  Achievement('ranked10', 'ranked', 10, 300),
  Achievement('ranked100', 'ranked', 100, 1200),
  Achievement('rankWin25', 'rankedWins', 25, 800),
  Achievement('podium25', 'podiums', 25, 400),
  Achievement('podium100', 'podiums', 100, 1000),
  Achievement('stack25', 'stacks', 25, 300),
  Achievement('plus15', 'plus15', 1, 200),
  Achievement('plus15x10', 'plus15', 10, 600),
  Achievement('caught10', 'caught', 10, 250),
  Achievement('caught50', 'caught', 50, 700),
  Achievement('war25', 'wars', 25, 300),
  Achievement('capture25', 'captures', 25, 300),
  Achievement('six50', 'sixes', 50, 300),
  Achievement('revol5', 'revolutions', 5, 300),
  Achievement('contract50', 'contracts', 50, 500),
  Achievement('belote10', 'belotes', 10, 300),
  Achievement('capot5', 'capots', 5, 600),
  Achievement('tricks500', 'tricks', 500, 400),
  Achievement('moon1', 'moons', 1, 400),
  Achievement('clean25', 'clean', 25, 300),
  Achievement('rami1', 'ramis', 1, 400),
  Achievement('outs25', 'outs', 25, 400),
  Achievement('melds100', 'melds', 100, 300),
  Achievement('fours25', 'fours', 25, 300),
  Achievement('jumps50', 'jumps', 50, 300),
  Achievement('kings10', 'kings', 10, 350),
  Achievement('flips500', 'flips', 500, 350),
  Achievement('wipeout1', 'wipeouts', 1, 500),
  Achievement('fives25', 'fives', 25, 300),
  Achievement('sunk50', 'sunk', 50, 350),
  Achievement('hits200', 'hits', 200, 400),
  Achievement('yams1', 'yams', 1, 300),
  Achievement('yams10', 'yams', 10, 800),
  Achievement('bonus10', 'bonus', 10, 400),
  Achievement('play.quinze', 'g.quinze', 25, 200),
  Achievement('play.president', 'g.president', 25, 200),
  Achievement('play.huit', 'g.huit', 25, 200),
  Achievement('play.menteur', 'g.menteur', 25, 200),
  Achievement('play.bataille', 'g.bataille', 25, 200),
  Achievement('play.chevaux', 'g.chevaux', 25, 200),
  Achievement('play.belote', 'g.belote', 25, 200),
  Achievement('play.dame', 'g.dame', 25, 200),
  Achievement('play.rami', 'g.rami', 25, 200),
  Achievement('play.puissance4', 'g.puissance4', 25, 200),
  Achievement('play.dames', 'g.dames', 25, 200),
  Achievement('play.reversi', 'g.reversi', 25, 200),
  Achievement('play.morpion', 'g.morpion', 25, 200),
  Achievement('play.navale', 'g.navale', 25, 200),
  Achievement('play.yams', 'g.yams', 25, 200),
  Achievement('win.quinze', 'v.quinze', 10, 300),
  Achievement('win.president', 'v.president', 10, 300),
  Achievement('win.huit', 'v.huit', 10, 300),
  Achievement('win.menteur', 'v.menteur', 10, 300),
  Achievement('win.bataille', 'v.bataille', 10, 300),
  Achievement('win.chevaux', 'v.chevaux', 10, 300),
  Achievement('win.belote', 'v.belote', 10, 300),
  Achievement('win.dame', 'v.dame', 10, 300),
  Achievement('win.rami', 'v.rami', 10, 300),
  Achievement('win.puissance4', 'v.puissance4', 10, 300),
  Achievement('win.dames', 'v.dames', 10, 300),
  Achievement('win.reversi', 'v.reversi', 10, 300),
  Achievement('win.morpion', 'v.morpion', 10, 300),
  Achievement('win.navale', 'v.navale', 10, 300),
  Achievement('win.yams', 'v.yams', 10, 300),
  Achievement('master.quinze', 'v.quinze', 50, 900),
  Achievement('master.president', 'v.president', 50, 900),
  Achievement('master.huit', 'v.huit', 50, 900),
  Achievement('master.menteur', 'v.menteur', 50, 900),
  Achievement('master.bataille', 'v.bataille', 50, 900),
  Achievement('master.chevaux', 'v.chevaux', 50, 900),
  Achievement('master.belote', 'v.belote', 50, 900),
  Achievement('master.dame', 'v.dame', 50, 900),
  Achievement('master.rami', 'v.rami', 50, 900),
  Achievement('master.puissance4', 'v.puissance4', 50, 900),
  Achievement('master.dames', 'v.dames', 50, 900),
  Achievement('master.reversi', 'v.reversi', 50, 900),
  Achievement('master.morpion', 'v.morpion', 50, 900),
  Achievement('master.navale', 'v.navale', 50, 900),
  Achievement('master.yams', 'v.yams', 50, 900),
];

// ----------------------------------------------------------------- Défis

class Challenge {
  const Challenge(this.id, this.stat, this.goal, this.coins, this.xp);
  final String id, stat;
  final int goal, coins, xp;
}

const List<Challenge> dailyPool = [
  Challenge('d.games', 'games', 3, 60, 60),
  Challenge('d.wins', 'wins', 1, 80, 80),
  Challenge('d.wins2', 'wins', 2, 120, 120),
  Challenge('d.played', 'played', 40, 60, 60),
  Challenge('d.combos', 'combos', 5, 60, 60),
  Challenge('d.attacks', 'attacks', 4, 60, 60),
  Challenge('d.powers', 'powers', 10, 60, 60),
  Challenge('d.online', 'onlineGames', 2, 80, 80),
  Challenge('d.podiums', 'podiums', 2, 80, 80),
  Challenge('d.ranked', 'ranked', 1, 70, 70),
  Challenge('d.stacks', 'stacks', 2, 70, 70),
  Challenge('d.bigPlus', 'bigPlus', 1, 70, 70),
  Challenge('d.caught', 'caught', 2, 80, 80),
  Challenge('d.wars', 'wars', 2, 60, 60),
  Challenge('d.sixes', 'sixes', 3, 60, 60),
  Challenge('d.captures', 'captures', 2, 70, 70),
  Challenge('d.revol', 'revolutions', 1, 90, 90),
  Challenge('d.quads', 'quads', 1, 80, 80),
  Challenge('d.g.quinze', 'g.quinze', 2, 60, 60),
  Challenge('d.g.president', 'g.president', 2, 60, 60),
  Challenge('d.g.huit', 'g.huit', 2, 60, 60),
  Challenge('d.g.menteur', 'g.menteur', 2, 60, 60),
  Challenge('d.g.bataille', 'g.bataille', 1, 60, 60),
  Challenge('d.g.chevaux', 'g.chevaux', 1, 60, 60),
  Challenge('d.v.quinze', 'v.quinze', 1, 90, 90),
  Challenge('d.v.president', 'v.president', 1, 90, 90),
  Challenge('d.v.huit', 'v.huit', 1, 90, 90),
  Challenge('d.v.menteur', 'v.menteur', 1, 90, 90),
  Challenge('d.v.bataille', 'v.bataille', 1, 90, 90),
  Challenge('d.v.chevaux', 'v.chevaux', 1, 90, 90),
  Challenge('d.g.belote', 'g.belote', 1, 60, 60),
  Challenge('d.g.dame', 'g.dame', 1, 60, 60),
  Challenge('d.g.rami', 'g.rami', 1, 60, 60),
  Challenge('d.g.puissance4', 'g.puissance4', 1, 60, 60),
  Challenge('d.v.belote', 'v.belote', 1, 90, 90),
  Challenge('d.v.dame', 'v.dame', 1, 90, 90),
  Challenge('d.v.rami', 'v.rami', 1, 90, 90),
  Challenge('d.v.puissance4', 'v.puissance4', 1, 90, 90),
  Challenge('d.g.dames', 'g.dames', 1, 60, 60),
  Challenge('d.g.reversi', 'g.reversi', 1, 60, 60),
  Challenge('d.g.morpion', 'g.morpion', 1, 60, 60),
  Challenge('d.g.navale', 'g.navale', 1, 60, 60),
  Challenge('d.g.yams', 'g.yams', 1, 60, 60),
  Challenge('d.v.dames', 'v.dames', 1, 90, 90),
  Challenge('d.v.reversi', 'v.reversi', 1, 90, 90),
  Challenge('d.v.morpion', 'v.morpion', 1, 90, 90),
  Challenge('d.v.navale', 'v.navale', 1, 90, 90),
  Challenge('d.v.yams', 'v.yams', 1, 90, 90),
  Challenge('d.jumps', 'jumps', 4, 60, 60),
  Challenge('d.kings', 'kings', 1, 80, 80),
  Challenge('d.flips', 'flips', 40, 60, 60),
  Challenge('d.fives', 'fives', 1, 70, 70),
  Challenge('d.sunk', 'sunk', 3, 70, 70),
  Challenge('d.hits', 'hits', 12, 60, 60),
  Challenge('d.bonus', 'bonus', 1, 90, 90),
  Challenge('d.tricks', 'tricks', 12, 60, 60),
  Challenge('d.contracts', 'contracts', 2, 80, 80),
  Challenge('d.belotes', 'belotes', 1, 70, 70),
  Challenge('d.clean', 'clean', 2, 70, 70),
  Challenge('d.melds', 'melds', 4, 60, 60),
  Challenge('d.layoffs', 'layoffs', 3, 60, 60),
  Challenge('d.outs', 'outs', 1, 80, 80),
  Challenge('d.fours', 'fours', 2, 70, 70),
];

const List<Challenge> weeklyPool = [
  Challenge('w.games', 'games', 15, 250, 250),
  Challenge('w.wins', 'wins', 6, 300, 300),
  Challenge('w.combos', 'combos', 30, 250, 250),
  Challenge('w.quads', 'quads', 2, 300, 300),
  Challenge('w.attacks', 'attacks', 25, 250, 250),
  Challenge('w.played', 'played', 250, 250, 250),
  Challenge('w.online', 'onlineGames', 10, 300, 300),
  Challenge('w.podiums', 'podiums', 10, 300, 300),
  Challenge('w.ranked', 'ranked', 5, 300, 300),
  Challenge('w.rankWins', 'rankedWins', 3, 350, 350),
  Challenge('w.stacks', 'stacks', 10, 250, 250),
  Challenge('w.plus15', 'plus15', 2, 300, 300),
  Challenge('w.caught', 'caught', 10, 300, 300),
  Challenge('w.wars', 'wars', 10, 250, 250),
  Challenge('w.captures', 'captures', 10, 250, 250),
  Challenge('w.sixes', 'sixes', 15, 250, 250),
  Challenge('w.revol', 'revolutions', 3, 300, 300),
  Challenge('w.g.quinze', 'g.quinze', 8, 250, 250),
  Challenge('w.g.president', 'g.president', 8, 250, 250),
  Challenge('w.g.huit', 'g.huit', 8, 250, 250),
  Challenge('w.g.menteur', 'g.menteur', 8, 250, 250),
  Challenge('w.g.bataille', 'g.bataille', 8, 250, 250),
  Challenge('w.g.chevaux', 'g.chevaux', 8, 250, 250),
  Challenge('w.v.quinze', 'v.quinze', 4, 320, 320),
  Challenge('w.v.president', 'v.president', 4, 320, 320),
  Challenge('w.v.huit', 'v.huit', 4, 320, 320),
  Challenge('w.v.menteur', 'v.menteur', 4, 320, 320),
  Challenge('w.v.bataille', 'v.bataille', 3, 320, 320),
  Challenge('w.v.chevaux', 'v.chevaux', 3, 320, 320),
  Challenge('w.g.belote', 'g.belote', 8, 250, 250),
  Challenge('w.g.dame', 'g.dame', 8, 250, 250),
  Challenge('w.g.rami', 'g.rami', 8, 250, 250),
  Challenge('w.g.puissance4', 'g.puissance4', 8, 250, 250),
  Challenge('w.v.belote', 'v.belote', 3, 320, 320),
  Challenge('w.v.dame', 'v.dame', 3, 320, 320),
  Challenge('w.v.rami', 'v.rami', 3, 320, 320),
  Challenge('w.v.puissance4', 'v.puissance4', 3, 320, 320),
  Challenge('w.g.dames', 'g.dames', 8, 250, 250),
  Challenge('w.g.reversi', 'g.reversi', 8, 250, 250),
  Challenge('w.g.morpion', 'g.morpion', 8, 250, 250),
  Challenge('w.g.navale', 'g.navale', 8, 250, 250),
  Challenge('w.g.yams', 'g.yams', 8, 250, 250),
  Challenge('w.v.dames', 'v.dames', 3, 320, 320),
  Challenge('w.v.reversi', 'v.reversi', 3, 320, 320),
  Challenge('w.v.morpion', 'v.morpion', 3, 320, 320),
  Challenge('w.v.navale', 'v.navale', 3, 320, 320),
  Challenge('w.v.yams', 'v.yams', 3, 320, 320),
  Challenge('w.jumps', 'jumps', 25, 250, 250),
  Challenge('w.kings', 'kings', 5, 300, 300),
  Challenge('w.flips', 'flips', 200, 250, 250),
  Challenge('w.sunk', 'sunk', 15, 250, 250),
  Challenge('w.yams', 'yams', 1, 350, 350),
  Challenge('w.tricks', 'tricks', 60, 250, 250),
  Challenge('w.contracts', 'contracts', 8, 300, 300),
  Challenge('w.capots', 'capots', 1, 350, 350),
  Challenge('w.queens', 'queens', 3, 250, 250),
  Challenge('w.melds', 'melds', 20, 250, 250),
  Challenge('w.outs', 'outs', 4, 300, 300),
  Challenge('w.fours', 'fours', 8, 250, 250),
];

const List<Challenge> monthlyPool = [
  Challenge('m.games', 'games', 60, 900, 900),
  Challenge('m.wins', 'wins', 25, 1100, 1100),
  Challenge('m.played', 'played', 1000, 900, 900),
  Challenge('m.online', 'onlineGames', 40, 1000, 1000),
  Challenge('m.podiums', 'podiums', 40, 1000, 1000),
  Challenge('m.ranked', 'ranked', 20, 1000, 1000),
  Challenge('m.rankWins', 'rankedWins', 10, 1200, 1200),
  Challenge('m.combos', 'combos', 120, 900, 900),
  Challenge('m.caught', 'caught', 30, 1000, 1000),
  Challenge('m.captures', 'captures', 30, 900, 900),
  Challenge('m.g.quinze', 'g.quinze', 25, 900, 900),
  Challenge('m.g.president', 'g.president', 25, 900, 900),
  Challenge('m.g.huit', 'g.huit', 25, 900, 900),
  Challenge('m.g.menteur', 'g.menteur', 25, 900, 900),
  Challenge('m.g.bataille', 'g.bataille', 25, 900, 900),
  Challenge('m.g.chevaux', 'g.chevaux', 25, 900, 900),
  Challenge('m.v.quinze', 'v.quinze', 10, 1100, 1100),
  Challenge('m.v.president', 'v.president', 10, 1100, 1100),
  Challenge('m.v.huit', 'v.huit', 10, 1100, 1100),
  Challenge('m.v.menteur', 'v.menteur', 10, 1100, 1100),
  Challenge('m.v.bataille', 'v.bataille', 10, 1100, 1100),
  Challenge('m.v.chevaux', 'v.chevaux', 10, 1100, 1100),
  Challenge('m.g.belote', 'g.belote', 25, 900, 900),
  Challenge('m.g.dame', 'g.dame', 25, 900, 900),
  Challenge('m.g.rami', 'g.rami', 25, 900, 900),
  Challenge('m.g.puissance4', 'g.puissance4', 25, 900, 900),
  Challenge('m.v.belote', 'v.belote', 10, 1100, 1100),
  Challenge('m.v.dame', 'v.dame', 10, 1100, 1100),
  Challenge('m.v.rami', 'v.rami', 10, 1100, 1100),
  Challenge('m.v.puissance4', 'v.puissance4', 10, 1100, 1100),
  Challenge('m.g.dames', 'g.dames', 25, 900, 900),
  Challenge('m.g.reversi', 'g.reversi', 25, 900, 900),
  Challenge('m.g.morpion', 'g.morpion', 25, 900, 900),
  Challenge('m.g.navale', 'g.navale', 25, 900, 900),
  Challenge('m.g.yams', 'g.yams', 25, 900, 900),
  Challenge('m.v.dames', 'v.dames', 10, 1100, 1100),
  Challenge('m.v.reversi', 'v.reversi', 10, 1100, 1100),
  Challenge('m.v.morpion', 'v.morpion', 10, 1100, 1100),
  Challenge('m.v.navale', 'v.navale', 10, 1100, 1100),
  Challenge('m.v.yams', 'v.yams', 10, 1100, 1100),
  Challenge('m.fives', 'fives', 20, 1000, 1000),
  Challenge('m.yams', 'yams', 3, 1100, 1100),
  Challenge('m.kings', 'kings', 20, 1000, 1000),
  Challenge('m.tricks', 'tricks', 250, 900, 900),
  Challenge('m.contracts', 'contracts', 30, 1000, 1000),
  Challenge('m.moons', 'moons', 1, 1100, 1100),
  Challenge('m.outs', 'outs', 15, 1000, 1000),
  Challenge('m.ramis', 'ramis', 1, 1100, 1100),
  Challenge('m.fours', 'fours', 30, 900, 900),
];

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String weekKey(DateTime d) => dayKey(DateTime.utc(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1)));
String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// Saison = trimestre.
String seasonKey(DateTime d) => '${d.year}-S${(d.month - 1) ~/ 3 + 1}';

List<Challenge> _pick(List<Challenge> pool, String seed, int n) =>
    (List.of(pool)..shuffle(Random(seed.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff)))).take(n).toList();

List<Challenge> dailyChallenges(DateTime d) => _pick(dailyPool, dayKey(d), 5);
List<Challenge> weeklyChallenges(DateTime d) => _pick(weeklyPool, weekKey(d), 4);
List<Challenge> monthlyChallenges(DateTime d) => _pick(monthlyPool, monthKey(d), 4);

const List<int> dailyRewards = [40, 50, 60, 80, 100, 120, 200];

// ----------------------------------------------------------------- Profil

class HistoryEntry {
  const HistoryEntry(this.at, this.mode, this.rank, this.players, this.online, this.coins, this.ratingDelta);
  final int at, rank, players, coins, ratingDelta;
  final String mode;
  final bool online;

  List<dynamic> toJson() => [at, mode, rank, players, online, coins, ratingDelta];
  static HistoryEntry fromJson(List<dynamic> j) => HistoryEntry(
    j[0] as int, j[1] as String, j[2] as int, j[3] as int, j[4] as bool, j[5] as int, j[6] as int, //
  );
}

class Profile {
  String name = '';
  int xp = 0, coins = 200, rating = startRating, rankedGames = 0;
  Map<String, int> online = {}, offline = {};
  Map<String, int> modes = {};
  Set<String> unlocked = {};
  Set<String> owned = {for (final c in cosmetics) if (c.price == 0) c.key};
  Map<String, String> equipped = {
    'back': 'classic', 'table': 'casino', 'avatar': 'fox', 'frame': 'plain', //
    'title': 'rookie', 'effect': 'confetti', 'banner': 'night',
  };
  List<HistoryEntry> history = [];
  String day = '', week = '', month = '';
  Map<String, int> dayStats = {}, weekStats = {}, monthStats = {};
  Set<String> claimed = {};

  /// Parties récompensées aujourd'hui par groupe d'adversaires (anti-abus).
  Map<String, int> dayGroups = {};
  String lastDaily = '';
  int dailyStreak = 0;
  int updatedAt = 0;

  int stat(String k) => (online[k] ?? 0) + (offline[k] ?? 0);
  int get level => levelOf(xp).level;
  double winRate(Map<String, int> m) => (m['games'] ?? 0) == 0 ? 0 : (m['wins'] ?? 0) / m['games']!;
  double avgRank(Map<String, int> m) => (m['games'] ?? 0) == 0 ? 0 : (m['rankSum'] ?? 0) / m['games']!;
  String? get favoriteMode =>
      modes.isEmpty ? null : modes.entries.reduce((a, b) => b.value > a.value ? b : a).key;

  void refreshPeriods(DateTime now) {
    final d = dayKey(now), w = weekKey(now), mo = monthKey(now);
    if (day != d) {
      day = d;
      dayStats = {};
      dayGroups = {};
      claimed.removeWhere((c) => c.startsWith('d.'));
    }
    if (week != w) {
      week = w;
      weekStats = {};
      claimed.removeWhere((c) => c.startsWith('w.'));
    }
    if (month != mo) {
      month = mo;
      monthStats = {};
      claimed.removeWhere((c) => c.startsWith('m.'));
    }
  }

  /// [boost] : événement en cours (1 = normal), borné à 3.
  RewardSummary apply(GameReport r, DateTime now, {double boost = 1}) {
    refreshPeriods(now);
    final s = RewardSummary()..levelBefore = level;
    final m = r.online ? online : offline;
    void add(String k, int n) {
      if (n == 0) return;
      m[k] = (m[k] ?? 0) + n;
      dayStats[k] = (dayStats[k] ?? 0) + n;
      weekStats[k] = (weekStats[k] ?? 0) + n;
      monthStats[k] = (monthStats[k] ?? 0) + n;
    }

    final g = GameMode.values.asNameMap()[r.mode]?.game ?? Game.quinze;
    final game = (g == Game.chaos ? Game.quinze : g).name;
    add('games', 1);
    add('g.$game', 1);
    if (r.ranked) add('ranked', 1);
    if (r.online) add('onlineGames', 1);
    add('seconds', r.seconds);
    if (r.abandoned) {
      add('abandons', 1);
    } else {
      r.stats.forEach(add);
      m['rankSum'] = (m['rankSum'] ?? 0) + r.rank;
      if (r.rank <= (r.players >= 4 ? 3 : 1)) add('podiums', 1);
    }
    if (r.won && !r.abandoned) {
      add('wins', 1);
      add('v.$game', 1);
      if (r.ranked) add('rankedWins', 1);
      if (r.mode == 'tournament') add('tournamentsWon', 1);
      if (r.mode == 'duel') add('duelsWon', 1);
      m['streak'] = (m['streak'] ?? 0) + 1;
      m['bestStreak'] = max(m['bestStreak'] ?? 0, m['streak']!);
    } else {
      m['streak'] = 0;
    }
    modes[r.mode] = (modes[r.mode] ?? 0) + 1;
    if (r.ranked) {
      rating = max(0, rating + r.ratingDelta);
      rankedGames++;
    }
    if (!r.abandoned) {
      var factor = r.online ? 1.0 : 0.5;
      if (r.online && !r.ranked) {
        final g = (List.of(r.opponents)..sort()).join('|');
        final k = dayGroups[g] = (dayGroups[g] ?? 0) + 1;
        if (g.isEmpty) factor = 0.5;
        if (k > 5) factor *= 0.5;
        if (k > 10) factor *= 0.3;
      }
      final beat = r.players - r.rank;
      var xpGain = 25 + 12 * r.rounds + beat * 8 + (r.won ? 40 : 0) + min(r.stats['combos'] ?? 0, 12) * 3;
      if (r.mode == 'tournament') xpGain += 30;
      factor *= boost.clamp(1, 3);
      s.xp = (xpGain * factor).round();
      s.coins = ((12 + 4 * r.rounds + beat * 3 + (r.won ? 25 : 0)) * factor).round();
      for (final a in achievements) {
        if (unlocked.contains(a.id) || stat2(a.stat) < a.goal) continue;
        unlocked.add(a.id);
        s.achievements.add(a.id);
        s.coins += a.coins;
        s.xp += a.coins ~/ 2;
      }
      for (final c in [...dailyChallenges(now), ...weeklyChallenges(now), ...monthlyChallenges(now)]) {
        final v = progressOf(c);
        if (v >= c.goal && !claimed.contains(c.id) && !s.challenges.contains(c.id)) s.challenges.add(c.id);
      }
      xp += s.xp;
      coins += s.coins;
    }
    s.levelAfter = level;
    // Chaque niveau gagné rapporte des pièces.
    final gain = (s.levelAfter - s.levelBefore) * 50;
    coins += gain;
    s.coins += gain;
    history.insert(
      0,
      HistoryEntry(now.millisecondsSinceEpoch, r.mode, r.abandoned ? r.players : r.rank, r.players, r.online, s.coins, r.ratingDelta),
    );
    if (history.length > 60) history.removeLast();
    updatedAt = now.millisecondsSinceEpoch;
    return s;
  }

  /// Cumul en ligne + hors ligne, sauf pour les records.
  int stat2(String k) => k == 'bestStreak' ? max(online[k] ?? 0, offline[k] ?? 0) : stat(k);

  int progressOf(Challenge c) => (c.id.startsWith('d.') ? dayStats : c.id.startsWith('w.') ? weekStats : monthStats)[c.stat] ?? 0;

  bool claim(Challenge c, DateTime now) {
    refreshPeriods(now);
    if (claimed.contains(c.id) || progressOf(c) < c.goal) return false;
    claimed.add(c.id);
    coins += c.coins;
    xp += c.xp;
    updatedAt = now.millisecondsSinceEpoch;
    return true;
  }

  bool canClaimDaily(DateTime now) => lastDaily != dayKey(now);

  int claimDaily(DateTime now) {
    if (!canClaimDaily(now)) return 0;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    dailyStreak = lastDaily == yesterday ? dailyStreak + 1 : 1;
    lastDaily = dayKey(now);
    final n = dailyRewards[(dailyStreak - 1) % dailyRewards.length];
    coins += n;
    updatedAt = now.millisecondsSinceEpoch;
    return n;
  }

  /// Renvoie `null` si l'achat réussit, sinon la clé d'erreur.
  /// [price] : prix d'une offre du jour, sinon le prix normal.
  String? buy(Cosmetic c, int nowMs, {int? price}) {
    final cost = price ?? c.price;
    if (owned.contains(c.key)) return 'owned';
    if (level < c.level) return 'level';
    if (coins < cost) return 'coins';
    coins -= cost;
    owned.add(c.key);
    updatedAt = nowMs;
    return null;
  }

  bool equip(Cosmetic c, int nowMs) {
    if (!owned.contains(c.key) || c.kind == CosmeticKind.emote) return false;
    equipped[c.kind.name] = c.id;
    updatedAt = nowMs;
    return true;
  }

  Map<String, dynamic> toJson() => {
    'name': name, 'xp': xp, 'coins': coins, 'rating': rating, 'rg': rankedGames, //
    'on': online, 'off': offline, 'modes': modes, 'unl': unlocked.toList(),
    'own': owned.toList(), 'eq': equipped, 'hist': [for (final h in history) h.toJson()],
    'day': day, 'week': week, 'mo': month, 'ds': dayStats, 'ws': weekStats, 'ms': monthStats, 'cl': claimed.toList(),
    'dg': [for (final e in dayGroups.entries) [e.key, e.value]],
    'ld': lastDaily, 'str': dailyStreak, 'at': updatedAt,
  };

  static Profile fromJson(Map<dynamic, dynamic> j) {
    Map<String, int> ints(dynamic m) => {...?(m as Map?)?.cast<String, int>()};
    Set<String> strs(dynamic l) => {for (final x in (l as List? ?? const [])) x as String};
    final p = Profile();
    return p
      ..name = j['name'] as String? ?? ''
      ..xp = j['xp'] as int? ?? 0
      ..coins = j['coins'] as int? ?? 0
      ..rating = j['rating'] as int? ?? startRating
      ..rankedGames = j['rg'] as int? ?? 0
      ..online = ints(j['on'])
      ..offline = ints(j['off'])
      ..modes = ints(j['modes'])
      ..unlocked = strs(j['unl'])
      ..owned = {...p.owned, ...strs(j['own'])}
      ..equipped = {...p.equipped, ...?(j['eq'] as Map?)?.cast<String, String>()}
      ..history = [for (final h in (j['hist'] as List? ?? const [])) HistoryEntry.fromJson(h as List)]
      ..day = j['day'] as String? ?? ''
      ..week = j['week'] as String? ?? ''
      ..dayStats = ints(j['ds'])
      ..weekStats = ints(j['ws'])
      ..month = j['mo'] as String? ?? ''
      ..monthStats = ints(j['ms'])
      ..claimed = strs(j['cl'])
      ..dayGroups = {for (final e in (j['dg'] as List? ?? const [])) (e as List)[0] as String: e[1] as int}
      ..lastDaily = j['ld'] as String? ?? ''
      ..dailyStreak = j['str'] as int? ?? 0
      ..updatedAt = j['at'] as int? ?? 0;
  }
}
