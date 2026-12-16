/// Mises à jour depuis les releases GitHub : téléchargement HTTPS, empreinte SHA-256,
/// contrôle de la signature, puis installation confirmée par Android.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'native.dart';

enum UpdateStep { idle, checking, upToDate, available, downloading, ready, failed }

class Updater extends ChangeNotifier {
  UpdateStep step = UpdateStep.idle;
  String latest = '', notes = '', error = '';
  String? _url, _sumsUrl, _file;
  String _asset = '';
  double progress = 0;

  /// Version minimale acceptée (`config/minVersion`).
  bool get mandatory => compare(app.version, '${app.cloud.config['minVersion'] ?? '0'}') < 0;
  String get page => 'https://github.com/${Brand.repo}/releases/latest';

  static int compare(String a, String b) {
    List<int> n(String s) => [for (final p in s.replaceFirst('v', '').split('.')) int.tryParse(p.split(RegExp('[^0-9]')).first) ?? 0];
    final x = n(a), y = n(b);
    for (var i = 0; i < 3; i++) {
      final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }

  void _set(UpdateStep s, [String e = '']) {
    step = s;
    error = e;
    notifyListeners();
  }

  Future<void> check() async {
    if (step == UpdateStep.checking || step == UpdateStep.downloading) return;
    _set(UpdateStep.checking);
    try {
      final r = await http.get(Uri.parse('https://api.github.com/repos/${Brand.repo}/releases/latest'), headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 12));
      if (r.statusCode == 404) return _set(UpdateStep.upToDate);
      if (r.statusCode != 200) return _set(UpdateStep.failed, 'http');
      final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      latest = '${j['tag_name']}'.replaceFirst('v', '');
      notes = '${j['body'] ?? ''}'.trim();
      if (compare(latest, app.version) <= 0) return _set(UpdateStep.upToDate);
      final abi = await Native.abi() ?? '';
      _url = _sumsUrl = null;
      final assets = {for (final a in j['assets'] as List) '${(a as Map)['name']}': '${a['browser_download_url']}'};
      for (final n in ['CARD_CHAOS-$abi.apk', 'CARD_CHAOS-release.apk']) {
        if (_url == null && assets[n] != null) {
          _url = assets[n];
          _asset = n;
        }
      }
      _sumsUrl = assets['SHA256SUMS.txt'];
      _set(UpdateStep.available);
    } on Object {
      _set(UpdateStep.failed, 'network');
    }
  }

  Future<void> download() async {
    final url = _url, sums = _sumsUrl, dir = await Native.updateDir();
    if (url == null || sums == null || dir == null) return _set(UpdateStep.failed, 'manual');
    if (!url.startsWith('https://') || !sums.startsWith('https://')) return _set(UpdateStep.failed, 'integrity');
    progress = 0;
    _set(UpdateStep.downloading);
    final client = http.Client();
    final file = File('$dir/$_asset');
    try {
      final expected = LineSplitter.split((await client.get(Uri.parse(sums))).body)
          .map((l) => l.trim().split(RegExp(r'\s+\*?')))
          .where((p) => p.length == 2 && p[1] == _asset)
          .firstOrNull
          ?.first
          .toLowerCase();
      if (expected == null) return _set(UpdateStep.failed, 'integrity');
      final r = await client.send(http.Request('GET', Uri.parse(url)));
      if (r.statusCode != 200) return _set(UpdateStep.failed, 'http');
      final out = file.openWrite();
      var got = 0, shown = 0.0;
      final total = r.contentLength ?? 0;
      await for (final c in r.stream.timeout(const Duration(seconds: 30))) {
        out.add(c);
        got += c.length;
        if (total > 0) progress = got / total;
        if (progress - shown > 0.01) {
          shown = progress;
          notifyListeners();
        }
      }
      await out.close();
      final digest = (await sha256.bind(file.openRead()).first).toString();
      if (digest != expected || !await Native.sameSignature(file.path)) {
        await file.delete();
        return _set(UpdateStep.failed, 'integrity');
      }
      _file = file.path;
      _set(UpdateStep.ready);
      await install();
    } on Object {
      if (file.existsSync()) file.deleteSync();
      _set(UpdateStep.failed, 'network');
    } finally {
      client.close();
    }
  }

  /// Ouvre l'installateur Android, qui demande toujours la confirmation du joueur.
  Future<void> install() async {
    if (_file == null) return;
    final r = await Native.install(_file!);
    if (r == 'error') _set(UpdateStep.failed, 'manual');
  }
}

final Updater updater = Updater();
