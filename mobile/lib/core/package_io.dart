/// Téléchargement contrôlé d'un APK.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'native.dart';

class PackageError implements Exception {
  const PackageError(this.code);
  final String code;
}

/// Renvoie le chemin du fichier, vérifié par son empreinte SHA-256 et sa signature.
Future<String> fetchPackage(String url, String sums, String dir, String asset, void Function(double) onProgress) async {
  final client = http.Client(), file = File('$dir/$asset');
  try {
    final expected = LineSplitter.split((await client.get(Uri.parse(sums))).body)
        .map((l) => l.trim().split(RegExp(r'\s+\*?')))
        .where((p) => p.length == 2 && p[1] == asset)
        .firstOrNull
        ?.first
        .toLowerCase();
    if (expected == null) throw const PackageError('integrity');
    final r = await client.send(http.Request('GET', Uri.parse(url)));
    if (r.statusCode != 200) throw const PackageError('http');
    final out = file.openWrite();
    var got = 0;
    final total = r.contentLength ?? 0;
    await for (final c in r.stream.timeout(const Duration(seconds: 30))) {
      out.add(c);
      got += c.length;
      if (total > 0) onProgress(got / total);
    }
    await out.close();
    final digest = (await sha256.bind(file.openRead()).first).toString();
    if (digest != expected || !await Native.sameSignature(file.path)) throw const PackageError('integrity');
    return file.path;
  } on Object {
    if (file.existsSync()) file.deleteSync();
    rethrow;
  } finally {
    client.close();
  }
}
