/// Ce que le jeu demande à l'appareil : Android, navigateur ou application Windows.
library;

export 'native_io.dart' if (dart.library.js_interop) 'native_web.dart';
