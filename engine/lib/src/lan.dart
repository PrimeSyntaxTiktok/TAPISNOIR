/// Multijoueur Wi-Fi local : WebSocket + annonce UDP. Aucun serveur distant.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'client.dart';
import 'host.dart';
import 'room.dart';

const bool lanSupported = true;
const int lanPort = 47820;
const int lanDiscoveryPort = 47821;
const String _magic = 'CARDCHAOS1';

class LanRoomInfo {
  const LanRoomInfo(this.address, this.port, this.code, this.host, this.mode, this.players, this.seats);
  final String address, code, host, mode;
  final int port, players, seats;
  String get endpoint => '$address:$port';
}

/// Adresses IPv4 privées de l'appareil, Wi-Fi en premier.
Future<List<String>> localAddresses() async {
  final out = <String>[];
  for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
    for (final a in i.addresses) {
      if (a.isLoopback || a.isLinkLocal) continue;
      i.name.startsWith('wlan') || i.name.startsWith('ap') ? out.insert(0, a.address) : out.add(a.address);
    }
  }
  return out;
}

/// Hébergement : relie les WebSockets des invités à l'arbitre.
class LanServer {
  LanServer._(this._http, this.host);

  final HttpServer _http;
  final HostIsolate host;
  RawDatagramSocket? _udp;
  Timer? _beacon;
  final Map<String, WebSocket> _sockets = {};

  /// Clé secrète choisie par chaque invité : empêche d'usurper la place d'un autre.
  final Map<String, String> _keys = {};
  Map<String, dynamic> _info = {};

  int get port => _http.port;

  static Future<LanServer> start(HostIsolate host, {int port = lanPort, bool announce = true}) async {
    HttpServer http;
    try {
      http = await HttpServer.bind(InternetAddress.anyIPv4, port);
    } on SocketException {
      http = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    final s = LanServer._(http, host);
    http.listen(s._onRequest);
    if (announce) await s._startBeacon();
    return s;
  }

  Future<void> _startBeacon() async {
    try {
      final udp = _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      udp.broadcastEnabled = true;
      _beacon = Timer.periodic(const Duration(milliseconds: 1500), (_) async {
        if (_info.isEmpty) return;
        final data = utf8.encode(_magic + jsonEncode({..._info, 'p': port}));
        final targets = {'255.255.255.255'};
        for (final a in await localAddresses()) {
          targets.add('${a.substring(0, a.lastIndexOf('.'))}.255');
        }
        for (final t in targets) {
          try {
            udp.send(data, InternetAddress(t), lanDiscoveryPort);
          } on SocketException {
            // Réseau momentanément indisponible : prochaine annonce dans 1,5 s.
          }
        }
      });
    } on SocketException {
      // Annonce impossible : l'adresse et le QR code restent utilisables.
    }
  }

  /// À appeler à chaque message sortant de l'arbitre.
  void deliver(String to, String channel, Map<String, dynamic> payload) {
    if (channel == 'lobby') {
      final ms = (payload['m'] as List).cast<Map<dynamic, dynamic>>();
      final h = ms.where((m) => m['id'] == payload['host']).firstOrNull;
      _info = {
        'c': payload['code'], 'h': h?['n'] ?? '?', 'm': (payload['cfg'] as Map)['mode'], //
        'n': ms.where((m) => m['sp'] != true).length, 's': (payload['cfg'] as Map)['seats'],
        'o': payload['st'] == RoomStatus.lobby.name,
      };
    }
    _sockets[to]?.add(jsonEncode([channel, payload]));
  }

  Future<void> _onRequest(HttpRequest r) async {
    if (r.uri.path != '/room' || !WebSocketTransformer.isUpgradeRequest(r)) {
      r.response.statusCode = HttpStatus.notFound;
      await r.response.close();
      return;
    }
    final id = r.uri.queryParameters['id'] ?? '', key = r.uri.queryParameters['key'] ?? '';
    final known = _keys[id];
    if (!RegExp(r'^lan-[a-z0-9]{8,24}$').hasMatch(id) || key.length < 16 || (known != null && known != key) || (known == null && _keys.length >= 24)) {
      r.response.statusCode = HttpStatus.forbidden;
      await r.response.close();
      return;
    }
    _keys[id] = key;
    final ws = await WebSocketTransformer.upgrade(r);
    ws.pingInterval = const Duration(seconds: 4);
    await _sockets.remove(id)?.close();
    _sockets[id] = ws;
    var budget = 40, last = DateTime.now();
    ws.listen(
      (d) {
        final now = DateTime.now();
        budget = min(40, budget + now.difference(last).inMilliseconds ~/ 100);
        last = now;
        if (budget <= 0 || d is! String || d.length > 4096) return;
        budget--;
        try {
          host.receive(id, jsonDecode(d) as Map);
        } on Object {
          // Message illisible : ignoré.
        }
      },
      onDone: () {
        if (_sockets[id] != ws) return;
        _sockets.remove(id);
        host.setConnected(id, false);
      },
      onError: (Object _) {},
      cancelOnError: false,
    );
  }

  Future<void> close() async {
    _beacon?.cancel();
    _udp?.close();
    for (final s in _sockets.values.toList()) {
      await s.close();
    }
    await _http.close(force: true);
  }
}

/// Invité d'une partie locale, avec reconnexion automatique.
class LanLink implements RoomLink {
  LanLink(this.endpoint, {String? id, String? key}) : myId = id ?? 'lan-${_token(12)}', key = key ?? _token(24) {
    unawaited(_connect());
  }

