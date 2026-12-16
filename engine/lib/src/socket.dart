/// Connexion unique à la Realtime Database : lectures, écritures et abonnements passent par le même
/// WebSocket. Utilisée dans le navigateur, qui n'autorise que six connexions HTTP par serveur.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'net_io.dart' if (dart.library.js_interop) 'net_web.dart';

class SocketFailure implements Exception {
  const SocketFailure(this.code);
  final String code;
}

typedef DataHandler = void Function(String path, dynamic data, bool patch);

class _Listen {
  _Listen(this.path, this.onData, this.onState);
  final String path;
  final DataHandler onData;
  final void Function(bool on, String? error) onState;
  bool got = false;
}

class RtdbSocket {
  RtdbSocket(String databaseUrl, String? namespace, this._token) : _url = _address(Uri.parse(databaseUrl), namespace);

  final String _url;

  /// Jeton valable du joueur connecté, ou `null`.
  final Future<String?> Function() _token;
  Wire? _wire;
  Future<void>? _opening;
  String? _auth;
  int _rq = 0, _fails = 0;
  Timer? _beat, _again;
  DateTime _heard = DateTime.now();
  final Map<int, Completer<dynamic>> _waits = {};
  final Set<_Listen> _listens = {};

  static String _address(Uri u, String? ns) => Uri(
    scheme: u.scheme == 'https' ? 'wss' : 'ws',
    host: u.host,
    port: u.hasPort ? u.port : null,
    path: '/.ws', //
    queryParameters: {'v': '5', 'ns': ns ?? u.host.split('.').first},
  ).toString();

  // ------------------------------------------------------------ Opérations

  Future<dynamic> get(String path) => _ask('g', {'p': path, 'q': <String, dynamic>{}});
  Future<void> put(String path, Object? value) => _ask('p', {'p': path, 'd': value});
  Future<void> merge(String path, Map<String, Object?> values) => _ask('m', {'p': path, 'd': values});

  /// Abonnement. Renvoie la fonction qui l'arrête.
  void Function() listen(String path, DataHandler onData, void Function(bool on, String? error) onState) {
    final l = _Listen(path, onData, onState);
    _listens.add(l);
    unawaited(_subscribe(l));
    return () {
      _listens.remove(l);
      if (_wire != null && !_listens.any((o) => o.path == path)) {
        try {
          _post('n', {'p': path});
        } on Object {
          // Connexion déjà perdue.
        }
      }
      _idle();
    };
  }

  Future<void> _subscribe(_Listen l) async {
    try {
      final w = await _ready();
      if (!_listens.contains(l)) return;
      l.got = false;
      await _post('q', {'p': l.path, 'h': ''}, wait: true);
      if (!_listens.contains(l) || _wire != w) return;
      if (!l.got) l.onData('', null, false); // chemin vide : rien n'est envoyé
      l.onState(true, null);
    } on SocketFailure catch (e) {
      if (!_listens.contains(l)) return;
      l.onState(false, e.code);
      if (e.code == 'network') return _retry();
      // Refus : nouvel essai espacé, les droits peuvent changer (nouveau salon, reconnexion).
      Timer(const Duration(seconds: 5), () {
        if (_listens.contains(l)) unawaited(_subscribe(l));
      });
    }
  }

  Future<dynamic> _ask(String a, Map<String, dynamic> b) async {
    await _ready();
    return _post(a, b, wait: true);
  }

