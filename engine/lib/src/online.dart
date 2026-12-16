/// Salon en ligne relayé par Firebase. L'appareil de l'hôte arbitre ; s'il disparaît,
/// un autre joueur reprend la partie depuis la dernière sauvegarde.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'client.dart';
import 'config.dart';
import 'firebase.dart';
import 'host.dart';
import 'room.dart';

const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String newRoomCode([Random? r]) {
  final rng = r ?? Random.secure();
  return [for (var i = 0; i < 6; i++) _alphabet[rng.nextInt(_alphabet.length)]].join();
}

class LobbyInfo {
  LobbyInfo(this.code, Map<dynamic, dynamic> j) : host = '${j['hn']}', mode = '${j['mode']}', players = j['n'] as int, seats = j['seats'] as int, ranked = j['rk'] == true, at = j['at'] as int;
  final String code, host, mode;
  final int players, seats, at;
  final bool ranked;
}

/// Délais réglables pour les tests.
class OnlineTimings {
  const OnlineTimings({this.beatMs = 7000, this.lostMs = 18000, this.staleHostMs = 20000, this.stepMs = 3500});
  final int beatMs, lostMs, staleHostMs, stepMs;
}

class OnlineLink implements RoomLink {
  OnlineLink._(this.fb, this.code, this.timings);

  final Firebase fb;
  final String code;
  final OnlineTimings timings;
  final _msgs = StreamController<(String, Map<dynamic, dynamic>)>.broadcast();
  final _status = StreamController<LinkStatus>.broadcast();
  final Map<String, String> _last = {};
  RtdbWatch? _out, _live, _in, _beats;
  HostIsolate? _host;
  Timer? _beat, _flushTimer, _snapTimer;
  final Map<String, Object?> _outbox = {};
  final List<Map<String, dynamic>> _queue = [];
  final Set<String> _done = {};
  final Set<String> _lost = {};
  Map<String, dynamic>? _snap;
  Map<dynamic, dynamic>? _lobby;
  bool _closed = false, _first = true, _sending = false, _flushing = false, _taking = false, _retry = false;
  LinkStatus _now = LinkStatus.connecting;

  String get _root => 'rooms/$code';
  bool get hosting => _host != null;
  @override
  String get myId => fb.uid;
  @override
  Stream<(String, Map<dynamic, dynamic>)> get messages => _msgs.stream;
  @override
  Stream<LinkStatus> get status => _status.stream;

  void _set(LinkStatus s) {
    if (_now == s || _status.isClosed) return;
    _now = s;
    _status.add(s);
  }

  // ------------------------------------------------------------ Ouverture

  static Future<OnlineLink> create(Firebase fb, RulesConfig config, {bool isPublic = false, bool ranked = false, OnlineTimings timings = const OnlineTimings()}) async {
    await fb.syncClock('clock/${fb.uid}');
    for (var attempt = 0; ; attempt++) {
      final code = newRoomCode();
      try {
        await fb.put('rooms/$code/live', {'host': fb.uid, 'at': Firebase.timestamp});
      } on FirebaseFailure catch (e) {
        if (e.code != 'denied' || attempt >= 2) rethrow;
        continue; // code déjà pris
      }
      final l = OnlineLink._(fb, code, timings);
      await l._startHost(
        await HostIsolate.spawn(
          hostId: fb.uid,
          code: code,
          config: config,
          isPublic: isPublic,
          ranked: ranked,
          snapshots: true, //
        ),
      );
      l._listen();
      return l;
    }
  }

  static Future<OnlineLink> join(Firebase fb, String code, {OnlineTimings timings = const OnlineTimings()}) async {
    await fb.syncClock('clock/${fb.uid}');
    final live = await fb.get('rooms/$code/live');
    if (live is! Map) throw const FirebaseFailure('roomNotFound');
    if (fb.serverNow - (live['at'] as int) > 180000) throw const FirebaseFailure('roomNotFound');
    final l = OnlineLink._(fb, code, timings);
    if (live['host'] == fb.uid) {
      // L'hôte revient après une fermeture de l'application.
      await l._takeOver();
    }
    l._listen();
    return l;
  }

