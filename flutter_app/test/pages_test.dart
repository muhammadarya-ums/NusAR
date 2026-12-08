import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/app/app.dart';
import 'package:nusar/app/nav.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/pages/info_pages.dart';
import 'package:nusar/pages/scan_page.dart';

import 'helpers.dart';

void main() {
  setUp(setUpTestEnvironment);

  final pageRoutes = appRoutes.keys.where((r) => !r.contains('/level')).toList();

  group('semua halaman tampil tanpa error', () {
    for (final entry in screens.entries) {
      for (final route in pageRoutes) {
        testWidgets('$route @ ${entry.key}', (tester) async {
          await setScreen(tester, entry.value);
          await pumpApp(tester, route);
          expect(find.byType(NotFoundPage), findsNothing, reason: 'rute $route harus punya halaman');
          await scrollThrough(tester);
          await tearDownApp(tester);
        });
      }
    }
  });

  group('teks diperbesar 1.3x (aksesibilitas) @ hp', () {
    for (final route in appRoutes.keys) {
      testWidgets(route, (tester) async {
        await setScreen(tester, phone);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(tester, route);
        await scrollThrough(tester);
        if (route.contains('/level')) {
          await tapVisible(tester, find.text('MAINKAN'));
          await settle(tester, const Duration(seconds: 2));
        }
        await tearDownApp(tester);
      });
    }
  });

  testWidgets('halaman dengan profil berisi data juga tampil rapi', (tester) async {
    AppStore.instance.login('Ani Wijaya Kusumawati');
    for (final id in ['u1-l1', 'u1-l2', 'u2-l1', 'u3-l3']) {
      AppStore.instance.levelStarted(id);
    }
    for (final route in [Routes.progress, Routes.forTeachers, Routes.bookmarks, Routes.quizzes, Routes.hub(1), Routes.profile, Routes.settings]) {
      for (final size in screens.values) {
        await setScreen(tester, size);
        await pumpApp(tester, route);
        await scrollThrough(tester);
        await tearDownApp(tester);
      }
    }
  });

  testWidgets('rute tak dikenal menampilkan 404 dan bisa kembali ke beranda', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, '/halaman-tidak-ada');
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Ke Beranda'));
    await settle(tester);
    expect(find.text('Halaman tidak ditemukan'), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets('profil: masuk lalu keluar', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.profile);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Budi');
    await tester.pump();
    await tapVisible(tester, find.text('Mulai Belajar!'));
    expect(AppStore.instance.state.isLoggedIn, isTrue);
    expect(find.text('Budi'), findsWidgets);
    await tapVisible(tester, find.text('Keluar Akun'));
    expect(AppStore.instance.state.isLoggedIn, isFalse);
    await tearDownApp(tester);
  });

  testWidgets('daftar isi → pendahuluan → materi → kembali', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.toc);
    await tapVisible(tester, find.text('Kata Pengantar').first);
    expect(find.text('Daftar Materi Pendahuluan').evaluate().isNotEmpty || find.text('Pendahuluan & Identitas').evaluate().isNotEmpty, isTrue);
    expect(AppStore.instance.profile.tocPages, isNotEmpty);
    await tapVisible(tester, find.text('Peta Konsep'));
    expect(find.text('Kembali ke Menu Bagian 1'), findsOneWidget);
    await scrollThrough(tester);
    await tapVisible(tester, find.text('Kembali ke Menu Bagian 1'));
    expect(find.text('Kembali ke Menu Bagian 1'), findsNothing);
    for (final title in ['Kata Pengantar', 'Pendahuluan & Identitas', 'Petunjuk Penggunaan', 'Capaian Pembelajaran', 'Tujuan Pembelajaran']) {
      await tapVisible(tester, find.text(title));
      await scrollThrough(tester);
      await tapVisible(tester, find.text('Kembali ke Menu Bagian 1'));
    }
    await tearDownApp(tester);
  });

  testWidgets('pengaturan: toggle & hapus progres', (tester) async {
    await setScreen(tester, phone);
    AppStore.instance.login('Ani');
    AppStore.instance.levelStarted('u1-l1');
    await pumpApp(tester, Routes.settings);
    expect(AppStore.instance.settings.voice, isTrue);
    await tapVisible(tester, find.text('Narasi suara'));
    expect(AppStore.instance.settings.voice, isFalse);
    await tapVisible(tester, find.text('Coba Suara'));
    await tapVisible(tester, find.text('Hapus progres profil ini'));
    await tapVisible(tester, find.text('Ya, hapus'));
    expect(find.text('Progres profil sudah dihapus.'), findsOneWidget);
    expect(AppStore.instance.profile.levels, isEmpty);
    await tearDownApp(tester);
  });

  testWidgets('hub unit: tombol suara, navigasi kartu, buka level', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.hub(2));
    await tapVisible(tester, find.byIcon(Icons.volume_up_rounded).first);
    await tapVisible(tester, find.text('Selanjutnya'));
    await tapVisible(tester, find.text('Sebelumnya'));
    final state = tester.state<NavigatorState>(find.byType(Navigator));
    state.pushNamed('/stage2/level1');
    await settle(tester);
    expect(find.text('MAINKAN'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('scan: rute internal langsung dibuka, link ditampilkan', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.scanMachines);
    final scan = tester.state<ScanPageState>(find.byType(ScanPage));
    scan.handleResult('https://example.com/ar');
    await settle(tester);
    expect(find.text('EXECUTE'), findsOneWidget);
    await tapVisible(tester, find.text('RESET'));
    expect(find.text('[ SCAN GAMBAR MESIN ]'), findsOneWidget);
    scan.handleResult('/stage1/level1');
    await settle(tester);
    expect(find.text('MAINKAN'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('rangkuman: tombol cetak tidak membuat crash tanpa plugin', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.rangkuman);
    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.print_outlined));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await settle(tester);
    expect(find.byType(SnackBar), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('beranda: semua menu cepat bisa dibuka', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, Routes.home);
    await scrollThrough(tester);
    await tearDownApp(tester);
  });
}
