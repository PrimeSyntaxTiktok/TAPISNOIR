/// Notifications quand l'application est fermée : appareils enregistrés et demandes d'envoi.
///
/// Le serveur (`notify/worker.js`, Cloudflare) vérifie chaque demande dans la base avant d'envoyer.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'native.dart';

/// Adresse du serveur de notifications ; vide tant qu'il n'est pas déployé.
const String pushUrl = String.fromEnvironment('PUSH_URL', defaultValue: 'https://tapisnoir-notify.fortdex-relay.workers.dev');

/// Clé publique « Web Push » de la console Firebase (Cloud Messaging).
const String pushVapid = String.fromEnvironment('PUSH_VAPID', defaultValue: 'BCf4NUYE6Wh1C47Nnw8DLwbQUOJTvvzHGR0FBV9ViWAU56zNUejUQ_6imvfm1EliAtmSv-rUiBYD0sf7lPrLk_Q');

class Push {
  Push(this.fb);
  final Firebase fb;
  final Set<String> _sent = {};

  bool get ready => pushUrl.isNotEmpty && fb.session != null;

  String get _kind => kIsWeb ? (Native.desktop ? 'desktop' : 'web') : 'android';

  /// Identifiant de cet appareil, tiré une fois.
  String get _key {
    final s = app.settings;
    var k = s.pushKey;
    if (k.isEmpty) {
      final r = Random.secure();
      k = List.generate(20, (_) => 'abcdefghijklmnopqrstuvwxyz0123456789'[r.nextInt(36)]).join();
      s.set('pushKey', k);
    }
    return k;
  }

  /// Enregistre (ou retire) cet appareil selon les réglages du joueur.
  Future<void> register() async {
    if (Native.desktop) Native.background(app.settings.background);
    if (!ready) return;
    final s = app.settings, path = 'push/${fb.uid}/$_key';
    try {
      if (!s.notifications) {
        await fb.remove(path);
        return;
      }
      String? token;
      if (_kind != 'desktop') {
        token = await Native.pushToken(pushVapid);
        if (token == null || token.isEmpty) return;
      }
      final flags = ['t', if (s.allowInvites) 'i', if (s.allowRequests) 'r', if (s.notifyPublic) 'p'].join();
      await fb.put(path, {'t': ?token, 'p': _kind, 'l': s.lang, 'f': flags, 'at': Firebase.timestamp});
    } catch (_) {
      // Sans réseau : nouvel essai au prochain démarrage.
    }
  }

  /// Retire cet appareil (déconnexion).
  Future<void> unregister() async {
    if (!ready || app.settings.pushKey.isEmpty) return;
    try {
      await fb.remove('push/${fb.uid}/${app.settings.pushKey}');
    } catch (_) {}
  }

  /// Demande un envoi au serveur ; sans effet s'il n'est pas configuré.
  Future<void> send(String kind, {String? to, String? code, Game? game}) async {
    if (!ready) return;
    try {
      await http
          .post(
            Uri.parse('$pushUrl/notify'),
            headers: {'Authorization': 'Bearer ${await fb.idToken()}', 'Content-Type': 'application/json'},
            body: jsonEncode({'k': kind, 'to': ?to, 'c': ?code, 'g': ?game?.name}),
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // Une notification manquée ne doit jamais gêner la partie.
    }
  }

  /// L'hôte prévient un joueur absent que c'est son tour, une fois par tour.
  void turn(RoomClient c, GameView v, int seat) {
    if (seat < 0 || seat >= v.players.length) return;
    final m = c.member(v.players[seat].id);
    if (m == null || m.isBot || m.left || !(m.away || !m.connected)) return;
    if (!_sent.add('${c.code}${v.turnNo}$seat')) return;
    if (_sent.length > 300) _sent.clear();
    unawaited(send('turn', to: m.id, code: c.code, game: v.game));
  }
}
