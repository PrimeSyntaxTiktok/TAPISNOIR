/// Progression : expérience, niveaux, succès, défis, catalogue cosmétique et profil.
library;

import 'dart:math';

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
  Cosmetic(CosmeticKind.frame, 'plain', 0),
  Cosmetic(CosmeticKind.frame, 'blue', 150),
  Cosmetic(CosmeticKind.frame, 'violet', 250),
  Cosmetic(CosmeticKind.frame, 'spikes', 500, level: 8),
  Cosmetic(CosmeticKind.frame, 'laurel', 800, level: 15),
  Cosmetic(CosmeticKind.frame, 'flame', 1200, level: 22),
  Cosmetic(CosmeticKind.frame, 'crown', 2000, level: 35),
  Cosmetic(CosmeticKind.title, 'rookie', 0),
  Cosmetic(CosmeticKind.title, 'bluffer', 150),
  Cosmetic(CosmeticKind.title, 'saboteur', 300, level: 4),
  Cosmetic(CosmeticKind.title, 'strategist', 500, level: 10),
  Cosmetic(CosmeticKind.title, 'untouchable', 800, level: 16),
  Cosmetic(CosmeticKind.title, 'tyrant', 1200, level: 24),
  Cosmetic(CosmeticKind.title, 'chaosLord', 3000, level: 50),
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
  Cosmetic(CosmeticKind.effect, 'confetti', 0),
  Cosmetic(CosmeticKind.effect, 'stars', 300),
  Cosmetic(CosmeticKind.effect, 'lightning', 600, level: 9),
  Cosmetic(CosmeticKind.effect, 'embers', 900, level: 17),
  Cosmetic(CosmeticKind.effect, 'vortex', 1600, level: 28),
  Cosmetic(CosmeticKind.banner, 'night', 0),
  Cosmetic(CosmeticKind.banner, 'sunset', 200),
  Cosmetic(CosmeticKind.banner, 'ocean', 200),
  Cosmetic(CosmeticKind.banner, 'forest', 300, level: 5),
  Cosmetic(CosmeticKind.banner, 'plasma', 700, level: 12),
  Cosmetic(CosmeticKind.banner, 'gold', 1800, level: 32),
];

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
  Achievement('shield10', 'shields', 10, 150),
  Achievement('shield75', 'shields', 75, 450),
  Achievement('swap15', 'swaps', 15, 150),
  Achievement('chaos15', 'chaos', 15, 150),
  Achievement('report10', 'reports', 10, 200),
  Achievement('cards1000', 'played', 1000, 300),
  Achievement('online10', 'onlineGames', 10, 250),
  Achievement('tournament1', 'tournamentsWon', 1, 300),
  Achievement('duel10', 'duelsWon', 10, 250),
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
  Challenge('d.combos', 'combos', 5, 60, 60),
  Challenge('d.attacks', 'attacks', 4, 60, 60),
  Challenge('d.shields', 'shields', 2, 70, 70),
  Challenge('d.played', 'played', 40, 60, 60),
  Challenge('d.powers', 'powers', 10, 60, 60),
  Challenge('d.swaps', 'swaps', 2, 70, 70),
];

const List<Challenge> weeklyPool = [
  Challenge('w.games', 'games', 15, 250, 250),
  Challenge('w.wins', 'wins', 6, 300, 300),
  Challenge('w.combos', 'combos', 30, 250, 250),
  Challenge('w.quads', 'quads', 2, 300, 300),
  Challenge('w.attacks', 'attacks', 25, 250, 250),
  Challenge('w.played', 'played', 250, 250, 250),
];

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String weekKey(DateTime d) => dayKey(DateTime.utc(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1)));
String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// Saison = trimestre.
String seasonKey(DateTime d) => '${d.year}-S${(d.month - 1) ~/ 3 + 1}';

List<Challenge> _pick(List<Challenge> pool, String seed, int n) =>
    (List.of(pool)..shuffle(Random(seed.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff)))).take(n).toList();

List<Challenge> dailyChallenges(DateTime d) => _pick(dailyPool, dayKey(d), 3);
List<Challenge> weeklyChallenges(DateTime d) => _pick(weeklyPool, weekKey(d), 3);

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
  String day = '', week = '';
  Map<String, int> dayStats = {}, weekStats = {};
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
    final d = dayKey(now), w = weekKey(now);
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
    }

    add('games', 1);
    if (r.online) add('onlineGames', 1);
    add('seconds', r.seconds);
    if (r.abandoned) {
      add('abandons', 1);
    } else {
      r.stats.forEach(add);
      m['rankSum'] = (m['rankSum'] ?? 0) + r.rank;
    }
    if (r.won && !r.abandoned) {
      add('wins', 1);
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
      for (final c in [...dailyChallenges(now), ...weeklyChallenges(now)]) {
        final v = (c.id.startsWith('d.') ? dayStats : weekStats)[c.stat] ?? 0;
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

  int progressOf(Challenge c) => (c.id.startsWith('d.') ? dayStats : weekStats)[c.stat] ?? 0;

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
  String? buy(Cosmetic c, int nowMs) {
    if (owned.contains(c.key)) return 'owned';
    if (level < c.level) return 'level';
    if (coins < c.price) return 'coins';
    coins -= c.price;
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
    'day': day, 'week': week, 'ds': dayStats, 'ws': weekStats, 'cl': claimed.toList(),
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
      ..claimed = strs(j['cl'])
      ..dayGroups = {for (final e in (j['dg'] as List? ?? const [])) (e as List)[0] as String: e[1] as int}
      ..lastDaily = j['ld'] as String? ?? ''
      ..dailyStreak = j['str'] as int? ?? 0
      ..updatedAt = j['at'] as int? ?? 0;
  }
}
