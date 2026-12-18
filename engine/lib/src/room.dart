/// Salon : membres, lancement, bots, déconnexions, discussion et arbitrage.
///
/// La même classe sert au mode hors ligne, au Wi-Fi local et à Firebase : seul le
/// transport change. Les messages sortants sont des « canaux » à dernière valeur
/// (`lobby`, `game`, `chat`, `emote`, `err`, `bye`) : en rater un ne désynchronise rien.
library;

import 'dart:math';

import 'bots.dart';
import 'config.dart';
import 'engine.dart';
import 'rating.dart';
import 'state.dart';

/// À incrémenter quand le format des messages devient incompatible.
const int protocolVersion = 3;

enum RoomStatus { lobby, playing, finished }

class RoomMember {
  RoomMember(this.id, this.name, {this.isBot = false});
  final String id;
  String name;
  bool isBot;
  String avatar = 'fox', frame = 'plain', title = 'rookie', back = 'classic';
  int level = 1, rating = startRating, games = 0;
  bool connected = true, spectator = false, left = false, ready = false;

  /// Un bot joue temporairement à la place de ce joueur.
  bool auto = false;

  /// Application en arrière-plan : son tour lui est signalé par une notification.
  bool away = false;
  int lostAt = 0;

  Map<String, dynamic> toJson() => {
    'id': id, 'n': name, 'bot': isBot, 'av': avatar, 'fr': frame, 'ti': title, 'bk': back, //
    'lv': level, 'rt': rating, 'gm': games, 'on': connected, 'sp': spectator, 'lf': left, 'au': auto, 'rd': ready, 'aw': away,
  };

  static RoomMember fromJson(Map<dynamic, dynamic> j) => RoomMember(j['id'] as String, j['n'] as String, isBot: j['bot'] as bool)
    ..avatar = j['av'] as String
    ..frame = j['fr'] as String
    ..title = j['ti'] as String
    ..back = j['bk'] as String
    ..level = j['lv'] as int
    ..rating = j['rt'] as int
    ..games = j['gm'] as int
    ..connected = j['on'] as bool
    ..spectator = j['sp'] as bool
    ..left = j['lf'] as bool
    ..auto = j['au'] as bool
    ..ready = j['rd'] as bool
    ..away = j['aw'] as bool? ?? false;
}

typedef RoomSend = void Function(String to, String channel, Map<String, dynamic> payload);

class RoomHost {
  RoomHost({
    required this.hostId,
    required this.code,
    required this.config,
    required this.send,
    required this.clock,
    Random? rng,
    this.isPublic = false,
    this.ranked = false,
    this.graceMs = 12000,
    this.roundPauseMs = 15000,
    this.onChange,
  }) : rng = rng ?? Random.secure();

  String hostId;
  final String code;
  RulesConfig config;
  final RoomSend send;
  final int Function() clock;
  final Random rng;
  final bool isPublic, ranked;
  final int graceMs, roundPauseMs;

  /// Appelé après chaque changement durable (sauvegarde, reprise par un autre hôte).
  void Function()? onChange;

  final List<RoomMember> members = [];
  RoomStatus status = RoomStatus.lobby;
  GameEngine? engine;
  String gameId = '';
  int startedAt = 0;
  final Set<String> banned = {};

  final List<(int, GameEvent)> _log = [];
  int _seq = 0;
  final List<Map<String, dynamic>> _chat = [];
  int _chatSeq = 0;
  final List<List<dynamic>> _emotes = [];
  int _emoteSeq = 0;
  final Map<String, List<String>> _seen = {};
  final Map<String, List<int>> _talk = {};
  final Map<String, int> _botAt = {};
  final List<(int, String, Map<String, dynamic>)> _later = [];
  int _nextRoundAt = 0;
  int _botCount = 0;

  Iterable<RoomMember> get seated => members.where((m) => !m.spectator && !m.left);
  RoomMember? member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  // ------------------------------------------------------------ Entrées

  void receive(String from, Map<dynamic, dynamic> msg) {
    final aid = msg['id'];
    if (aid is String) {
      final seen = _seen[from] ??= [];
      if (seen.contains(aid)) return; // action dupliquée
      seen.add(aid);
      if (seen.length > 64) seen.removeAt(0);
    }
    String? err;
    try {
      err = _handle(from, msg);
    } on Object {
      err = 'malformed';
    }
    if (err != null) send(from, 'err', {'id': aid, 'code': err, 'at': ++_seq});
  }

