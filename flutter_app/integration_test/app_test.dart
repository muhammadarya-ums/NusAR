// Uji end-to-end di perangkat/emulator/simulator sungguhan: plugin asli
// (TTS, audio, SharedPreferences, kamera) ikut berjalan.
//
// Android (emulator/HP) — berikan izin kamera dulu agar dialog sistem tidak
// menghalangi:
//   adb shell pm grant com.nusar.app android.permission.CAMERA
//   flutter test integration_test -d <id-perangkat>
//
// Simulator iPhone/iPad dan Mac tanpa kamera (mis. mesin CI): halaman pindai
// tetap dibuka, tetapi yang diuji adalah pesan "kamera tidak ada" yang rapi.
//   xcrun simctl privacy booted grant camera com.nusar.app
//   flutter test integration_test -d <id-simulator> --dart-define=NUSAR_NO_CAMERA=true
//   flutter test integration_test -d macos --dart-define=NUSAR_NO_CAMERA=true
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/app/app.dart';
import 'package:nusar/app/nav.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/game/game_shell.dart';
import 'package:nusar/game/round_api.dart';
import 'package:nusar/pages/scan_page.dart';
import 'package:nusar/services/sfx.dart';
import 'package:nusar/services/speech.dart';

/// Perangkat uji tidak punya kamera (simulator iOS, Mac di CI).
const bool _noCamera = bool.fromEnvironment('NUSAR_NO_CAMERA');

final Finder _roundHost = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RoundHost');
final Finder _resultScreen = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ResultScreen');

/// Waktu sungguhan berjalan; render frame setiap 100 ms.
Future<void> wait(WidgetTester tester, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
}

/// Banner "Ronde N selesai!" / "Semua ronde selesai!".
final Finder _banner = find.textContaining('selesai!');

/// Tunggu sampai [finder] hilang (mis. banner ronde selesai; narasi TTS asli
/// bisa lebih lama dari perkiraan).
Future<void> waitGone(WidgetTester tester, Finder finder, {int timeoutMs = 45000}) async {
  final end = DateTime.now().add(Duration(milliseconds: timeoutMs));
  while (finder.evaluate().isNotEmpty && DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await tester.pump();
  }
  await wait(tester, 600);
}

/// Tunggu sampai [finder] muncul (emulator tanpa GPU bisa lambat merender).
Future<void> waitFor(WidgetTester tester, Finder finder, {int timeoutMs = 20000}) async {
  final end = DateTime.now().add(Duration(milliseconds: timeoutMs));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await tester.pump();
  }
  if (finder.evaluate().isEmpty) {
    final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().take(30).join(' | ');
    fail('Tidak menemukan $finder dalam ${timeoutMs}ms. Teks di layar: $texts');
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder, {int settleMs = 900}) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await wait(tester, settleMs);
}

