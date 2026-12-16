/// Côté joueur : un [RoomLink] (transport) et un [RoomClient] (état affichable).
library;

import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'config.dart';
import 'room.dart';
import 'state.dart';

enum LinkStatus { connecting, online, reconnecting, closed }

/// Transport entre un joueur et l'arbitre du salon.
abstract class RoomLink {
  String get myId;
  Stream<(String channel, Map<dynamic, dynamic> payload)> get messages;
  Stream<LinkStatus> get status;

  /// Envoie un message au salon. Les erreurs réseau sont gérées par le transport.
  void send(Map<String, dynamic> message);
  Future<void> close();
}

/// Fait tourner un [RoomHost] dans un isolat : les bots Expert ne ralentissent jamais l'affichage.
class HostIsolate {
  HostIsolate._(this._isolate, this._out, this._in);

  final Isolate _isolate;
  final ReceivePort _out;
  final SendPort _in;
  void Function(String to, String channel, Map<String, dynamic> payload)? onSend;
  void Function(Map<String, dynamic> snapshot)? onSnapshot;

  static Future<HostIsolate> spawn({
    required String hostId,
    required String code,
    required RulesConfig config,
    bool isPublic = false,
    bool ranked = false,
    bool snapshots = false,
    Map<dynamic, dynamic>? restore,
  }) async {
    final out = ReceivePort(), ready = Completer<SendPort>();
    late final HostIsolate h;
    final early = <dynamic>[];
    var bound = false;
    out.listen((m) {
      if (m is SendPort) {
        ready.complete(m);
      } else if (!bound) {
        early.add(m);
      } else {
        h._dispatch(m as List);
      }
    });
    final iso = await Isolate.spawn(_run, [
      out.sendPort, hostId, code, config.toJson(), isPublic, ranked, snapshots, restore, //
    ]);
    h = HostIsolate._(iso, out, await ready.future);
    bound = true;
    for (final m in early) {
      scheduleMicrotask(() => h._dispatch(m as List));
    }
    return h;
  }

  void _dispatch(List<dynamic> m) {
    if (m[0] == 's') {
      onSend?.call(m[1] as String, m[2] as String, (m[3] as Map).cast<String, dynamic>());
    } else {
      onSnapshot?.call((m[1] as Map).cast<String, dynamic>());
    }
  }

  void receive(String from, Map<dynamic, dynamic> msg) => _in.send(['r', from, msg]);
  void setConnected(String id, bool on) => _in.send(['c', id, on]);
  void announce() => _in.send(['a']);

  void close() {
    _isolate.kill();
    _out.close();
  }

  static void _run(List<dynamic> a) {
    final out = a[0] as SendPort, rx = ReceivePort();
    int clock() => DateTime.now().millisecondsSinceEpoch;
    void send(String to, String ch, Map<String, dynamic> p) => out.send(['s', to, ch, p]);
    final host = a[7] != null
        ? RoomHost.restore(a[7] as Map, hostId: a[1] as String, send: send, clock: clock)
        : RoomHost(
            hostId: a[1] as String,
            code: a[2] as String,
            config: RulesConfig.fromJson(a[3] as Map),
            isPublic: a[4] as bool,
            ranked: a[5] as bool,
            send: send,
            clock: clock,
          );
    if (a[6] as bool) host.onChange = () => out.send(['p', host.snapshot()]);
    out.send(rx.sendPort);
    rx.listen((m) {
      switch ((m as List)[0]) {
        case 'r':
          host.receive(m[1] as String, m[2] as Map);
        case 'c':
          host.setConnected(m[1] as String, m[2] as bool);
        case 'a':
          host.announce();
      }
    });
    Timer.periodic(const Duration(milliseconds: 120), (_) => host.tick());
  }
}

/// Lien direct avec un arbitre du même appareil (hors ligne, ou hôte d'un salon).
class LocalLink implements RoomLink {
  LocalLink(this.myId, this._deliver);

  @override
  final String myId;
  final void Function(Map<String, dynamic>) _deliver;
  final _msgs = StreamController<(String, Map<dynamic, dynamic>)>.broadcast();
  void Function()? onClose;

  void push(String channel, Map<dynamic, dynamic> payload) {
    if (!_msgs.isClosed) _msgs.add((channel, payload));
  }

  @override
  Stream<(String, Map<dynamic, dynamic>)> get messages => _msgs.stream;
  @override
  Stream<LinkStatus> get status => Stream.value(LinkStatus.online);
  @override
  void send(Map<String, dynamic> message) => _deliver(message);
  @override
  Future<void> close() async {
    onClose?.call();
    await _msgs.close();
  }
}

class PlayerCard {
  const PlayerCard({
    required this.name,
    this.avatar = 'fox',
    this.frame = 'plain',
    this.title = 'rookie',
    this.back = 'classic',
    this.level = 1,
    this.rating = 1000,
    this.games = 0,
  });
  final String name, avatar, frame, title, back;
  final int level, rating, games;

