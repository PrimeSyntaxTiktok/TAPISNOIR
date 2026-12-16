/// Firebase par ses API REST officielles : authentification et Realtime Database
/// (lecture en continu par « server-sent events », ou WebSocket unique dans un navigateur).
/// Aucun greffon natif nécessaire.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'net_io.dart' if (dart.library.js_interop) 'net_web.dart';
import 'socket.dart';

class FirebaseConfig {
  const FirebaseConfig({
    required this.apiKey,
    required this.databaseUrl,
    this.root = 'cardchaos',
    this.authHost = 'https://identitytoolkit.googleapis.com',
    this.tokenHost = 'https://securetoken.googleapis.com',
    this.namespace,
  });

  final String apiKey, databaseUrl, root, authHost, tokenHost;

  /// Uniquement pour l'émulateur local.
  final String? namespace;

  factory FirebaseConfig.emulator(String project, {String host = '127.0.0.1'}) => FirebaseConfig(
    apiKey: 'demo',
    databaseUrl: 'http://$host:9000',
    authHost: 'http://$host:9099/identitytoolkit.googleapis.com',
    tokenHost: 'http://$host:9099/securetoken.googleapis.com',
    namespace: '$project-default-rtdb',
  );
}

class FirebaseFailure implements Exception {
  const FirebaseFailure(this.code);

  /// `network`, `denied`, ou un code d'authentification (`EMAIL_EXISTS`…).
  final String code;
  @override
  String toString() => 'FirebaseFailure($code)';
}

class AuthSession {
  AuthSession(this.uid, this.idToken, this.refreshToken, this.expiresAt, {this.email});
  final String uid;
  String idToken, refreshToken;
  DateTime expiresAt;
  String? email;
  bool get guest => email == null;

  /// Seul le jeton de renouvellement est conservé entre deux lancements.
  Map<String, dynamic> toJson() => {'uid': uid, 'rt': refreshToken, 'em': email};
}

class Firebase {
  Firebase(this.config, {bool socket = sharedSocket}) {
    if (socket) {
      _socket = RtdbSocket(config.databaseUrl, config.namespace, () async {
        try {
          return session == null ? null : await idToken();
        } on FirebaseFailure catch (e) {
          throw SocketFailure(e.code);
        }
      });
    }
  }

  final FirebaseConfig config;
  RtdbSocket? _socket;
  AuthSession? session;
  Future<void>? _refreshing;
  void Function(AuthSession?)? onSession;

  /// Décalage entre l'horloge du serveur et celle de l'appareil (ms).
  int clockOffset = 0;
  int get serverNow => DateTime.now().millisecondsSinceEpoch + clockOffset;
  String get uid => session!.uid;

  // ------------------------------------------------------------ HTTP

  Future<dynamic> _json(String method, Uri uri, [Object? body, Map<String, String>? headers]) async {
    try {
      final (status, text) = await httpSend(method, uri, body == null ? null : jsonEncode(body), headers);
      if (status < 300) return text.isEmpty ? null : jsonDecode(text);
      throw FirebaseFailure(_errorCode(status, text));
    } on FirebaseFailure {
      rethrow;
    } on Object {
      throw const FirebaseFailure('network');
    }
  }

  static String _errorCode(int status, String text) {
    try {
      final e = (jsonDecode(text) as Map)['error'];
      if (e is Map) return '${e['message']}'.split(' ').first;
      if ('$e'.toLowerCase().contains('permission')) return 'denied';
    } on Object {
      // Réponse non JSON : on garde le code HTTP.
    }
    return status == 401 || status == 403 ? 'denied' : 'http$status';
  }

  // ------------------------------------------------------------ Comptes

  Future<Map<dynamic, dynamic>> _auth(String method, Map<String, dynamic> body) async => await _json('POST', Uri.parse('${config.authHost}/v1/accounts:$method?key=${config.apiKey}'), body) as Map;

  static AuthSession _read(Map<dynamic, dynamic> j, {String? email}) => AuthSession(
    j['localId'] as String,
    j['idToken'] as String,
    j['refreshToken'] as String,
    DateTime.now().add(Duration(seconds: int.parse('${j['expiresIn'] ?? 3600}') - 120)),
    email: email ?? j['email'] as String?,
  );

  AuthSession use(AuthSession s) {
    session = s;
    onSession?.call(s);
    return s;
  }

  AuthSession _store(Map<dynamic, dynamic> j, {String? email}) => use(_read(j, email: email));

  Future<AuthSession> signInGuest() async => _store(await _auth('signUp', {'returnSecureToken': true}));

  Future<AuthSession> signUp(String email, String password) async => _store(await _auth('signUp', {'email': email, 'password': password, 'returnSecureToken': true}), email: email);

  Future<AuthSession> signIn(String email, String password) async => _store(await _auth('signInWithPassword', {'email': email, 'password': password, 'returnSecureToken': true}), email: email);

  /// Ouvre une session Google sans remplacer la session en cours.
  Future<AuthSession> googleSession(String googleToken) async => _read(await _google(googleToken));

