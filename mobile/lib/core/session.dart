/// Une partie en cours, quel que soit le transport : hors ligne, Wi-Fi local ou en ligne.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/foundation.dart';

import 'app.dart';
import 'native.dart';

enum SessionKind { offline, lan, online }

/// Salon ouvert, ou `null`. Il n'y en a jamais deux.
GameSession? session;

class GameSession extends ChangeNotifier {
  GameSession._(this.kind, this.client) {
    session = this;
    client.onUpdate = _update;
  }

  final SessionKind kind;
  final RoomClient client;
  HostIsolate? _host;
  LanServer? server;
  LocalLink? _local;
  Map<String, dynamic>? _snap;
  bool paused = false, quickMatch = false, closed = false;

  /// Amis déjà invités dans ce salon.
  final Set<String> invited = {};

  /// Étape d'une coupe : le résultat est géré par l'écran du tournoi.
  bool cupStage = false;

  /// Joueurs masqués par ce joueur, pour ce salon.
  final Set<String> muted = {};
  RewardSummary? reward;
  int ratingDelta = 0;
  String _rewarded = '', _status = '';

  bool get online => kind == SessionKind.online;
  OnlineLink? get onlineLink => client.link is OnlineLink ? client.link as OnlineLink : null;
  bool get hosting => _host != null || (onlineLink?.hosting ?? false);

  // ------------------------------------------------------------ Ouverture

  /// Partie contre des bots, lancée aussitôt, ou reprise depuis une sauvegarde.
  static Future<GameSession> offline(RulesConfig config, {Map<dynamic, dynamic>? restore, bool cup = false}) async {
    late final GameSession s;
    final local = LocalLink('me', (m) => s._host?.receive('me', m));
    s = GameSession._(SessionKind.offline, RoomClient(local, app.card))
      .._local = local
      ..cupStage = cup;
    await s._spawn(config, restore);
    if (restore == null || restore['st'] == RoomStatus.lobby.name) {
      s.client.hello();
      s.client.send({'t': 'start'});
    } else {
      s._host!.announce();
      s.client.hello(); // Le joueur reprend la main si un bot jouait pour lui.
    }
    return s;
  }

  Future<void> _spawn(RulesConfig config, Map<dynamic, dynamic>? restore) async {
    final h = await HostIsolate.spawn(hostId: 'me', code: 'SOLO', config: config, snapshots: true, restore: restore);
    h
      ..onSend = ((to, ch, p) {
        if (to == 'me' && _host == h) _local!.push(ch, p);
      })
      ..onSnapshot = ((x) {
        if (_host == h) _snap = x;
        _saveOffline();
      });
    _host = h;
    paused = false;
  }

  DateTime _savedAt = DateTime(2000);
  void _saveOffline({bool force = false}) {
    final s = _snap;
    if (cupStage || kind != SessionKind.offline || s == null || closed) return;
    if (s['st'] != RoomStatus.playing.name) {
      if (s['st'] == RoomStatus.finished.name) app.savedGame = null;
      return;
    }
    if (!force && DateTime.now().difference(_savedAt).inSeconds < 2) return;
    _savedAt = DateTime.now();
    app.savedGame = s;
  }

  /// Hors ligne, la pause arrête vraiment l'arbitre et les bots.
  /// Application en arrière-plan : l'hôte pourra prévenir ce joueur quand vient son tour.
  void away(bool v) {
    if (kind != SessionKind.offline) client.setAway(v);
  }

  void pause() {
    if (kind != SessionKind.offline || paused || _snap == null) return;
    _saveOffline(force: true);
    paused = true;
    _host?.close();
    _host = null;
    notifyListeners();
  }

  Future<void> unpause() async {
    if (!paused || closed) return;
    await _spawn(client.config, _snap);
    _host?.announce();
    client.hello();
    notifyListeners();
  }

