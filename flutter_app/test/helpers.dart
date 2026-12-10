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

/// Perangkat Apple yang diuji: ukuran layar (pt), skala, dan area aman
/// (poni/Dynamic Island, indikator Home, bilah status iPad).
class Device {
  const Device(this.name, this.size, {this.platform = TargetPlatform.iOS, this.dpr = 3, this.padding = EdgeInsets.zero});
  final String name;
  final Size size;
  final TargetPlatform platform;
  final double dpr;
  final EdgeInsets padding;

  @override
  String toString() => name;
}

/// iPhone SE generasi 1 = layar iPhone terkecil yang masih bisa memasang
/// iOS 15 (versi minimum aplikasi). Jendela Mac minimum sesuai
/// `contentMinSize` di macos/Runner/MainFlutterWindow.swift.
const iPhoneSE = Device('iPhone SE gen-1', Size(320, 568), dpr: 2, padding: EdgeInsets.only(top: 20));
const appleDevices = <Device>[
  iPhoneSE,
  Device('iPhone 16 Pro', Size(402, 874), padding: EdgeInsets.only(top: 62, bottom: 34)),
  Device('iPhone 16 Pro Max lanskap', Size(956, 440), padding: EdgeInsets.only(left: 62, right: 62, bottom: 21)),
  Device('iPad mini', Size(744, 1133), dpr: 2, padding: EdgeInsets.only(top: 24, bottom: 20)),
  Device('iPad Pro 13 lanskap', Size(1376, 1032), dpr: 2, padding: EdgeInsets.only(top: 24, bottom: 20)),
  Device('Mac jendela minimum', Size(400, 640), platform: TargetPlatform.macOS, dpr: 2),
  Device('Mac jendela awal', Size(1280, 820), platform: TargetPlatform.macOS, dpr: 2),
];

Future<void> setDevice(WidgetTester tester, Device device) async {
  final dpr = device.dpr;
  tester.view.devicePixelRatio = dpr;
  tester.view.physicalSize = device.size * dpr;
  final p = device.padding;
  final padding = FakeViewPadding(left: p.left * dpr, top: p.top * dpr, right: p.right * dpr, bottom: p.bottom * dpr);
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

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
