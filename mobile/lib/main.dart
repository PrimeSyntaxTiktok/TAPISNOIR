import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app.dart';
import 'core/audio.dart';
import 'core/native.dart';
import 'core/session.dart';
import 'screens/boot.dart';
import 'ui/widgets.dart';

void main() => runZonedGuarded(
  () {
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent));
    final old = FlutterError.onError;
    FlutterError.onError = (d) {
      old?.call(d);
      if (app.ready) app.cloud.logError(d.exception, d.stack);
    };
    LicenseRegistry.addLicense(() async* {
      for (final f in ['Lilita', 'Outfit']) {
        yield LicenseEntryWithLineBreaks([f], await rootBundle.loadString('assets/fonts/OFL-$f.txt'));
      }
    });
    Native.onLink = (code) => app.pendingJoin.value = code;
    Native.onAuth = (url) => app.cloud.googleReturn(url);
    unawaited(Native.init());
    runApp(const CardChaos());
  },
  (e, s) {
    debugPrint('$e\n$s');
    if (app.ready) app.cloud.logError(e, s);
  },
);

class CardChaos extends StatefulWidget {
  const CardChaos({super.key, this.home = const BootScreen()});
  final Widget home;
  @override
  State<CardChaos> createState() => _CardChaosState();
}

class _CardChaosState extends State<CardChaos> {
  late final AppLifecycleListener _life;
  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onHide: () {
        if (!app.ready) return;
        audio.pause();
        session?.pause();
        app
          ..saveNow()
          ..cloud.pause();
      },
      onShow: () {
        if (!app.ready) return;
        audio.resume();
        app.profile.refreshPeriods(DateTime.now());
        app.cloud.resume();
        session?.onlineLink?.wake();
      },
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (_, _) => MaterialApp(
      title: Brand.name,
      debugShowCheckedModeBanner: false,
      navigatorKey: navKey,
      theme: buildTheme(),
      builder: (c, w) {
        final m = MediaQuery.of(c), k = app.ready ? app.settings.textScale : 1.0;
        // Taille choisie dans le jeu × taille Android, bornée pour garder des écrans lisibles.
        return MediaQuery(
          data: m.copyWith(textScaler: TextScaler.linear((m.textScaler.scale(16) / 16 * k).clamp(.85, 1.45))),
          child: w!,
        );
      },
      home: widget.home,
    ),
  );
}
