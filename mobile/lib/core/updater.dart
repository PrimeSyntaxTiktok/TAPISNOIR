/// Mises à jour depuis les releases GitHub. Android : téléchargement HTTPS, empreinte SHA-256,
/// contrôle de la signature, puis installation confirmée par Android. Windows : l'application
/// télécharge seule, le jeu suit l'avancement. Navigateur : la page est toujours à jour.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'native.dart';
import 'package_io.dart' if (dart.library.js_interop) 'package_web.dart';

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

  /// Application Windows : suit le téléchargement fait en arrière-plan.
  void _desktop(Map<String, dynamic> s) {
    latest = '${s['version'] ?? latest}';
    progress = (s['percent'] as num? ?? 0) / 100;
    _set(switch (s['status']) {
      'checking' => UpdateStep.checking,
      'downloading' => UpdateStep.downloading,
      'ready' => UpdateStep.ready,
      'error' => UpdateStep.failed,
      'uptodate' => UpdateStep.upToDate,
      _ => UpdateStep.idle,
    }, s['status'] == 'error' ? 'manual' : '');
  }

  bool _linked = false;

  Future<void> check() async {
    if (step == UpdateStep.checking || step == UpdateStep.downloading) return;
    if (kIsWeb) {
      if (!Native.desktop) return _set(UpdateStep.upToDate);
      if (!_linked) Native.onUpdate(_desktop);
      _linked = true;
      return Native.checkUpdate();
    }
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
    var shown = 0.0;
    try {
      _file = await fetchPackage(url, sums, dir, _asset, (p) {
        progress = p;
        if (p - shown < 0.01) return;
        shown = p;
        notifyListeners();
      });
      _set(UpdateStep.ready);
      await install();
    } on PackageError catch (e) {
      _set(UpdateStep.failed, e.code);
    } on Object {
      _set(UpdateStep.failed, 'network');
    }
  }

  /// Ouvre l'installateur Android, qui demande toujours la confirmation du joueur.
  Future<void> install() async {
    if (kIsWeb) return Native.installUpdate();
    if (_file == null) return;
    final r = await Native.install(_file!);
    if (r == 'error') _set(UpdateStep.failed, 'manual');
  }
}

final Updater updater = Updater();
