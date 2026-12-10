import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Muat font asli (Roboto, Material Icons, Baloo2) sebelum semua tes, agar
/// pengukuran teks sama dengan di perangkat Android. Tanpa ini, flutter_test
/// memakai font kotak-kotak yang jauh lebih lebar sehingga hasil uji tata
/// letak (overflow) tidak realistis.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final root = Platform.environment['FLUTTER_ROOT'] ?? _flutterRootFromTester() ?? 'C:/dev/flutter';
  final fonts = '$root/bin/cache/artifacts/material_fonts';

  Future<ByteData> file(String path) async => ByteData.sublistView(await File(path).readAsBytes());

  final roboto = FontLoader('Roboto');
  for (final w in ['regular', 'medium', 'bold', 'black', 'light']) {
    final f = File('$fonts/roboto-$w.ttf');
    if (f.existsSync()) roboto.addFont(file(f.path));
  }
  await roboto.load();

  final icons = File('$fonts/materialicons-regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(file(icons.path))).load();
  }

  final baloo = FontLoader('Baloo2');
  for (final w in ['600', '700', '800']) {
    baloo.addFont(rootBundle.load('assets/fonts/Baloo2-$w.ttf'));
  }
  await baloo.load();

  // Font sistem Apple (San Francisco) untuk tes mode iOS/macOS. Di Mac (CI)
  // pakai font aslinya; di Windows pakai Arial (proporsinya mirip SF dan
  // sedikit lebih lebar dari Roboto, jadi lebih ketat); terakhir Roboto.
  final appleCandidates = <List<String>>[
    ['/System/Library/Fonts/SFNS.ttf'],
    ['C:/Windows/Fonts/arial.ttf', 'C:/Windows/Fonts/arialbd.ttf'],
    ['/System/Library/Fonts/Supplemental/Arial.ttf', '/System/Library/Fonts/Supplemental/Arial Bold.ttf'],
    [for (final w in ['regular', 'bold']) '$fonts/roboto-$w.ttf'],
  ];
  final appleFiles = appleCandidates.firstWhere((c) => c.every((p) => File(p).existsSync()), orElse: () => const []);
  for (final family in ['CupertinoSystemText', 'CupertinoSystemDisplay', '.AppleSystemUIFont']) {
    final loader = FontLoader(family);
    for (final path in appleFiles) {
      loader.addFont(file(path));
    }
    await loader.load();
  }

  await testMain();
}

/// `flutter_tester` berada di `<FLUTTER_ROOT>/bin/cache/artifacts/engine/…`.
String? _flutterRootFromTester() {
  final exe = Platform.resolvedExecutable.replaceAll(r'\', '/');
  final index = exe.indexOf('/bin/cache/');
  return index > 0 ? exe.substring(0, index) : null;
}