  String? _handle(String from, Map<dynamic, dynamic> msg) {
    final t = msg['t'];
    if (t == 'hello') return _hello(from, msg);
    final m = member(from);
    if (m == null || m.left) return 'notMember';
    final admin = from == hostId;
    if (m.auto && t == 'act') m.auto = false;
    switch (t) {
      case 'act':
        return _act(from, msg['a'] as Map);
      case 'sync':
        setConnected(from, true);
        _pushAll(only: from);
        return null;
      case 'chat':
        return _say(m, msg['m'] as String);
      case 'quick':
        return _say(m, null, quick: msg['k'] as String);
      case 'emote':
        if (!_mayTalk(from)) return 'slowDown';
        _emotes.add([++_emoteSeq, from, '${msg['e']}'.substring(0, min(12, '${msg['e']}'.length))]);
        if (_emotes.length > 6) _emotes.removeAt(0);
        _broadcast('emote', {'l': _emotes});
        return null;
      case 'away':
        m.away = msg['v'] == true;
        _lobby();
        return null;
      case 'ready':
        m.ready = true;
        _lobby();
        if (status == RoomStatus.playing && seated.where((x) => !x.isBot && x.connected).every((x) => x.ready)) {
          _nextRoundAt = min(_nextRoundAt, clock() + 600);
        }
        return null;
      case 'leave':
        _leave(m);
        return null;
      case 'cfg' when admin:
        if (status == RoomStatus.playing) return 'inGame';
        final c = RulesConfig.fromJson(msg['cfg'] as Map);
        final bad = c.validate();
        if (bad.isNotEmpty) return 'config.${bad.first}';
        if (seated.length > c.seats) return 'config.tooManyPlayers';
        config = c;
        _lobby();
        return null;
      case 'bot' when admin:
        return _addBot(msg['lv'] as String?);
      case 'kick' when admin:
        final w = member('${msg['who']}');
        if (w == null || w.id == hostId) return 'badTarget';
        if (!w.isBot) banned.add(w.id);
        send(w.id, 'bye', {'why': 'kicked'});
        _leave(w);
        return null;
      case 'host' when admin:
        final w = member('${msg['who']}');
        if (w == null || w.isBot || !w.connected || w.left) return 'badTarget';
        hostId = w.id;
        _lobby();
        return null;
      case 'start' when admin:
        return start();
      case 'lobby' when admin:
        if (status != RoomStatus.finished) return 'inGame';
        _toLobby();
        return null;
      case 'cfg' || 'bot' || 'kick' || 'host' || 'start' || 'lobby':
        return 'hostOnly';
    }
    return 'unknownAction';
  }

  String? _hello(String from, Map<dynamic, dynamic> msg) {
    if (banned.contains(from)) return 'banned';
    if (msg['v'] != protocolVersion) return 'version';
    var m = member(from);
    if (m == null || m.left) {
      final returning = m != null && status == RoomStatus.playing && engine!.state.indexOf(from) >= 0;
      if (!returning) {
        if (m != null) members.remove(m);
        final full = status == RoomStatus.playing || seated.length >= config.seats;
        if (full && !config.spectators) return status == RoomStatus.playing ? 'inGame' : 'full';
        if (full && members.where((x) => x.spectator).length >= 8) return 'full';
        m = RoomMember(from, 'Joueur')..spectator = full;
        members.add(m);
      }
      m.left = false;
    }
    final name = '${msg['n'] ?? ''}'.trim();
    String short(dynamic v, String d) => v is String && v.length <= 16 ? v : d;
    m
      ..name = name.isEmpty ? 'Joueur' : name.substring(0, min(16, name.length))
      ..avatar = short(msg['av'], 'fox')
      ..frame = short(msg['fr'], 'plain')
      ..title = short(msg['ti'], 'rookie')
      ..back = short(msg['bk'], 'classic')
      ..level = (msg['lv'] as int? ?? 1).clamp(1, 999)
      ..rating = (msg['rt'] as int? ?? startRating).clamp(0, 5000)
      ..games = (msg['gm'] as int? ?? 0).clamp(0, 100000)
      ..connected = true
      ..auto = false;
    _lobby();
    _pushAll(only: from);
    return null;
  }