  Future<AuthSession> signInGoogle(String googleToken) async => _store(await _google(googleToken));

  /// Rattache Google au compte invité : même identifiant, rien n'est perdu.
  Future<AuthSession> linkGoogle(String googleToken) async {
    final r = await _google(googleToken, await idToken());
    return _store({...r, 'refreshToken': r['refreshToken'] ?? session!.refreshToken});
  }

  Future<Map<dynamic, dynamic>> _google(String googleToken, [String? linkTo]) =>
      _auth('signInWithIdp', {'postBody': 'id_token=${Uri.encodeQueryComponent(googleToken)}&providerId=google.com', 'requestUri': 'http://localhost', 'returnSecureToken': true, 'idToken': ?linkTo});

  /// Transforme le compte invité en compte permanent : même identifiant, rien n'est perdu.
  Future<AuthSession> linkEmail(String email, String password) async {
    final token = await idToken();
    final r = await _auth('signUp', {
      'idToken': token, 'email': email, 'password': password, 'returnSecureToken': true, //
    });
    return _store({...r, 'refreshToken': r['refreshToken'] ?? session!.refreshToken}, email: email);
  }

  Future<void> resetPassword(String email, {String locale = 'fr'}) async {
    await _json('POST', Uri.parse('${config.authHost}/v1/accounts:sendOobCode?key=${config.apiKey}'), {'requestType': 'PASSWORD_RESET', 'email': email}, {'X-Firebase-Locale': locale});
  }

  Future<void> deleteAuthAccount() async {
    await _auth('delete', {'idToken': await idToken()});
    signOut();
  }

  void signOut() {
    session = null;
    onSession?.call(null);
  }

  Future<void> resume(Map<dynamic, dynamic> saved) async {
    session = AuthSession(
      saved['uid'] as String,
      '',
      saved['rt'] as String,
      DateTime.fromMillisecondsSinceEpoch(0), //
      email: saved['em'] as String?,
    );
    await idToken();
  }

  Future<String> idToken() async {
    final s = session;
    if (s == null) throw const FirebaseFailure('signedOut');
    if (DateTime.now().isAfter(s.expiresAt)) {
      await (_refreshing ??= _refresh(s).whenComplete(() => _refreshing = null));
    }
    return s.idToken;
  }

  Future<void> _refresh(AuthSession s) async {
    try {
      final j = await _json('POST', Uri.parse('${config.tokenHost}/v1/token?key=${config.apiKey}'), {'grant_type': 'refresh_token', 'refresh_token': s.refreshToken}) as Map;
      s
        ..idToken = j['id_token'] as String
        ..refreshToken = j['refresh_token'] as String
        ..expiresAt = DateTime.now().add(Duration(seconds: int.parse('${j['expires_in']}') - 120));
      onSession?.call(s);
    } on FirebaseFailure catch (e) {
      const dead = {'TOKEN_EXPIRED', 'USER_DISABLED', 'USER_NOT_FOUND', 'INVALID_REFRESH_TOKEN'};
      if (dead.contains(e.code)) signOut();
      rethrow;
    }
  }

  // ------------------------------------------------------------ Base de données

  Future<Uri> _uri(String path, [Map<String, String> query = const {}]) async {
    final token = session == null ? null : await idToken();
    final base = Uri.parse(config.databaseUrl);
    return base.replace(path: '/${config.root}${path.isEmpty ? '' : '/$path'}.json', queryParameters: {...query, if (config.namespace != null) 'ns': config.namespace!, 'auth': ?token});
  }

  String _path(String path) => '/${config.root}${path.isEmpty ? '' : '/$path'}';

  static Future<T> _wired<T>(Future<T> f) async {
    try {
      return await f;
    } on SocketFailure catch (e) {
      throw FirebaseFailure(e.code);
    }
  }

  Future<dynamic> get(String path, {Map<String, String> query = const {}}) async {
    final w = _socket;
    return w != null && query.isEmpty ? _wired(w.get(_path(path))) : _json('GET', await _uri(path, query));
  }

  Future<void> put(String path, Object? value) async {
    final w = _socket;
    w != null ? await _wired(w.put(_path(path), value)) : await _json('PUT', await _uri(path), value);
  }

  /// Écriture atomique de plusieurs chemins : tout passe ou rien ne passe.
  Future<void> update(String path, Map<String, Object?> values) async {
    final w = _socket;
    w != null ? await _wired(w.merge(_path(path), values)) : await _json('PATCH', await _uri(path), values);
  }

  Future<String> push(String path, Object value) async {
    if (_socket == null) return (await _json('POST', await _uri(path), value) as Map)['name'] as String;
    final id = _pushId();
    await put('$path/$id', value);
    return id;
  }

  Future<void> remove(String path) async => _socket != null ? put(path, null) : _json('DELETE', await _uri(path));

  static const _ids = '-0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz';
  final _rng = Random.secure();
  int _lastMs = 0;

