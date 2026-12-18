/// Navigateur et application Windows : pont vers `web/chaos.js`.
library;

import 'dart:convert';
import 'dart:js_interop';

import 'links.dart';

@JS('chaos')
external _Chaos get _js;

extension type _Chaos(JSObject _) implements JSObject {
  external bool get pc;
  external bool get iosBrowser;
  external bool get desktop;
  external bool get ogg;
  external JSPromise<JSString> google(String lang);
  external String takeLink();
  external void open(String url);
  external JSPromise<JSBoolean> askNotify();
  external void notify(String title, String body);
  external void onUpdate(JSFunction f);
  external void check();
  external void install();
  external void fullscreen();
  external JSPromise<JSString> version();
  external JSPromise<JSString> pushToken(String vapid);
  external void background(bool on);
}

abstract final class Native {
  static void Function(String code)? onLink;
  static void Function(Uri url)? onAuth;

  /// Affichage PC : barre latérale, grande table, souris et clavier.
  static bool pc = _js.pc;

  static final bool ogg = _js.ogg;

  /// iPhone ou iPad dans le navigateur, pas encore sur l'écran d'accueil.
  static final bool iosBrowser = _js.iosBrowser;

  /// Application Windows.
  static bool desktop = _js.desktop;

  static Future<void> init() async {
    final code = roomCodeOf(_js.takeLink());
    if (code != null) onLink?.call(code);
  }

  static Future<(String, int)> version() async {
    final j = jsonDecode((await _js.version().toDart).toDart) as Map;
    return ('${j['version']}', int.tryParse('${j['build_number']}') ?? 1);
  }

  static Future<void> openUrl(String url) async => _js.open(url);
  static Future<bool> askNotifications() async => (await _js.askNotify().toDart).toDart;
  static Future<void> notify(int id, String title, String body) async => _js.notify(title, body);

  /// Jeton de notification du navigateur, ou chaîne vide.
  static Future<String?> pushToken(String vapid) async => (await _js.pushToken(vapid).toDart).toDart;

  /// Application Windows : reste dans la zone de notification et démarre avec Windows.
  static void background(bool on) => _js.background(on);

  /// « +jeton » ou « -code d'erreur ».
  static Future<String> google(String lang) async => (await _js.google(lang).toDart).toDart;

  static void onUpdate(void Function(Map<String, dynamic>) f) => _js.onUpdate(((JSString s) => f(jsonDecode(s.toDart) as Map<String, dynamic>)).toJS);
  static void checkUpdate() => _js.check();
  static void installUpdate() => _js.install();
  static void fullscreen() => _js.fullscreen();

  // Android seulement.
  static Future<void> setRefreshRate(int fps) async {}
  static Future<void> multicast(bool on) async {}
  static Future<String?> abi() async => null;
  static Future<String?> updateDir() async => null;
  static Future<bool> sameSignature(String path) async => false;
  static Future<String> install(String path) async => 'error';
}