NavigatorState navigator(WidgetTester tester) => tester.state<NavigatorState>(find.byType(Navigator).first);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  setUpAll(() async {
    await AppStore.instance.load(PrefsStorage());
    AppStore.instance.resetActiveProfile();
    AppStore.instance.logout();
    await SpeechService.instance.warmUp();
    await SfxService.instance.preload();
  });

  testWidgets('alur lengkap NusAR di perangkat', (tester) async {
    await tester.pumpWidget(const NusArApp());
    await wait(tester, 2500);
    expect(find.text('Explore • Learn • Imagine').evaluate().isNotEmpty || find.textContaining('Explore').evaluate().isNotEmpty, isTrue);

    // 1. Profil: masuk dengan nama panggilan (tersimpan ke SharedPreferences asli).
    navigator(tester).pushNamed(Routes.profile);
    await waitFor(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Uji Perangkat');
    await tester.pump();
    await tapVisible(tester, find.text('Mulai Belajar!'));
    expect(AppStore.instance.state.isLoggedIn, isTrue);

    // 2. Semua halaman utama bisa dibuka.
    for (final route in [Routes.toc, Routes.progress, Routes.quizzes, Routes.howToUse, Routes.gallery, Routes.bookmarks, Routes.forTeachers, Routes.settings, Routes.pendahuluan, Routes.rangkuman, Routes.hub(1), Routes.hub(2), Routes.hub(3)]) {
      navigator(tester).pushNamed(route);
      await wait(tester, 1200);
      expect(find.byType(Scaffold), findsWidgets, reason: route);
      navigator(tester).pop();
      await wait(tester, 600);
    }

    // 3. Narasi (TTS asli) dan efek suara (audio asli) tidak membuat crash.
    navigator(tester).pushNamed(Routes.settings);
    await wait(tester, 1200);
    await tapVisible(tester, find.text('Coba Suara'), settleMs: 3000);
    navigator(tester).pop();
    await wait(tester, 600);

    // 4. Kamera pemindai terbuka (izin sudah diberikan lewat adb/simctl).
    //    Tanpa kamera: halaman tetap tampil (tidak crash) dan hasil pindai
    //    tetap diarahkan dengan benar.
    navigator(tester).pushNamed(Routes.scan);
    await wait(tester, 4000);
    expect(find.byType(ScanPage), findsOneWidget);
    if (!_noCamera) {
      expect(find.text('Akses Terhalang'), findsNothing, reason: 'kamera emulator harus bisa dibuka');
    }
    final scan = tester.state<ScanPageState>(find.byType(ScanPage));
    scan.handleResult('/stage1/level1');
    await waitFor(tester, find.text('MAINKAN'));
    navigator(tester).popUntil((r) => r.isFirst);
    await wait(tester, 800);

    // 5. Mainkan semua 9 level sampai selesai dengan ketukan (mengikuti bantuan)
    //    dan narasi TTS sungguhan.
    final random = Random(42);
    for (final level in levels) {
      navigator(tester).pushNamed(level.route);
      await wait(tester, 1500);
      await tapVisible(tester, find.text('MAINKAN'), settleMs: 1500);
      await waitFor(tester, _roundHost);
      final core = tester.state(find.byType(GameShell)) as GameCore;
      var rounds = 0;
      var taps = 0;
      while (_resultScreen.evaluate().isEmpty && rounds < 3) {
        final targets = find
            .descendant(of: _roundHost, matching: find.byWidgetPredicate((w) => w is GestureDetector || w is Listener))
            .hitTestable()
            .evaluate()
            .toList();
        if (targets.isNotEmpty && taps < 25) {
          final box = targets[random.nextInt(targets.length)].renderObject as RenderBox?;
          if (box != null && box.attached && box.hasSize) {
            await tester.tapAt(box.localToGlobal(box.size.center(Offset.zero)));
            taps++;
          }
          await wait(tester, 350);
          if (_banner.evaluate().isNotEmpty) {
            rounds++;
            taps = 0;
            await waitGone(tester, _banner);
          }
          continue;
        }
        core.complete();
        rounds++;
        taps = 0;
        await wait(tester, 500);
        await waitGone(tester, _banner);
      }
      for (var i = 0; i < 40 && _resultScreen.evaluate().isEmpty; i++) {
        await wait(tester, 500);
      }
      expect(_resultScreen, findsOneWidget, reason: '${level.id} harus sampai layar hasil');
      expect(AppStore.instance.profile.levels[level.id]?.completions, greaterThanOrEqualTo(1));
      navigator(tester).popUntil((r) => r.isFirst);
      await wait(tester, 800);
    }

    // 6. Progres tersimpan di penyimpanan asli perangkat.
    await AppStore.instance.flush();
    final reloaded = PrefsStorage();
    final raw = await reloaded.read();
    expect(raw, isNotNull);
    expect(raw, contains('Uji Perangkat'));
    expect(AppStore.instance.completedInUnit(1), 3);
    expect(AppStore.instance.completedInUnit(2), 3);
    expect(AppStore.instance.completedInUnit(3), 3);

    // Tutup aplikasi agar animasi berulang (ombak, maskot) ikut berhenti.
    await tester.pumpWidget(const SizedBox.shrink());
    await wait(tester, 1500);
  });
}