  void _listen() {
    _out = fb.watch('$_root/out/$myId')
      ..stream.listen(_onOut)
      ..connection.listen((on) {
        if (!on) _set(LinkStatus.reconnecting);
      });
    _live = fb.watch('$_root/live')..stream.listen(_onLive);
    _beat = Timer.periodic(Duration(milliseconds: timings.beatMs), (_) => _pulse());
    unawaited(_pulse());
  }

  Future<void> _pulse() async {
    if (_closed) return;
    try {
      await fb.update(_root, {'beat/$myId': Firebase.timestamp, if (hosting) 'live/at': Firebase.timestamp});
      if (hosting) {
        _checkBeats();
        _publishLobby();
      } else {
        await _watchHost();
      }
    } on FirebaseFailure {
      // Réseau coupé ou rôle perdu : les abonnements remettent l'état à jour.
    }
  }

  // ------------------------------------------------------------ Côté joueur

  void _onOut(dynamic v) {
    if (v is Map) {
      for (final ch in const ['lobby', 'chat', 'game', 'emote', 'err', 'bye']) {
        final s = v[ch];
        if (s is! String || _last[ch] == s) continue;
        _last[ch] = s;
        // Au premier chargement, une ancienne erreur ne concerne plus cette session.
        if (_first && (ch == 'err' || ch == 'bye')) continue;
        _deliver(ch, jsonDecode(s) as Map);
      }
    }
    _first = false;
    _set(LinkStatus.online);
  }

  void _deliver(String ch, Map<dynamic, dynamic> p) {
    if (ch == 'lobby') _lobby = p;
    if (!_msgs.isClosed) _msgs.add((ch, p));
  }

  Future<void> _onLive(dynamic v) async {
    if (_closed) return;
    if (v is! Map) {
      _deliver('bye', {'why': 'closed'});
      return;
    }
    final host = v['host'];
    if (host == myId && !hosting && !_taking) await _takeOver();
    if (host != myId && hosting && !_taking) _stopHost();
  }

  /// Si l'hôte ne donne plus signe de vie, les joueurs tentent la reprise à tour de rôle.
  Future<void> _watchHost() async {
    final live = _live?.value;
    if (live is! Map || _taking || _lobby == null) return;
    final silent = fb.serverNow - (live['at'] as int);
    final order = [
      for (final m in _lobby!['m'] as List)
        if ((m as Map)['bot'] != true && m['lf'] != true && m['on'] == true && m['id'] != live['host']) m['id'],
    ];
    final k = order.indexOf(myId);
    if (k < 0 || silent < timings.staleHostMs + k * timings.stepMs) return;
    await _takeOver();
  }

  Future<void> _takeOver() async {
    if (_taking || hosting || _closed) return;
    _taking = true;
    try {
      await fb.put('$_root/live', {'host': myId, 'at': Firebase.timestamp});
      final s = await fb.get('$_root/snap');
      if (s is! String || _closed) throw const FirebaseFailure('roomNotFound');
      final h = await HostIsolate.spawn(
        hostId: myId,
        code: code,
        config: const RulesConfig(),
        snapshots: true,
        restore: jsonDecode(s) as Map, //
      );
      await _startHost(h);
      h.announce();
    } on FirebaseFailure {
      // Un autre joueur a été plus rapide, ou l'hôte est revenu.
    } finally {
      _taking = false;
    }
  }

  @override
  void send(Map<String, dynamic> message) {
    if (_host case final h?) {
      h.receive(myId, message);
      return;
    }
    _queue.add(message);
    unawaited(_drain());
  }