  String? _addBot(String? level) {
    if (!config.allowBots) return 'botsDisabled';
    if (status == RoomStatus.playing) return 'inGame';
    if (seated.length >= config.seats) return 'full';
    final used = members.map((m) => m.name).toSet();
    final free = botNames.where((n) => !used.contains(n)).toList();
    const avatars = ['robot', 'cat', 'ghost', 'owl', 'alien', 'fox', 'panda', 'ninja', 'pirate', 'wizard', 'skull'];
    final usedAv = members.map((m) => m.avatar).toSet();
    final freeAv = avatars.where((a) => !usedAv.contains(a)).toList();
    members.add(
      RoomMember('bot-${++_botCount}', free[rng.nextInt(free.length)], isBot: true)
        ..avatar = (freeAv.isEmpty ? avatars : freeAv)[rng.nextInt(freeAv.isEmpty ? avatars.length : freeAv.length)]
        ..level = 1 + rng.nextInt(40)
        ..ready = true,
    );
    _lobby();
    return null;
  }

  /// Lance la partie. Les places vides sont complétées par des bots si c'est autorisé.
  String? start() {
    if (status == RoomStatus.playing) return 'inGame';
    if (status == RoomStatus.finished) _toLobby();
    var size = seated.length;
    final wanted = config.mode == GameMode.duel || config.teams || size < config.minSeats ? config.seats : size;
    if (size < wanted && config.allowBots) {
      while (seated.length < wanted) {
        final e = _addBot(null);
        if (e != null) return e;
      }
      size = seated.length;
    }
    if (size < config.minSeats) return 'needPlayers';
    final bad = config.copyWith(seats: size).validate();
    if (bad.isNotEmpty) return 'config.${bad.first}';
    final now = clock();
    engine = GameEngine.start(config, [for (final m in seated) m.id], rng, now);
    for (final m in members) {
      m.ready = m.isBot;
    }
    status = RoomStatus.playing;
    gameId = '$code-$now';
    startedAt = now;
    _log.clear();
    _botAt.clear();
    _later.clear();
    _lobby();
    _flush();
    return null;
  }

  void _toLobby() {
    status = RoomStatus.lobby;
    engine = null;
    members.removeWhere((m) => m.left || (!m.isBot && !m.connected));
    for (final m in members) {
      m
        ..ready = m.isBot
        ..auto = false;
      if (m.spectator && seated.length < config.seats) m.spectator = false;
    }
    _lobby();
  }

  String? _act(String from, Map<dynamic, dynamic> a) {
    final e = engine;
    if (e == null || status != RoomStatus.playing) return 'noGame';
    if (e.state.indexOf(from) < 0) return 'spectator';
    final err = e.apply(from, a, clock());
    if (err == null) _flush();
    return err;
  }

  void _leave(RoomMember m) {
    final playing = status == RoomStatus.playing && !m.spectator;
    if (playing) {
      m
        ..left = true
        ..connected = false
        ..auto = true;
    } else {
      members.remove(m);
    }
    if (m.id == hostId) {
      final next = members.where((x) => !x.isBot && !x.left && x.connected).firstOrNull;
      if (next != null) hostId = next.id;
    }
    _lobby();
  }

  void setConnected(String id, bool on) {
    final m = member(id);
    if (m == null || m.isBot || m.left || m.connected == on) return;
    m.connected = on;
    if (on) {
      m.auto = false;
      _pushAll(only: id);
    } else {
      m.lostAt = clock();
    }
    _lobby();
  }

  // ------------------------------------------------------------ Discussion

  bool _mayTalk(String id) {
    final now = clock(), l = _talk[id] ??= [];
    l.removeWhere((t) => now - t > 8000);
    if (l.length >= 5) return false;
    l.add(now);
    return true;
  }

  String? _say(RoomMember m, String? text, {String? quick}) {
    if (!_mayTalk(m.id)) return 'slowDown';
    var clean = (text ?? '').replaceAll(RegExp(r'[\x00-\x1f]'), ' ').trim();
    if (quick == null && clean.isEmpty) return 'empty';
    if (clean.length > 160) clean = clean.substring(0, 160);
    _chat.add({
      's': ++_chatSeq, 'f': m.id, 'n': m.name, //
      if (quick != null) 'k': quick.substring(0, min(12, quick.length)) else 'm': maskInsults(clean),
    });
    if (_chat.length > 40) _chat.removeAt(0);
    _broadcast('chat', {'l': _chat});
    return null;
  }

  // ------------------------------------------------------------ Horloge

