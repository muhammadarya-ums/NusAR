import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusar/app/app.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/pages/scan_page.dart';
import 'package:nusar/services/haptics.dart';
import 'package:nusar/services/sfx.dart';
import 'package:nusar/services/speech.dart';

/// Ukuran layar yang diuji (logical pixel).
const phoneSmall = Size(360, 640);
const phone = Size(412, 915);
const tabletLandscape = Size(1280, 800);

const screens = {'hp-kecil': phoneSmall, 'hp': phone, 'tablet': tabletLandscape};

/// Matikan semua plugin (TTS, audio, kamera, getar) dan kosongkan store.
void setUpTestEnvironment() {
  SpeechService.useEngine = false;
  SfxService.useEngine = false;
  ScanPage.useCamera = false;
  Haptics.enabled = false;
  AppStore.instance.resetForTest();
  Haptics.enabled = false;
}

Future<void> setScreen(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
}

/// Buka aplikasi langsung di [route] (seperti deep link / QR).
Future<void> pumpApp(WidgetTester tester, String route) async {
  await tester.pumpWidget(NusArApp(initialRoute: route));
  await settle(tester);
}

/// Animasi di aplikasi ini ada yang berulang terus, jadi tidak bisa memakai
/// `pumpAndSettle`; cukup majukan waktu beberapa langkah.
Future<void> settle(WidgetTester tester, [Duration total = const Duration(milliseconds: 1200)]) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

/// Tutup aplikasi dan habiskan timer yang tersisa (narasi tiruan, dsb.).
Future<void> tearDownApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(minutes: 1));
}

/// Gulir semua area gulir vertikal sampai bawah agar konten lazy ikut dibangun.
Future<void> scrollThrough(WidgetTester tester) async {
  final scrollables = find.byWidgetPredicate((w) => w is Scrollable && (w.axisDirection == AxisDirection.down));
  if (scrollables.evaluate().isEmpty) return;
  final target = scrollables.first;
  for (var i = 0; i < 12; i++) {
    final state = tester.state<ScrollableState>(target);
    final pos = state.position;
    if (pos.pixels >= pos.maxScrollExtent) break;
    pos.jumpTo((pos.pixels + 500).clamp(0, pos.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settle(tester, const Duration(milliseconds: 300));
}

/// Gulir sampai [finder] terlihat, lalu ketuk.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
  await settle(tester);
}