  Future<void> _drain() async {
    if (_sending) return;
    _sending = true;
    var fails = 0;
    while (_queue.isNotEmpty && !_closed) {
      final m = _queue.first;
      if (_host case final h?) {
        h.receive(myId, m);
        _queue.removeAt(0);
        continue;
      }
      try {
        await fb.push('$_root/in/$myId', jsonEncode(m));
        _queue.removeAt(0);
        fails = 0;
      } on FirebaseFailure catch (e) {
        if (e.code != 'network' || ++fails > 4) {
          _queue.removeAt(0);
          fails = 0;
        } else {
          await Future<void>.delayed(Duration(milliseconds: 400 * fails));
        }
      }
    }
    _sending = false;
  }

  // ------------------------------------------------------------ Côté hôte

  Future<void> _startHost(HostIsolate h) async {
    _host = h;
    _lost.clear();
    h
      ..onSend = _hostSend
      ..onSnapshot = (s) {
        _snap = s;
        _snapTimer ??= Timer(const Duration(milliseconds: 500), _saveSnap);
      };
    _in = fb.watch('$_root/in')..stream.listen(_onIn);
    _beats = fb.watch('$_root/beat');
  }

  void _stopHost() {
    _host?.close();
    _host = null;
    _snapTimer?.cancel();
    _snapTimer = null;
    _flushTimer?.cancel();
    _flushTimer = null;
    _outbox.clear();
    unawaited(_in?.close());
    unawaited(_beats?.close());
    _in = _beats = null;
  }

  void _hostSend(String to, String ch, Map<String, dynamic> p) {
    if (_closed && ch != 'lobby') return;
    if (to == myId) {
      _deliver(ch, p);
      _set(LinkStatus.online);
      if (ch == 'lobby' && p['host'] != myId && !_closed) unawaited(_handOver('${p['host']}'));
      return;
    }
    _outbox['$to/$ch'] = jsonEncode(p);
    _flushTimer ??= Timer(const Duration(milliseconds: 40), _flush);
  }

  Future<void> _flush() async {
    _flushTimer = null;
    if (_flushing) {
      _retry = true;
      return;
    }
    _flushing = true;
    final batch = Map.of(_outbox);
    _outbox.clear();
    try {
      if (batch.isNotEmpty) await fb.update('$_root/out', batch);
    } on FirebaseFailure catch (e) {
      if (e.code == 'network') {
        batch.forEach((k, v) => _outbox.putIfAbsent(k, () => v));
        _retry = true;
        await Future<void>.delayed(const Duration(milliseconds: 600));
      }
    }
    _flushing = false;
    if ((_retry || _outbox.isNotEmpty) && hosting) {
      _retry = false;
      _flushTimer ??= Timer(const Duration(milliseconds: 40), _flush);
    }
  }

  Future<void> _saveSnap() async {
    _snapTimer = null;
    final s = _snap;
    _snap = null;
    if (s == null || !hosting) return;
    try {
      await fb.put('$_root/snap', jsonEncode(s));
    } on FirebaseFailure {
      _snap ??= s;
      _snapTimer ??= Timer(const Duration(seconds: 2), _saveSnap);
    }
  }

