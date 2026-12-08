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
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'C:/dev/flutter';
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

  await testMain();
}
