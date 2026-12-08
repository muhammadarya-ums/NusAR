/// Aturan hasil pindaian (sama dengan `lib/scanner.ts` versi web).
///
/// Rute internal aplikasi (mis. `/stage1/level1`) langsung dibuka. Tautan
/// http(s) hanya ditampilkan dan baru dibuka bila pengguna menekan tombol.
library;

final RegExp _internalRoute = RegExp(r'^/[a-z0-9\-/]*$', caseSensitive: false);

bool isInternalRoute(String text) => _internalRoute.hasMatch(text) && !text.contains('//');

bool isWebLink(String text) {
  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return false;
  return uri.scheme == 'http' || uri.scheme == 'https';
}