  Future<dynamic> _post(String a, Map<String, dynamic> b, {bool wait = false}) {
    final w = _wire;
    if (w == null) throw const SocketFailure('network');
    final r = ++_rq, done = wait ? _waits[r] = Completer<dynamic>() : null;
    final s = jsonEncode({
      't': 'd',
      'd': {'r': r, 'a': a, 'b': b},
    });
    try {
      // Les longs messages sont découpés, précédés du nombre de morceaux.
      const size = 16384;
      if (s.length > size) {
        w.send('${(s.length / size).ceil()}');
        for (var i = 0; i < s.length; i += size) {
          w.send(s.substring(i, min(s.length, i + size)));
        }
      } else {
        w.send(s);
      }
    } on Object {
      _waits.remove(r);
      _lost(w);
      throw const SocketFailure('network');
    }
    if (done == null) return Future.value();
    return done.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        _waits.remove(r);
        _lost(w);
        throw const SocketFailure('network');
      },
    );
  }

  // ------------------------------------------------------------ Connexion

  Future<Wire> _ready() async {
    if (_wire == null) await (_opening ??= _open().whenComplete(() => _opening = null));
    final String? t;
    try {
      t = await _token();
    } on SocketFailure {
      rethrow;
    } on Object {
      throw const SocketFailure('network');
    }
    final w = _wire;
    if (w == null) throw const SocketFailure('network');
    if (t != _auth) {
      _auth = t;
      // L'ordre des messages est garanti : les suivants utilisent déjà le nouveau jeton.
      unawaited(
        (t == null ? _post('unauth', {}, wait: true) : _post('auth', {'cred': t}, wait: true)).then(
          (_) {},
          onError: (Object _) {
            if (_auth == t) _auth = null;
          },
        ),
      );
    }
    return w;
  }

  Future<void> _open() async {
    final Wire w;
    try {
      w = await Wire.connect(_url);
    } on Object {
      throw const SocketFailure('network');
    }
    final hello = Completer<void>();
    var left = 0;
    final parts = StringBuffer();
    w.messages.listen(
      (m) {
        _heard = DateTime.now();
        if (left > 0) {
          parts.write(m);
          if (--left > 0) return;
          m = parts.toString();
          parts.clear();
        } else if (m.length <= 6) {
          final n = int.tryParse(m);
          if (n != null) {
            left = n;
            return;
          }
        }
        final j = jsonDecode(m) as Map, d = j['d'];
        if (j['t'] == 'c') {
          final kind = (d as Map)['t'];
          if (kind == 'h' && !hello.isCompleted) hello.complete();
          if (kind == 'r' || kind == 's') _lost(w); // serveur en cours d'arrêt : on se reconnecte
        } else if (j['t'] == 'd') {
          _onData(w, d as Map);
        }
      },
      onDone: () {
        if (!hello.isCompleted) hello.completeError(const SocketFailure('network'));
        _lost(w);
      },
      onError: (Object _) => _lost(w),
    );
    await hello.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        w.close();
        throw const SocketFailure('network');
      },
    );
    _wire = w;
    _auth = null;
    _fails = 0;
    _heard = DateTime.now();
    _beat?.cancel();
    _beat = Timer.periodic(const Duration(seconds: 20), (_) => unawaited(_pulse(w)));
  }

  /// Garde la connexion ouverte, renouvelle le jeton et détecte un réseau mort.
  Future<void> _pulse(Wire w) async {
    if (_wire != w) return;
    if (DateTime.now().difference(_heard).inSeconds > 65) return _lost(w);
    try {
      w.send('0');
      await _ready();
      await _post('s', {'c': <String, int>{}}, wait: true);
    } on Object {
      // La perte est déjà traitée.
    }
  }

  void _onData(Wire w, Map<dynamic, dynamic> d) {
    final b = d['b'];
    if (d['r'] case final int r) {
      final c = _waits.remove(r);
      final st = (b as Map)['s'];
      if (c == null) return;
      st == 'ok' ? c.complete(b['d']) : c.completeError(SocketFailure(_code('$st')));
      return;
    }
    switch (d['a']) {
      case 'd' || 'm':
        final p = _clean((b as Map)['p']);
        for (final l in _listens.toList()) {
          if (p != l.path && !p.startsWith('${l.path}/')) continue;
          l.got = true;
          l.onData(p.substring(l.path.length), b['d'], d['a'] == 'm');
        }
      case 'c': // droit de lecture retiré
        for (final l in _listens.where((l) => l.path == _clean((b as Map)['p'])).toList()) {
          l.onState(false, 'denied');
          Timer(const Duration(seconds: 5), () {
            if (_listens.contains(l)) unawaited(_subscribe(l));
          });
        }
      case 'ac': // jeton expiré
        _lost(w);
    }
  }

  /// Firebase renvoie les chemins sans barre initiale.
  static String _clean(Object? p) => '$p'.startsWith('/') ? '$p' : '/$p';

  static String _code(String s) => s == 'permission_denied' ? 'denied' : s;

  void _lost(Wire w) {
    w.close();
    if (_wire != w) return;
    _wire = null;
    _auth = null;
    _beat?.cancel();
    final waits = _waits.values.toList();
    _waits.clear();
    for (final c in waits) {
      c.completeError(const SocketFailure('network'));
    }
    for (final l in _listens.toList()) {
      l.onState(false, null);
    }
    _retry();
  }

  void _retry() {
    if (_listens.isEmpty || (_again?.isActive ?? false)) return;
    _again = Timer(Duration(milliseconds: min(10000, 300 * (1 << min(_fails++, 5)))), _resume);
  }

  Future<void> _resume() async {
    try {
      await _ready();
    } on SocketFailure {
      return _retry();
    }
    for (final l in _listens.toList()) {
      unawaited(_subscribe(l));
    }
  }

  Timer? _unused;

  /// Sans abonnement, la connexion se ferme après une minute : moins de connexions ouvertes sur Firebase.
  void _idle() {
    _unused?.cancel();
    if (_listens.isNotEmpty) return;
    _unused = Timer(const Duration(minutes: 1), () {
      if (_listens.isEmpty && _waits.isEmpty) close();
    });
  }

  /// Vérifie la connexion au retour au premier plan.
  void kick() {
    final w = _wire;
    if (w == null) {
      _again?.cancel();
      _fails = 0;
      _retry();
      return;
    }
    unawaited(
      (() async {
        try {
          await _post('s', {'c': <String, int>{}}, wait: true).timeout(const Duration(seconds: 4));
        } on Object {
          _lost(w);
        }
      })(),
    );
  }

  void close() {
    final w = _wire;
    _again?.cancel();
    if (w != null) _lost(w);
  }
}
