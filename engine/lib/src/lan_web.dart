/// Un navigateur ne peut ni ouvrir de serveur ni écouter le réseau local : pas de partie Wi-Fi sur le web.
library;

import 'client.dart';
import 'host.dart';

const bool lanSupported = false;
const int lanPort = 47820;

class LanRoomInfo {
  const LanRoomInfo(this.address, this.port, this.code, this.host, this.mode, this.players, this.seats);
  final String address, code, host, mode;
  final int port, players, seats;
  String get endpoint => '$address:$port';
}

Never _no() => throw UnsupportedError('Wi-Fi local');

Future<List<String>> localAddresses() async => const [];

class LanServer {
  int get port => lanPort;
  static Future<LanServer> start(HostIsolate host) => _no();
  void deliver(String to, String channel, Map<String, dynamic> payload) {}
  Future<void> close() async {}
}

class LanLink implements RoomLink {
  LanLink(this.endpoint, {String? id, String? key}) : myId = id ?? '', key = key ?? '' {
    _no();
  }
  final String endpoint, key;
  @override
  final String myId;
  @override
  Stream<(String, Map<dynamic, dynamic>)> get messages => _no();
  @override
  Stream<LinkStatus> get status => _no();
  @override
  void send(Map<String, dynamic> message) {}
  @override
  Future<void> close() async {}
}

class LanDiscovery {
  void Function(List<LanRoomInfo>)? onChange;
  Future<bool> start() async => false;
  void stop() {}
}
