import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/game/game_shell.dart';
import 'package:nusar/game/round_api.dart';

import 'game_helpers.dart';
import 'helpers.dart';

void main() {
  setUp(setUpTestEnvironment);

  for (final entry in screens.entries) {
    group('main sampai selesai @ ${entry.key}', () {
      for (final (i, level) in levels.indexed) {
        testWidgets('${level.id} ${level.game}', (tester) async {
          await setScreen(tester, entry.value);
          await playThrough(tester, level, seed: i * 31 + entry.key.length);

          // Tombol lanjut: ke level berikutnya, atau kembali ke halaman unit.
          final next = nextLevelInUnit(level.id);
          await tapVisible(tester, find.text(next != null ? 'Lanjut ke Level ${next.number}' : 'Selesai Unit'));
          await settle(tester, const Duration(seconds: 2));
          if (next != null) {
            expect(find.text('MAINKAN'), findsOneWidget, reason: 'harus pindah ke ${next.id}');
          } else {
            expect(find.byType(GameShell), findsNothing, reason: 'harus kembali ke halaman unit');
          }
          await tearDownApp(tester);
        });
      }
    });
  }

  group('main sampai selesai, teks 1.3x @ hp', () {
    for (final (i, level) in levels.indexed) {
      testWidgets('${level.id} ${level.game}', (tester) async {
        await setScreen(tester, phone);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await playThrough(tester, level, seed: 500 + i);
        await tearDownApp(tester);
      });
    }
  });

  testWidgets('jeda, tombol kembali Android, ulangi & keluar', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, '/stage3/level3');
    await tapVisible(tester, find.text('MAINKAN'));

    // Tombol back Android saat bermain membuka menu jeda, bukan keluar.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Lanjutkan'), findsOneWidget);
    await tapVisible(tester, find.text('Narasi On'));
    expect(AppStore.instance.settings.voice, isFalse);
    await tapVisible(tester, find.text('Lanjutkan'));
    expect(find.text('Lanjutkan'), findsNothing);

    await tapVisible(tester, find.bySemanticsLabel('Jeda permainan').evaluate().isNotEmpty ? find.bySemanticsLabel('Jeda permainan') : find.byIcon(Icons.pause_rounded));
    await tapVisible(tester, find.text('Ulangi Level'));
    expect(find.text('Lanjutkan'), findsNothing);
    expect(isVisible(roundHost), isTrue);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await tapVisible(tester, find.text('Keluar ke Menu'));
    await settle(tester, const Duration(seconds: 2));
    expect(find.byType(GameShell), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets('bantuan muncul setelah dua kesalahan dan bintang berkurang', (tester) async {
    await setScreen(tester, phone);
    await pumpApp(tester, '/stage1/level1');
    await tapVisible(tester, find.text('MAINKAN'));
    final core = tester.state(find.byType(GameShell)) as GameCore;
    core.mistake();
    await settle(tester);
    core.mistake();
    await settle(tester);
    core.mistake();
    await settle(tester);
    for (var r = 0; r < 3; r++) {
      core.complete();
      await settle(tester, const Duration(seconds: 9));
    }
    expect(isVisible(resultScreen), isTrue);
    // 3 kesalahan + 1 bantuan otomatis → 2 bintang.
    expect(AppStore.instance.profile.levels['u1-l1']!.lastStars, 2);
    await tearDownApp(tester);
  });
}
