import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app.dart';
import 'core/audio.dart';
import 'core/native.dart';
import 'core/session.dart';
import 'screens/boot.dart';
import 'ui/shell.dart';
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
    if (Native.pc) HardwareKeyboard.instance.addHandler(_escape);
    _life = AppLifecycleListener(
      onHide: () {
        if (!app.ready) return;
        audio.pause();
        session?.pause();
        session?.away(true);
        app.saveNow();
        // Sur PC, changer d'onglet ou de fenêtre ne met pas hors ligne.
        if (!Native.pc) app.cloud.pause();
      },
      onShow: () {
        if (!app.ready) return;
        audio.resume();
        app.profile.refreshPeriods(DateTime.now());
        app.cloud.resume();
        session?.onlineLink?.wake();
        session?.away(false);
      },
    );
  }

  @override
  void dispose() {
    if (Native.pc) HardwareKeyboard.instance.removeHandler(_escape);
    _life.dispose();
    super.dispose();
  }

  /// Échap : retour, ou menu pendant une partie. Les fenêtres gèrent déjà cette touche.
  bool _escape(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape || pcNav.popup) return false;
    unawaited(navKey.currentState?.maybePop());
    return true;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (_, _) => MaterialApp(
      title: Brand.name,
      debugShowCheckedModeBanner: false,
      navigatorKey: navKey,
      initialRoute: '/',
      navigatorObservers: [pcNav],
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      theme: buildTheme(),
      builder: (c, w) {
        final m = MediaQuery.of(c), k = app.ready ? app.settings.textScale : 1.0;
        // Taille choisie dans le jeu × taille Android, bornée pour garder des écrans lisibles.
        return MediaQuery(
          data: m.copyWith(textScaler: TextScaler.linear((m.textScaler.scale(16) / 16 * k).clamp(.85, 1.45))),
          child: Listener(
            onPointerUp: (_) => audio.unlock(),
            child: Native.pc ? PcShell(child: w!) : w!,
          ),
        );
      },
      home: widget.home,
    ),
  );
}