  static Future<GameSession> hostLan(RulesConfig config) async {
    final h = await HostIsolate.spawn(hostId: 'host', code: newRoomCode(), config: config);
    final srv = await LanServer.start(h);
    final local = LocalLink('host', (m) => h.receive('host', m));
    h.onSend = (to, ch, p) {
      if (to == 'host') local.push(ch, p);
      srv.deliver(to, ch, p);
    };
    final s = GameSession._(SessionKind.lan, RoomClient(local, app.card))
      .._host = h
      ..server = srv;
    unawaited(Native.multicast(true));
    return s;
  }

  static Future<GameSession> joinLan(String endpoint) async {
    final id = app.read('lan');
    final link = LanLink(endpoint, id: id?['id'] as String?, key: id?['key'] as String?);
    if (id == null) app.store('lan', {'id': link.myId, 'key': link.key});
    final s = GameSession._(SessionKind.lan, RoomClient(link, app.card));
    await s._waitJoined();
    return s;
  }

  static Future<GameSession> createOnline(RulesConfig c, {bool isPublic = false, bool ranked = false}) async {
    final l = await OnlineLink.create(app.cloud.fb, c, isPublic: isPublic, ranked: ranked);
    final s = GameSession._(SessionKind.online, RoomClient(l, app.card));
    // L'hôte est en ligne dès la création ; la présentation part quand le flux s'ouvre.
    await s._waitJoined();
    if (isPublic) unawaited(Future.delayed(const Duration(seconds: 2), () => app.cloud.push.send('public', code: s.client.code, game: c.game)));
    return s;
  }

  static Future<GameSession> joinOnline(String code) async {
    final l = await OnlineLink.join(app.cloud.fb, code);
    final s = GameSession._(SessionKind.online, RoomClient(l, app.card));
    await s._waitJoined();
    return s;
  }

