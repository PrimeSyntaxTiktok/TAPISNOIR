/// Musiques, effets et vibrations.
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'native.dart';

final GameAudio audio = GameAudio();

class GameAudio {
  late final AudioPlayer _music = AudioPlayer(playerId: 'music');
  final List<AudioPlayer> _pool = [];
  int _next = 0;
  String? _track;
  bool _paused = false, _ok = true;
  final Map<String, DateTime> _last = {};

  double get _musicVol => app.settings.master * app.settings.music * 0.6;
  double get _sfxVol => app.settings.master * app.settings.sfx;

  static String _file(String name) => 'sounds/$name.${Native.ogg ? 'ogg' : 'mp3'}';

  /// Coupe toute sortie (tests automatiques).
  void disable() => _ok = false;

  Future<void> init() async {
    if (!_ok) return;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(contentType: AndroidContentType.sonification, usageType: AndroidUsageType.game, audioFocus: AndroidAudioFocus.none),
        ),
      );
      await _music.setReleaseMode(ReleaseMode.loop);
      for (var i = 0; i < 6; i++) {
        final p = AudioPlayer(playerId: 'sfx$i');
        await p.setReleaseMode(ReleaseMode.stop);
        _pool.add(p);
      }
    } on Object {
      _ok = false; // Pas de sortie audio : le jeu reste jouable.
    }
    app.settings.addListener(applyVolume);
  }

  void applyVolume() {
    if (!_ok) return;
    unawaited(_music.setVolume(_musicVol));
    if (_musicVol > 0 && !_paused && _track != null && _music.state != PlayerState.playing) {
      final t = _track;
      _track = null;
      music(t!);
    }
  }

  void music(String track) {
    if (!_ok || _track == track) return;
    _track = track;
    if (_musicVol <= 0 || _paused) return;
    unawaited(_music.play(AssetSource(_file(track)), volume: _musicVol).catchError((Object _) {}));
  }

  void play(String name, {double volume = 1}) {
    if (!_ok || _pool.isEmpty || _sfxVol <= 0 || _paused) return;
    final now = DateTime.now(), l = _last[name];
    if (l != null && now.difference(l).inMilliseconds < 45) return;
    _last[name] = now;
    final p = _pool[_next = (_next + 1) % _pool.length];
    unawaited(p.play(AssetSource(_file(name)), volume: (_sfxVol * volume).clamp(0, 1)).catchError((Object _) {}));
  }

  void tap() {
    play('tap', volume: 0.6);
    buzz(0);
  }

  /// 0 = léger, 1 = moyen, 2 = fort.
  void buzz(int strength) {
    if (!app.settings.vibration || Native.pc) return;
    unawaited(switch (strength) {
      0 => HapticFeedback.selectionClick(),
      1 => HapticFeedback.mediumImpact(),
      _ => HapticFeedback.heavyImpact(),
    });
  }

  bool _unlocked = !kIsWeb;

  /// Un navigateur ne laisse jouer du son qu'après un premier clic.
  void unlock() {
    if (_unlocked || !_ok || _track == null) return;
    _unlocked = true;
    final t = _track!;
    _track = null;
    music(t);
  }

  void pause() {
    _paused = true;
    if (_ok) unawaited(_music.pause());
  }

  void resume() {
    _paused = false;
    if (!_ok || _track == null || _musicVol <= 0) return;
    unawaited(_music.resume());
  }
}
