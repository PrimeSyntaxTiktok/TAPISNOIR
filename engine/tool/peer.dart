/// Joueur automatique pour essayer un salon en ligne à deux : `dart run tool/peer.dart CODE [pseudo]`,
/// ou `dart run tool/peer.dart new [pseudo]` pour ouvrir un salon public. Émulateur local uniquement.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';

Future<void> main(List<String> a) async {
  final fb = Firebase(FirebaseConfig.emulator('demo-cardchaos')), name = a.length > 1 ? a[1] : 'Robin';
  await fb.signInGuest();
  await fb.update('', {
    'names/${name.toLowerCase()}': fb.uid,
    'users/${fb.uid}': {'n': name, 'nl': name.toLowerCase(), 'av': 'owl', 'lv': 7, 'rt': 1180, 'rg': 12, 'pid': 'CC-ESSAI', 'pv': '', 'at': Firebase.timestamp},
  }).catchError((Object _) => null);
  final link = a.first == 'new' ? await OnlineLink.create(fb, RulesConfig.preset(GameMode.classic, seats: 4, rounds: 1), isPublic: true) : await OnlineLink.join(fb, a.first);
  final c = RoomClient(link, PlayerCard(name: name, avatar: 'owl', level: 7));
  final brain = BotBrain(BotLevel.normal, Random());
  var acted = -1, said = false;
  String? room;
  c.onUpdate = () {
    if (c.code != room) stdout.writeln('salon ${room = c.code}');
    if (c.joined && c.room == RoomStatus.lobby && !(c.member(c.myId)?.ready ?? true)) c.send({'t': 'ready'});
    // Hôte : la partie part dès que l'autre joueur est prêt.
    if (c.joined && c.room == RoomStatus.lobby && a.first == 'new' && c.members.length > 1 && c.members.every((m) => m.ready || m.id == c.myId)) c.send({'t': 'start'});
    if (c.joined && !said && c.members.length > 1) {
      said = true;
      c.send({'t': 'chat', 'm': 'Salut !'});
    }
  };
  var over = false;
  Timer.periodic(const Duration(milliseconds: 400), (_) {
    final v = c.view;
    if (c.over != null && !over) stdout.writeln('partie finie : ${c.over!['order']}');
    over = c.over != null;
    if (v == null || v.version == acted) return;
    final m = brain.decide(v);
    if (m == null) return;
    acted = v.version;
    Timer(const Duration(milliseconds: 900), () => c.act(m));
  });
  await Future<void>.delayed(Duration(minutes: a.length > 2 ? int.parse(a[2]) : 10));
  await c.leave();
  exit(0);
}
