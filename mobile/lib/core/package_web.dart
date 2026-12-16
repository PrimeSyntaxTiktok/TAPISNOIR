library;

class PackageError implements Exception {
  const PackageError(this.code);
  final String code;
}

Future<String> fetchPackage(String url, String sums, String dir, String asset, void Function(double) onProgress) => throw const PackageError('manual');