  /// À appeler 5 à 10 fois par seconde tant que le salon existe.
  void tick() {
    final now = clock(), e = engine;
    if (status != RoomStatus.playing || e == null) return;
    for (final m in members) {
      if (!m.isBot && !m.connected && !m.auto && !m.spectator && now - m.lostAt >= graceMs) {
        m.auto = true;
        _lobby();
      }
    }
    final s = e.state;
    if (s.phase == Phase.roundEnd) {
      if (now >= _nextRoundAt) {
        for (final m in members) {
          m.ready = m.isBot;
        }
        e.startRound(now);
        _lobby();
        _flush();
      }
      return;
    }
    if (e.tick(now)) {
      for (final p in s.players) {
        final m = member(p.id);
        if (m != null && !m.isBot && !m.auto && p.timeouts >= 2) {
          m.auto = true;
          _lobby();
        }
      }
      _flush();
      return;
    }
    for (var i = 0; i < _later.length; i++) {
      final (at, id, a) = _later[i];
      if (now < at) continue;
      _later.removeAt(i);
      if (e.apply(id, a, now) == null) _flush();
      return;
    }
    for (final i in e.awaited) {
      final p = s.players[i], m = member(p.id);
      if (m == null || !(m.isBot || m.auto)) continue;
      final key = '${p.id}/${s.version}';
      final brain = BotBrain(m.isBot ? config.botLevel : BotLevel.normal, rng);
      final at = _botAt[key];
      if (at == null) {
        _botAt
          ..clear()
          ..[key] = now + brain.thinkMs(GameView.fromJson(s.viewFor(p.id, now)));
        return;
      }
      if (now < at) return;
      final a = brain.decide(GameView.fromJson(s.viewFor(p.id, now)));
      if (a == null || e.apply(p.id, a, now) != null) {
        // Filet de sécurité : ne jamais bloquer la table.
        s.deadline = now;
        e.tick(now);
      }
      _flush();
      return;
    }
  }

  // ------------------------------------------------------------ Diffusion

  void _flush() {
    final e = engine!, now = clock();
    for (final ev in e.takeEvents()) {
      _log.add((++_seq, ev));
      if (ev.type == 'lastCard') _watchLastCard(ev.player, now);
    }
    while (_log.length > 40) {
      _log.removeAt(0);
    }
    if (e.state.phase == Phase.roundEnd) _nextRoundAt = now + roundPauseMs;
    if (e.state.phase == Phase.gameEnd) status = RoomStatus.finished;
    _pushAll();
    if (status == RoomStatus.finished) {
      _later.clear();
      _lobby();
    }
    onChange?.call();
  }

  void _watchLastCard(int seat, int now) {
    final ps = engine!.state.players;
    final owner = member(ps[seat].id);
    final window = config.lastCardWindowMs;
    if (owner != null && (owner.isBot || owner.auto) && rng.nextInt(100) < 60) {
      _later.add((now + (window * (0.35 + rng.nextDouble() * 0.5)).round(), owner.id, {'a': 'call'}));
    }
    for (final p in ps) {
      final m = member(p.id);
      if (p.id == ps[seat].id || m == null || !m.isBot) continue;
      if (config.teams && p.team == ps[seat].team) continue;
      if (!BotBrain(config.botLevel, rng).noticesForgottenCall) continue;
      _later.add((now + (window * (0.45 + rng.nextDouble() * 0.5)).round(), p.id, {'a': 'report', 'g': seat}));
      break; // un seul bot dénonce, pour laisser une chance de réagir
    }
  }

  void _pushAll({String? only}) {
    final e = engine;
    final now = clock();
    for (final m in members) {
      if (m.isBot || m.left || !m.connected || (only != null && m.id != only)) continue;
      if (only != null && _chat.isNotEmpty) send(m.id, 'chat', {'l': _chat});
      if (e == null) continue;
      final seat = e.state.indexOf(m.id);
      send(m.id, 'game', {
        'gid': gameId,
        'v': e.state.viewFor(m.id, now),
        'e': [for (final (n, ev) in _log) [n, ev.toJson(seat)]],
        'at': ++_seq,
        if (e.state.phase == Phase.gameEnd) 'over': result(),
      });
    }
  }

