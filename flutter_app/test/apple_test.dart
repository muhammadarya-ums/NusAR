// Uji tampilan & permainan dalam mode iOS/iPadOS/macOS: tipografi San
// Francisco, transisi & gestur iOS, area aman (poni, Dynamic Island,
// indikator Home), ukuran iPhone terkecil sampai iPad Pro dan jendela Mac.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/app/app.dart';
import 'package:nusar/app/nav.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/game/game_shell.dart';
import 'package:nusar/pages/info_pages.dart';
import 'package:nusar/pages/settings_page.dart';

import 'game_helpers.dart';
import 'helpers.dart';

TargetPlatformVariant _on(TargetPlatform platform) => TargetPlatformVariant.only(platform);

/// Usap dari tepi kiri layar ke kanan (gestur "kembali" iOS).
Future<void> _edgeSwipe(WidgetTester tester, Device device) async {
  final y = device.size.height / 2;
  final gesture = await tester.startGesture(Offset(device.padding.left + 4, y));
  for (var i = 1; i <= 12; i++) {
    await gesture.moveTo(Offset(device.padding.left + 4 + device.size.width * 0.7 * i / 12, y));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await settle(tester);
}

/// Semua teks & ikon yang terlihat harus berada di dalam area aman: tidak
/// tertutup poni / Dynamic Island (kiri, kanan, atas). Konten yang bisa
/// digulir vertikal boleh lewat di bawah indikator Home (perilaku standar
/// iOS), tetapi elemen tetap (mis. tombol bawah) tidak. Teks yang terpotong
/// oleh area gulir tidak terlihat, jadi diabaikan. Dicek pada posisi awal.
void _expectInsideSafeArea(WidgetTester tester, Device device, String where) {
  final screen = Offset.zero & device.size;
  final p = device.padding;
  final safe = Rect.fromLTRB(p.left, p.top, device.size.width - p.right, device.size.height - p.bottom).inflate(0.5);
  final problems = <String>[];
  for (final element in find.byType(RichText).evaluate()) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) continue;
    var rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size).intersect(screen);
    var inVerticalScroll = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Scrollable) {
        final viewport = ancestor.findRenderObject();
        if (viewport is RenderBox && viewport.hasSize) {
          rect = rect.intersect(MatrixUtils.transformRect(viewport.getTransformTo(null), Offset.zero & viewport.size));
        }
        if (axisDirectionToAxis(widget.axisDirection) == Axis.vertical) inVerticalScroll = true;
      }
      return true;
    });
    if (rect.width <= 0.5 || rect.height <= 0.5) continue;
    final bad = rect.left < safe.left || rect.right > safe.right || rect.top < safe.top || (!inVerticalScroll && rect.bottom > safe.bottom);
    if (bad) {
      final text = (element.widget as RichText).text.toPlainText().replaceAll('\n', ' ');
      problems.add('"${text.length > 40 ? '${text.substring(0, 40)}…' : text}" @ $rect');
    }
  }
  expect(problems, isEmpty, reason: '$where @ $device: di luar area aman $safe');
}

