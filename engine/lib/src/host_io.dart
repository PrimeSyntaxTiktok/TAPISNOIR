library;

import 'dart:async';
import 'dart:isolate';

import 'host_core.dart';

class HostThread {
  HostThread._(this._isolate, this._out, this._in);
  final Isolate _isolate;
  final ReceivePort _out;
  final SendPort _in;

  static Future<HostThread> start(List<dynamic> args, void Function(List<dynamic>) onMessage) async {
    final out = ReceivePort(), ready = Completer<SendPort>();
    out.listen((m) => m is SendPort ? ready.complete(m) : onMessage(m as List));
    final iso = await Isolate.spawn(_run, [out.sendPort, args]);
    return HostThread._(iso, out, await ready.future);
  }

  static void _run(List<dynamic> a) {
    final out = a[0] as SendPort, rx = ReceivePort();
    final core = HostCore(a[1] as List, out.send);
    out.send(rx.sendPort);
    rx.listen((m) => core.handle(m as List));
  }

  void send(List<dynamic> m) => _in.send(m);

  void close() {
    _isolate.kill();
    _out.close();
  }
}