  /// Résultat final : classement par siège, variations de classement, durée.
  Map<String, dynamic> result() {
    final s = engine!.state, v = GameView.fromJson(s.viewFor(null, clock()));
    final order = GameEngine.rankingOf(v);
    final ranks = List.filled(order.length, 0);
    for (var i = 0; i < order.length; i++) {
      ranks[order[i]] = i + 1;
    }
    if (config.teams) {
      // Classement collectif : les coéquipiers partagent la place de leur équipe.
      final first = s.players[order.first].team;
      for (var i = 0; i < ranks.length; i++) {
        ranks[i] = s.players[i].team == first ? 1 : 2;
      }
    }
    final ms = [for (final p in s.players) member(p.id)];
    final deltas = !ranked
        ? List.filled(order.length, 0)
        : ratingDeltas([
            for (var i = 0; i < order.length; i++)
              RatingInput(
                rating: ms[i]?.rating ?? startRating,
                games: ms[i]?.games ?? 0,
                rank: ranks[i],
                abandoned: ms[i]?.left ?? true,
              ),
          ]);
    return {'order': order, 'ranks': ranks, 'deltas': deltas, 'ranked': ranked, 'sec': (clock() - startedAt) ~/ 1000};
  }

  void _broadcast(String channel, Map<String, dynamic> payload) {
    for (final m in members) {
      if (!m.isBot && !m.left && m.connected) send(m.id, channel, payload);
    }
  }

  Map<String, dynamic> lobbyJson() => {
    'code': code, 'host': hostId, 'st': status.name, 'cfg': config.toJson(), //
    'pub': isPublic, 'rk': ranked, 'm': [for (final m in members) m.toJson()], 'at': ++_seq,
  };

  void _lobby() {
    _broadcast('lobby', lobbyJson());
    onChange?.call();
  }

  // ------------------------------------------------------------ Sauvegarde

  Map<String, dynamic> snapshot() => {
    'now': clock(), 'code': code, 'host': hostId, 'cfg': config.toJson(), 'pub': isPublic, 'rk': ranked, //
    'st': status.name, 'm': [for (final m in members) m.toJson()], 'gid': gameId, 'start': startedAt,
    'seq': _seq, 'bots': _botCount, 'ban': banned.toList(), 'next': _nextRoundAt, 'cs': _chatSeq, 'es': _emoteSeq,
    'state': engine?.state.toJson(),
  };

  /// Reprend un salon sauvegardé, par exemple quand l'hôte a disparu.
  static RoomHost restore(
    Map<dynamic, dynamic> j, {
    required String hostId,
    required RoomSend send,
    required int Function() clock,
    Random? rng,
    int graceMs = 12000,
    int roundPauseMs = 15000,
  }) {
    final h = RoomHost(
      hostId: hostId,
      code: j['code'] as String,
      config: RulesConfig.fromJson(j['cfg'] as Map),
      send: send,
      clock: clock,
      rng: rng,
      isPublic: j['pub'] as bool,
      ranked: j['rk'] as bool,
      graceMs: graceMs,
      roundPauseMs: roundPauseMs,
    );
    final now = clock(), shift = now - (j['now'] as int);
    h
      ..members.addAll([for (final m in j['m'] as List) RoomMember.fromJson(m as Map)])
      ..status = RoomStatus.values.byName(j['st'] as String)
      ..gameId = j['gid'] as String
      ..startedAt = (j['start'] as int) + shift
      .._seq = (j['seq'] as int) + 1000
      .._chatSeq = (j['cs'] as int) + 100
      .._emoteSeq = (j['es'] as int) + 100
      .._botCount = j['bots'] as int
      .._nextRoundAt = (j['next'] as int) + shift
      ..banned.addAll([for (final b in (j['ban'] as List? ?? const [])) b as String]);
    for (final m in h.members) {
      m.lostAt = now;
    }
    if (j['state'] != null) {
      final s = GameState.fromJson(j['state'] as Map);
      s
        ..deadline += shift
        ..roundDeadline += shift;
      for (final p in s.players) {
        if (p.windowUntil > 0) p.windowUntil += shift;
      }
      h.engine = GameEngine(s, h.rng);
    }
    return h;
  }

  /// Après une reprise : renvoie l'état complet à tout le monde.
  void announce() {
    _lobby();
    _pushAll();
  }
}

final RegExp _insults = RegExp(
  r'\b(connard|connasse|salope|pute|encul[ée]s?|batard|b[âa]tard|fdp|ntm|pd|n[ée]gre|fuck\w*|bitch|nigg\w+|faggot|cunt|whore)\b',
  caseSensitive: false,
  unicode: true,
);

String maskInsults(String s) => s.replaceAllMapped(_insults, (m) => '•' * m[0]!.length);