void main() {
  setUp(setUpTestEnvironment);

  final safeAreaDevices = [appleDevices[1], appleDevices[2], appleDevices[3]];
  group('area aman (poni, Dynamic Island, indikator Home)', () {
    for (final device in safeAreaDevices) {
      for (final route in appRoutes.keys) {
        testWidgets('$route @ $device', (tester) async {
          await setDevice(tester, device);
          await pumpApp(tester, route);
          _expectInsideSafeArea(tester, device, route);
          if (route.contains('/level')) {
            await tapVisible(tester, find.text('MAINKAN'));
            await settle(tester, const Duration(seconds: 2));
            _expectInsideSafeArea(tester, device, '$route (bermain)');
          }
          await tearDownApp(tester);
        }, variant: _on(device.platform));
      }
    }
  });

  final pageRoutes = appRoutes.keys.where((r) => !r.contains('/level')).toList();

  for (final device in appleDevices) {
    group('halaman @ $device', () {
      for (final route in pageRoutes) {
        testWidgets(route, (tester) async {
          await setDevice(tester, device);
          await pumpApp(tester, route);
          expect(find.byType(NotFoundPage), findsNothing, reason: 'rute $route harus punya halaman');
          final context = tester.element(find.byType(Scaffold).first);
          expect(Theme.of(context).platform, device.platform);
          await scrollThrough(tester);
          await tearDownApp(tester);
        }, variant: _on(device.platform));
      }
    });

    group('9 game sampai selesai @ $device', () {
      for (final (i, level) in levels.indexed) {
        testWidgets('${level.id} ${level.game}', (tester) async {
          await setDevice(tester, device);
          await playThrough(tester, level, seed: 900 + i * 7 + device.name.length);
          await tearDownApp(tester);
        }, variant: _on(device.platform));
      }
    });
  }

  group('iPhone SE + teks 1.3x (Dynamic Type)', () {
    for (final route in appRoutes.keys) {
      testWidgets(route, (tester) async {
        await setDevice(tester, iPhoneSE);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(tester, route);
        await scrollThrough(tester);
        if (route.contains('/level')) {
          await tapVisible(tester, find.text('MAINKAN'));
          await settle(tester, const Duration(seconds: 2));
        }
        await tearDownApp(tester);
      }, variant: _on(TargetPlatform.iOS));
    }
  });

  testWidgets('iOS: usap dari tepi kiri menutup halaman, tapi tidak keluar dari permainan', (tester) async {
    final device = appleDevices[1];
    await setDevice(tester, device);
    await pumpApp(tester, Routes.home);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);

    navigator.pushNamed(Routes.settings);
    await settle(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    await _edgeSwipe(tester, device);
    expect(find.byType(SettingsPage), findsNothing, reason: 'usap tepi kiri = kembali');

    navigator.pushNamed('/stage1/level1');
    await settle(tester);
    await tapVisible(tester, find.text('MAINKAN'));
    await _edgeSwipe(tester, device);
    expect(find.byType(GameShell), findsOneWidget, reason: 'usap tepi tidak boleh membuang permainan yang sedang berjalan');
    expect(isVisible(roundHost), isTrue);
    await tearDownApp(tester);
  }, variant: _on(TargetPlatform.iOS));

  testWidgets('Mac: kursor berubah jadi tangan di atas tombol & kartu', (tester) async {
    await setDevice(tester, appleDevices.last);
    await pumpApp(tester, Routes.hub(1));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final tracker = RendererBinding.instance.mouseTracker;

    await mouse.moveTo(const Offset(2, 2));
    await tester.pump();
    final idle = tracker.debugDeviceActiveCursor(1);

    // Kartu level di halaman unit.
    await mouse.moveTo(tester.getCenter(find.text(levels.first.title).first));
    await tester.pump();
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);

    // Tombol "MAINKAN" di layar mulai permainan.
    await mouse.moveTo(const Offset(2, 2));
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/stage1/level1');
    await settle(tester);
    await mouse.moveTo(tester.getCenter(find.text('MAINKAN')));
    await tester.pump();
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);
    expect(idle, isNot(SystemMouseCursors.click));
    await tearDownApp(tester);
  }, variant: _on(TargetPlatform.macOS));

  testWidgets('Mac: pilihan "Getar" disembunyikan, iPhone tetap ada', (tester) async {
    await setDevice(tester, appleDevices.last);
    await pumpApp(tester, Routes.settings);
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    expect(find.text('Getar'), isMac ? findsNothing : findsOneWidget);
    expect(find.text('Efek suara'), findsOneWidget);
    expect(find.text('Narasi suara'), findsOneWidget);
    await tearDownApp(tester);
  }, variant: TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.iOS}));
}