  Map<String, dynamic> toHello() => {
    't': 'hello', 'v': protocolVersion, 'n': name, 'av': avatar, 'fr': frame, 'ti': title, 'bk': back, //
    'lv': level, 'rt': rating, 'gm': games,
  };
}

class ChatLine {
  ChatLine(Map<dynamic, dynamic> j)
    : seq = j['s'] as int,
      from = j['f'] as String,
      name = j['n'] as String,
      text = j['m'] as String?,
      quick = j['k'] as String?;
  final int seq;
  final String from, name;
  final String? text, quick;
}

/// État d'un salon vu par un joueur. Aucune règle n'est décidée ici.
class RoomClient {
  RoomClient(this.link, this.card) {
    _sub = link.messages.listen(_onMessage);
    _stSub = link.status.listen((s) {
      final back = status != LinkStatus.online && s == LinkStatus.online;
      status = s;
      if (back) hello();
      onUpdate?.call();
    });
  }

  final RoomLink link;
  final PlayerCard card;
  late final StreamSubscription<dynamic> _sub, _stSub;
  final _rng = Random();

  LinkStatus status = LinkStatus.connecting;
  String hostId = '', code = '';
  RoomStatus room = RoomStatus.lobby;
  RulesConfig config = const RulesConfig();
  bool isPublic = false, ranked = false, joined = false;
  List<RoomMember> members = [];
  GameView? view;
  Map<dynamic, dynamic>? over;
  String gameId = '';
  DateTime viewAt = DateTime.now();
  List<ChatLine> chat = [];
  String? bye;
  int _lobbyAt = -1, _gameAt = -1, _eventSeq = -1, _emoteSeq = 0;

  void Function()? onUpdate;
  void Function(List<GameEvent> events, GameView view)? onEvents;
  void Function(String code)? onError;
  void Function(String from, String emote)? onEmote;

  String get myId => link.myId;
  bool get isHost => hostId == myId;
  RoomMember? member(String id) => members.where((m) => m.id == id).firstOrNull;

  void hello() => link.send(card.toHello());
  void send(Map<String, dynamic> m) =>
      link.send({...m, 'id': '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_rng.nextInt(1 << 30).toRadixString(36)}'});
  void act(Map<String, dynamic> a) => send({'t': 'act', 'a': a});

  /// Temps restant pour l'action en cours, corrigé de l'âge du message.
  int leftMs() => view == null ? 0 : view!.leftMs - DateTime.now().difference(viewAt).inMilliseconds;

  void _onMessage((String, Map<dynamic, dynamic>) m) {
    final (ch, p) = m;
    switch (ch) {
      case 'lobby':
        final at = p['at'] as int;
        if (at <= _lobbyAt) return;
        _lobbyAt = at;
        joined = true;
        code = p['code'] as String;
        hostId = p['host'] as String;
        room = RoomStatus.values.byName(p['st'] as String);
        config = RulesConfig.fromJson(p['cfg'] as Map);
        isPublic = p['pub'] as bool;
        ranked = p['rk'] as bool;
        members = [for (final x in p['m'] as List) RoomMember.fromJson(x as Map)];
        if (room == RoomStatus.lobby) {
          view = null;
          over = null;
        }
      case 'game':
        final at = p['at'] as int;
        if (at <= _gameAt) return;
        _gameAt = at;
        final gid = p['gid'] as String;
        final fresh = <GameEvent>[];
        final first = gid != gameId;
        for (final e in (p['e'] as List? ?? const [])) {
          final n = (e as List)[0] as int;
          if (n <= _eventSeq) continue;
          _eventSeq = n;
          fresh.add(GameEvent.fromJson(e[1] as Map));
        }
        gameId = gid;
        view = GameView.fromJson(p['v'] as Map);
        viewAt = DateTime.now();
        over = p['over'] as Map?;
        // À l'arrivée en cours de partie, l'historique n'est pas rejoué.
        final skip = first && !fresh.any((e) => e.type == 'deal' && view!.turnNo <= 1 && view!.round == 1);
        if (!skip && fresh.isNotEmpty) onEvents?.call(fresh, view!);
      case 'chat':
        final l = [for (final x in (p['l'] as List? ?? const [])) ChatLine(x as Map)];
        if (l.isNotEmpty && chat.isNotEmpty && l.last.seq < chat.last.seq) return;
        chat = l;
      case 'emote':
        for (final x in (p['l'] as List? ?? const [])) {
          final n = (x as List)[0] as int;
          if (n <= _emoteSeq) continue;
          _emoteSeq = n;
          onEmote?.call(x[1] as String, x[2] as String);
        }
      case 'err':
        onError?.call(p['code'] as String);
        return;
      case 'bye':
        bye = p['why'] as String;
    }
    onUpdate?.call();
  }

  Future<void> leave() async {
    send({'t': 'leave'});
    await dispose();
  }

  Future<void> dispose() async {
    onUpdate = null;
    onEvents = null;
    onError = null;
    onEmote = null;
    await _sub.cancel();
    await _stSub.cancel();
    await link.close();
  }
}