  static String _token(int n) {
    final r = Random.secure();
    return [for (var i = 0; i < n; i++) r.nextInt(36).toRadixString(36)].join();
  }

  final String endpoint, key;
  @override
  final String myId;
  final _msgs = StreamController<(String, Map<dynamic, dynamic>)>.broadcast();
  final _status = StreamController<LinkStatus>.broadcast();
  WebSocket? _ws;
  bool _closed = false;
  int _fails = 0;

  @override
  Stream<(String, Map<dynamic, dynamic>)> get messages => _msgs.stream;
  @override
  Stream<LinkStatus> get status => _status.stream;

  Future<void> _connect() async {
    while (!_closed) {
      try {
        final ws = await WebSocket.connect(
          Uri(
            scheme: 'ws',
            host: endpoint.split(':').first,
            port: int.tryParse(endpoint.split(':').elementAtOrNull(1) ?? '') ?? lanPort,
            path: '/room',
            queryParameters: {'id': myId, 'key': key},
          ).toString(),
        ).timeout(const Duration(seconds: 5));
        if (_closed) {
          await ws.close();
          return;
        }
        _ws = ws..pingInterval = const Duration(seconds: 4);
        _fails = 0;
        _status.add(LinkStatus.online);
        await for (final d in ws) {
          final m = jsonDecode(d as String) as List;
          if (!_msgs.isClosed) _msgs.add((m[0] as String, m[1] as Map));
        }
      } on Object {
        _fails++;
      }
      _ws = null;
      if (_closed) return;
      _status.add(_fails >= 8 ? LinkStatus.closed : LinkStatus.reconnecting);
      if (_fails >= 8) return;
      await Future<void>.delayed(Duration(milliseconds: min(4000, 400 * (_fails + 1))));
    }
  }

  /// Coupe la connexion sans quitter (simulation de perte réseau dans les tests).
  Future<void> drop() async => _ws?.close();

  @override
  void send(Map<String, dynamic> message) => _ws?.add(jsonEncode(message));

  @override
  Future<void> close() async {
    _closed = true;
    await _ws?.close();
    await _msgs.close();
    await _status.close();
  }
}

/// Écoute des annonces UDP : liste des parties visibles sur le réseau.
class LanDiscovery {
  final Map<String, (LanRoomInfo, DateTime)> _rooms = {};
  RawDatagramSocket? _udp;
  Timer? _gc;
  void Function(List<LanRoomInfo>)? onChange;

  Future<bool> start() async {
    try {
      final udp = _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, lanDiscoveryPort, reuseAddress: true);
      udp.listen((e) {
        if (e != RawSocketEvent.read) return;
        final d = udp.receive();
        if (d == null || d.data.length > 1024) return;
        try {
          final s = utf8.decode(d.data);
          if (!s.startsWith(_magic)) return;
          final j = jsonDecode(s.substring(_magic.length)) as Map;
          final i = LanRoomInfo(
            d.address.address,
            j['p'] as int,
            '${j['c']}',
            '${j['h']}',
            '${j['m']}',
            j['n'] as int,
            j['s'] as int, //
          );
          if (j['o'] == true) {
            _rooms[i.endpoint] = (i, DateTime.now());
          } else {
            _rooms.remove(i.endpoint);
          }
          _notify();
        } on Object {
          // Paquet étranger : ignoré.
        }
      });
      _gc = Timer.periodic(const Duration(seconds: 2), (_) {
        final limit = DateTime.now().subtract(const Duration(seconds: 6));
        _rooms.removeWhere((_, v) => v.$2.isBefore(limit));
        _notify();
      });
      return true;
    } on SocketException {
      return false;
    }
  }

  void _notify() => onChange?.call([for (final v in _rooms.values) v.$1]);

  void stop() {
    onChange = null;
    _gc?.cancel();
    _udp?.close();
  }
}
