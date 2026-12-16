import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:card_chaos/core/app.dart';
import 'package:card_chaos/core/audio.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFonts() async {
  for (final (family, files) in [
    ('Lilita', ['LilitaOne-Regular']),
    ('Outfit', ['Outfit-400', 'Outfit-600', 'Outfit-800']),
  ]) {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())));
    }
    await l.load();
  }
  final icons = Directory('${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['USERPROFILE']}/dev-tools/flutter'}/bin/cache/artifacts/material_fonts');
  final f = File('${icons.path}/MaterialIcons-Regular.otf');
  if (f.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
  }
}

/// Enregistre le rendu de [finder] dans `build/<name>.png`.
Future<void> shot(WidgetTester tester, Finder finder, String name, {double ratio = 1}) async {
  final b = tester.renderObject<RenderRepaintBoundary>(finder);
  await tester.runAsync(() async {
    final i = await b.toImage(pixelRatio: ratio);
    final d = await i.toByteData(format: ui.ImageByteFormat.png);
    File('build/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

/// Application réelle, sans réseau ni son, avec un profil déjà avancé.
Future<void> bootApp({Map<String, Object> settings = const {}}) async {
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'lang': 'fr', 'introDone': true, 'tutorialDone': true, 'music': 0.0, 'sfx': 0.0, 'reduceMotion': true, ...settings}),
  });
  PackageInfo.setMockInitialValues(appName: 'CARD CHAOS', packageName: 'com.primesyntax.cardchaos', version: '1.0.0', buildNumber: '1', buildSignature: '');
  app.settings = Settings({});
  audio.disable();
  await app.load();
  app.profile
    ..name = 'Alex'
    ..coins = 1850
    ..xp = 5200;
}

void setScreen(WidgetTester t, Size s) {
  t.view
    ..physicalSize = s
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// Laisse tourner l'isolat de l'arbitre et les animations en temps réel.
Future<void> live(WidgetTester t, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 50));
  }
}
