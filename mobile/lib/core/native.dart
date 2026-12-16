/// Pont vers le code Android : mises à jour, liens, Wi-Fi local, fréquence d'écran, notifications.
library;

import 'package:flutter/services.dart';

abstract final class Native {
  static const _ch = MethodChannel('cardchaos/native');
  static void Function(String code)? onLink;
  static void Function(Uri url)? onAuth;

  static Future<T?> _call<T>(String m, [Object? a]) async {
    try {
      return await _ch.invokeMethod<T>(m, a);
    } on MissingPluginException {
      return null; // Tests et autres plateformes.
    } on PlatformException {
      return null;
    }
  }

  static Future<void> init() async {
    _ch.setMethodCallHandler((c) async {
      if (c.method == 'link') _link(c.arguments as String?);
    });
    _link(await _call<String>('initialLink'));
  }

  static void _link(String? url) {
    if (url != null && url.startsWith('cardchaos://auth')) {
      final u = Uri.tryParse(url);
      if (u != null) onAuth?.call(u);
      return;
    }
    final code = url == null ? null : roomCodeOf(url);
    if (code != null) onLink?.call(code);
  }

  /// Extrait un code de salon d'un lien, d'un QR code ou d'une saisie.
  static String? roomCodeOf(String s) {
    final m = RegExp(r'(?:join/|code=|^)([A-Z2-9]{6})$').firstMatch(s.trim().toUpperCase().replaceAll('JOIN/', 'join/').replaceAll('CODE=', 'code='));
    return m?.group(1);
  }

  static Future<void> setRefreshRate(int fps) => _call('refreshRate', fps);

  /// Réception des annonces UDP : Android les filtre sans ce verrou.
  static Future<void> multicast(bool on) => _call('multicast', on);

  static Future<String?> abi() => _call('abi');
  static Future<String?> updateDir() => _call('updateDir');

  /// Compare la signature de l'APK téléchargé à celle de l'application installée.
  static Future<bool> sameSignature(String path) async => await _call<bool>('sameSignature', path) ?? false;

  /// `ok`, `permission` (l'écran d'autorisation Android s'ouvre) ou `error`.
  static Future<String> install(String path) async => await _call<String>('install', path) ?? 'error';

  static Future<void> openUrl(String url) => _call('openUrl', url);
  static Future<bool> askNotifications() async => await _call<bool>('askNotifications') ?? false;
  static Future<void> notify(int id, String title, String body) => _call('notify', {'id': id, 'title': title, 'body': body});
}