  Future<void> _waitJoined() async {
    final end = DateTime.now().add(const Duration(seconds: 14));
    String? err;
    client.onError = (e) => err = e;
    while (!client.joined) {
      if (err != null || client.bye != null || DateTime.now().isAfter(end) || client.status == LinkStatus.closed) {
        final code = err ?? client.bye ?? 'network';
        await close(quietly: true);
        throw FirebaseFailure(code);
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    client.onError = null;
    if (online) app.store('room', {'code': client.code, 'at': DateTime.now().millisecondsSinceEpoch});
  }

  // ------------------------------------------------------------ Suivi

  void _update() {
    if (closed) return;
    final o = client.over, v = client.view;
    if (o != null && v != null && v.me >= 0 && _rewarded != client.gameId && !cupStage) {
      _rewarded = client.gameId;
      _applyResult(o, v);
    }
    if (online) {
      final st = client.room == RoomStatus.playing ? 'game' : 'room';
      if (st != _status) app.cloud.setStatus(_status = st);
    }
    notifyListeners();
  }

  void _applyResult(Map<dynamic, dynamic> o, GameView v) {
    // Une partie déjà comptée (retour dans un salon terminé) ne rapporte rien de plus.
    final done = [...?(app.read('rewarded')?['ids'] as List?)];
    if (done.contains(client.gameId)) return;
    app.store('rewarded', {
      'ids': [client.gameId, ...done.take(20)],
    });
    final ranks = (o['ranks'] as List).cast<int>();
    ratingDelta = (o['deltas'] as List).cast<int>()[v.me];
    final r = GameReport(
      mode: v.config.mode.name,
      rank: ranks[v.me],
      players: v.players.length,
      online: online,
      ranked: client.ranked,
      won: ranks[v.me] == 1,
      seconds: o['sec'] as int,
      rounds: v.round,
      stats: v.players[v.me].stats,
      opponents: [
        for (final p in v.players)
          if (p.id != client.myId && !(client.member(p.id)?.isBot ?? true)) p.id,
      ],
      ratingDelta: ratingDelta,
    );
    reward = app.profile.apply(r, DateTime.now(), boost: app.cloud.event?.boost ?? 1);
    app.touchProfile();
    unawaited(app.cloud.afterGame(r, hosted: hosting));
  }

  /// Quitter une partie en cours compte comme un abandon, sauf hors ligne.
  Future<void> leave() async {
    final v = client.view;
    if (!closed && online && client.room == RoomStatus.playing && v != null && v.me >= 0 && client.over == null) {
      final n = v.players.length;
      final d = !client.ranked
          ? 0
          : ratingDeltas([
              for (var i = 0; i < n; i++)
                RatingInput(rating: client.member(v.players[i].id)?.rating ?? startRating, games: client.member(v.players[i].id)?.games ?? 0, rank: i == v.me ? n : 1, abandoned: i == v.me),
            ])[v.me];
      app.store('rewarded', {
        'ids': [client.gameId, ...((app.read('rewarded')?['ids'] as List?) ?? const []).take(20)],
      });
      final r = GameReport(
        mode: v.config.mode.name,
        rank: n,
        players: n,
        online: true,
        ranked: client.ranked,
        abandoned: true,
        ratingDelta: d, //
      );
      app.profile.apply(r, DateTime.now());
      app.touchProfile();
      unawaited(app.cloud.afterGame(r, hosted: false));
    }
    await close();
  }

  Future<void> close({bool quietly = false}) async {
    if (closed) return;
    if (kind == SessionKind.offline) _saveOffline(force: true);
    closed = true;
    if (session == this) session = null;
    if (online) {
      app.store('room', null);
      app.cloud.setStatus('on');
    }
    if (server case final s?) {
      for (final m in client.members.where((m) => !m.isBot && m.id != client.myId)) {
        s.deliver(m.id, 'bye', const {'why': 'closed'});
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await s.close();
      unawaited(Native.multicast(false));
    }
    // Le transport termine en arrière-plan : l'écran ne doit pas attendre le réseau.
    unawaited((quietly ? client.dispose() : client.leave()).whenComplete(() => _host?.close()));
    dispose();
  }

  /// Salon en ligne quitté sans le vouloir il y a moins de dix minutes.
  static String? get lastRoom {
    final r = app.read('room');
    if (r == null || DateTime.now().millisecondsSinceEpoch - (r['at'] as int) > 600000) return null;
    return r['code'] as String;
  }
}

/// Recherche automatique : rejoint le salon compatible le plus rempli, sinon en ouvre un.
Future<GameSession> quickMatch({required bool ranked, GameMode mode = GameMode.quinze}) async {
  final l = await OnlineLink.browse(app.cloud.fb);
  for (final r in l.where((r) => r.ranked == ranked && r.players < r.seats && r.mode == mode.name).take(4)) {
    try {
      final s = await GameSession.joinOnline(r.code);
      if (s.client.member(s.client.myId)?.spectator ?? true) {
        await s.leave();
        continue;
      }
      return s..quickMatch = true;
    } on FirebaseFailure {
      continue; // rempli ou fermé entre-temps
    }
  }
  final c = RulesConfig.preset(mode).copyWith(allowBots: !ranked, spectators: false);
  return await GameSession.createOnline(c, isPublic: true, ranked: ranked)
    ..quickMatch = true;
}

/// Sauvegarde de salon prête à lancer avec des adversaires connus (étapes de tournoi).
Map<String, dynamic> cupLobby(RulesConfig c, List<RoomMember> bots) {
  final card = app.card, now = DateTime.now().millisecondsSinceEpoch;
  final me = RoomMember('me', card.name)
    ..avatar = card.avatar
    ..frame = card.frame
    ..title = card.title
    ..back = card.back
    ..level = card.level;
  return {
    'now': now, 'code': 'CUP', 'host': 'me', 'cfg': c.toJson(), 'pub': false, 'rk': false, 'st': 'lobby', //
    'm': [me.toJson(), for (final b in bots) b.toJson()],
    'gid': '', 'start': now, 'seq': 0, 'bots': 8, 'ban': <String>[], 'next': 0, 'cs': 0, 'es': 0, 'state': null,
  };
}

final Random rng = Random();