  void _onIn(dynamic v) {
    final h = _host;
    if (h == null || v is! Map) return;
    final remove = <String, Object?>{}, todo = <(String, String, String)>[];
    v.forEach((uid, box) {
      if (box is! Map) return;
      box.forEach((id, raw) {
        if (_done.add('$id') && raw is String) todo.add(('$id', '$uid', raw));
      });
    });
    todo.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (id, uid, raw) in todo) {
      remove['$uid/$id'] = null;
      try {
        h.receive(uid, jsonDecode(raw) as Map);
      } on Object {
        // Message illisible : supprimé sans effet.
      }
    }
    if (remove.isNotEmpty) unawaited(fb.update('$_root/in', remove).catchError((Object _) {}));
  }

  void _checkBeats() {
    final b = _beats?.value, h = _host;
    if (b is! Map || h == null || _lobby == null) return;
    for (final m in _lobby!['m'] as List) {
      final id = (m as Map)['id'] as String;
      if (m['bot'] == true || id == myId) continue;
      final lost = fb.serverNow - (b[id] as int? ?? 0) > timings.lostMs;
      if (lost && _lost.add(id)) h.setConnected(id, false);
      if (!lost && _lost.remove(id)) h.setConnected(id, true);
    }
  }

  void _publishLobby() {
    final l = _lobby;
    if (l == null || l['pub'] != true) return;
    final ms = (l['m'] as List).cast<Map<dynamic, dynamic>>(), cfg = l['cfg'] as Map;
    final open = l['st'] == RoomStatus.lobby.name;
    unawaited(
      fb
          .put(
            'lobbies/$code',
            !open
                ? null
                : {
                    'hn': ms.where((m) => m['id'] == myId).firstOrNull?['n'] ?? '?',
                    'mode': cfg['mode'],
                    'n': ms.where((m) => m['sp'] != true).length,
                    'seats': cfg['seats'],
                    'rk': l['rk'],
                    'at': Firebase.timestamp,
                  },
          )
          .catchError((Object _) => null),
    );
  }

  /// Transmet volontairement l'arbitrage à un autre joueur.
  Future<void> _handOver(String to) async {
    if (!hosting || _taking) return;
    _taking = true;
    try {
      while (_flushing) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      // La sauvegarde finale part avant le changement d'hôte.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final s = _snap;
      _snap = null;
      if (s != null) await fb.put('$_root/snap', jsonEncode(s));
      if (_outbox.isNotEmpty) await fb.update('$_root/out', Map.of(_outbox));
      await fb.put('$_root/live', {'host': to, 'at': Firebase.timestamp});
    } on FirebaseFailure {
      // La reprise automatique prendra le relais.
    }
    _stopHost();
    _taking = false;
  }

  // ------------------------------------------------------------ Salons publics

  static Future<List<LobbyInfo>> browse(Firebase fb) async {
    await fb.syncClock('clock/${fb.uid}');
    final v = await fb.get('lobbies');
    if (v is! Map) return [];
    final out = <LobbyInfo>[];
    v.forEach((k, j) {
      final i = LobbyInfo('$k', j as Map);
      if (fb.serverNow - i.at < 25000) {
        out.add(i);
      } else if (fb.serverNow - i.at > 600000) {
        unawaited(fb.remove('lobbies/$k').catchError((Object _) {}));
        unawaited(fb.remove('rooms/$k').catchError((Object _) {}));
      }
    });
    return out..sort((a, b) => b.players.compareTo(a.players));
  }

  /// Retour au premier plan : reconnexion immédiate.
  void wake() {
    for (final w in [_out, _live, _in, _beats]) {
      w?.kick();
    }
    unawaited(_pulse());
  }

  /// Coupe tout sans prévenir (perte de réseau ou arrêt de l'application, pour les tests).
  Future<void> vanish() async {
    _closed = true;
    _beat?.cancel();
    _stopHost();
    await _out?.close();
    await _live?.close();
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    if (hosting) {
      // `leave` a désigné le prochain hôte ; sans autre joueur, le salon est supprimé.
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final next = _nextHost();
      if (next == null) {
        _closed = true;
        _stopHost();
        await fb.update('', {'rooms/$code': null, 'lobbies/$code': null}).catchError((Object _) {});
      } else {
        await _handOver(next);
      }
    } else {
      for (var i = 0; i < 20 && (_queue.isNotEmpty || _sending); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    _closed = true;
    _beat?.cancel();
    await _out?.close();
    await _live?.close();
    await _msgs.close();
    await _status.close();
  }

  String? _nextHost() {
    for (final m in (_lobby?['m'] as List? ?? const [])) {
      if ((m as Map)['bot'] != true && m['lf'] != true && m['on'] == true && m['id'] != myId) return m['id'] as String;
    }
    return null;
  }
}