  /// Identifiant trié par date, au format de Firebase.
  String _pushId() {
    var t = _lastMs = max(serverNow, _lastMs + 1);
    final head = List.filled(8, '');
    for (var i = 7; i >= 0; i--) {
      head[i] = _ids[t % 64];
      t ~/= 64;
    }
    return head.join() + [for (var i = 0; i < 12; i++) _ids[_rng.nextInt(64)]].join();
  }

  static const Map<String, String> timestamp = {'.sv': 'timestamp'};

  /// Mesure le décalage d'horloge en écrivant un horodatage serveur.
  Future<void> syncClock(String path) async {
    final t0 = DateTime.now().millisecondsSinceEpoch;
    final dynamic v;
    final int t1;
    if (_socket != null) {
      await put(path, timestamp);
      t1 = DateTime.now().millisecondsSinceEpoch;
      v = await get(path);
    } else {
      v = await _json('PUT', await _uri(path), timestamp);
      t1 = DateTime.now().millisecondsSinceEpoch;
    }
    if (v is int) clockOffset = v - (t0 + t1) ~/ 2;
  }

  /// Émulateur uniquement : écriture hors règles, équivalente à la console Firebase.
  static Future<void> emulatorOwnerPut(FirebaseConfig c, String path, Object? value) async {
    final u = Uri.parse('${c.databaseUrl}/${c.root}/$path.json?ns=${c.namespace!}');
    await Firebase(c)._json('PUT', u, value, {'Authorization': 'Bearer owner'});
  }

  RtdbWatch watch(String path) => RtdbWatch._(this, path);
}

/// Abonnement à un chemin : garde une copie locale à jour et se reconnecte seul.
class RtdbWatch {
  RtdbWatch._(this._fb, this.path) {
    final w = _fb._socket;
    if (w == null) {
      unawaited(_loop());
      return;
    }
    _stop = w.listen(
      _fb._path(path),
      (at, data, patch) {
        _merge(at, data, patch);
        if (!_ctl.isClosed) _ctl.add(value);
      },
      (on, error) {
        failure = error;
        _setConnected(on);
      },
    );
  }

  final Firebase _fb;
  final String path;
  void Function()? _stop;
  final _ctl = StreamController<dynamic>.broadcast();
  final _state = StreamController<bool>.broadcast();
  EventFeed? _feed;
  dynamic value;
  bool _closed = false, connected = false;
  String? failure;

  /// Valeur complète après chaque changement.
  Stream<dynamic> get stream => _ctl.stream;
  Stream<bool> get connection => _state.stream;

  Future<void> _loop() async {
    var fails = 0;
    while (!_closed) {
      try {
        final (status, lines) = await (_feed = EventFeed()).open(await _fb._uri(path));
        if (status != 200) throw FirebaseFailure(Firebase._errorCode(status, await lines.join('\n')));
        failure = null;
        fails = 0;
        _setConnected(true);
        var event = '';
        await for (final line in lines) {
          if (line.startsWith('event:')) {
            event = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            if (event == 'cancel') throw const FirebaseFailure('denied');
            if (event == 'auth_revoked') break;
            if (event == 'put' || event == 'patch') {
              final d = jsonDecode(line.substring(5)) as Map;
              _merge(d['path'] as String, d['data'], event == 'patch');
              if (!_ctl.isClosed) _ctl.add(value);
            }
          }
        }
      } on FirebaseFailure catch (e) {
        failure = e.code;
        fails++;
      } on Object {
        fails++;
      }
      _feed?.close();
      _setConnected(false);
      if (_closed) return;
      await Future<void>.delayed(Duration(milliseconds: min(10000, 300 * (1 << min(fails, 5)))));
    }
  }

  void _setConnected(bool v) {
    if (connected == v || _state.isClosed) return;
    connected = v;
    _state.add(v);
  }

  void _merge(String at, dynamic data, bool patch) {
    final keys = at.split('/').where((k) => k.isNotEmpty).toList();
    if (patch) {
      (data as Map).forEach((k, v) => _set([...keys, ...'$k'.split('/')], v));
    } else {
      _set(keys, data);
    }
  }

  void _set(List<String> keys, dynamic data) {
    if (keys.isEmpty) {
      value = data;
      return;
    }
    // Firebase renvoie parfois des listes : on normalise en dictionnaires.
    Map<String, dynamic> asMap(dynamic v) => switch (v) {
      final Map<String, dynamic> m => m,
      final List<dynamic> l => {
        for (var i = 0; i < l.length; i++)
          if (l[i] != null) '$i': l[i],
      },
      _ => <String, dynamic>{},
    };
    var node = value = asMap(value);
    for (final k in keys.take(keys.length - 1)) {
      node = node[k] = asMap(node[k]);
    }
    data == null ? node.remove(keys.last) : node[keys.last] = data;
  }

  /// Force une reconnexion immédiate (retour au premier plan, changement de réseau).
  void kick() => _stop == null ? _feed?.close() : _fb._socket!.kick();

  Future<void> close() async {
    _closed = true;
    _stop?.call();
    _feed?.close();
    await _ctl.close();
    await _state.close();
  }
}
