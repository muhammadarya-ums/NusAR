import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/game/game_shell.dart';
import 'package:nusar/game/mechanics.dart';
import 'package:nusar/game/round_api.dart';

import 'helpers.dart';

final Finder _roundHost = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RoundHost');
final Finder _resultScreen = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ResultScreen');

bool _visible(Finder f) => f.evaluate().isNotEmpty;

/// Ketuk & seret acak di dalam area ronde untuk memastikan tidak ada crash /
/// overflow pada interaksi apa pun (jawaban benar maupun salah).
Future<void> _poke(WidgetTester tester, Random random) async {
  for (var i = 0; i < 10; i++) {
    if (!_visible(_roundHost) || _visible(_resultScreen)) return;
    final targets = find
        .descendant(of: _roundHost, matching: find.byWidgetPredicate((w) => w is GestureDetector || w is Listener))
        .hitTestable()
        .evaluate()
        .toList();
    if (targets.isEmpty) break;
    final element = targets[random.nextInt(targets.length)];
    final box = element.renderObject as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) continue;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    await tester.tapAt(center);
    await settle(tester, const Duration(milliseconds: 450));
  }

  // Seret benda ke area tujuan (mekanik drag & drop sungguhan).
  for (var i = 0; i < 3; i++) {
    if (!_visible(_roundHost) || _visible(_resultScreen)) return;
    final items = find.descendant(of: _roundHost, matching: find.byType(DragItem)).hitTestable();
    final zones = find.descendant(of: _roundHost, matching: find.byType(DropZone)).hitTestable();
    if (!_visible(items) || !_visible(zones)) return;
    final from = tester.getCenter(items.at(random.nextInt(items.evaluate().length)));
    final to = tester.getCenter(zones.at(random.nextInt(zones.evaluate().length)));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    for (var s = 1; s <= 8; s++) {
      await gesture.moveTo(Offset.lerp(from, to, s / 8)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester, const Duration(milliseconds: 600));
  }
}

/// Mainkan satu level dari layar mulai sampai layar hasil.
Future<void> _playThrough(WidgetTester tester, LevelDef level, {required int seed}) async {
  final random = Random(seed);
  await pumpApp(tester, level.route);
  expect(find.text('MAINKAN'), findsOneWidget, reason: '${level.id}: layar mulai');
  await tapVisible(tester, find.text('MAINKAN'));
  expect(_visible(_roundHost), isTrue, reason: '${level.id}: ronde pertama tampil');

  final core = tester.state(find.byType(GameShell)) as GameCore;
  for (var guard = 0; guard < 12 && !_visible(_resultScreen); guard++) {
    await _poke(tester, random);
    if (_visible(_resultScreen)) break;
    core.complete();
    // Banner ronde + ucapan "hebat" (narasi tiruan) + jeda 1,5 detik.
    await settle(tester, const Duration(seconds: 9));
  }
  expect(_visible(_resultScreen), isTrue, reason: '${level.id}: layar hasil');
  final record = AppStore.instance.profile.levels[level.id];
  expect(record, isNotNull);
  expect(record!.completions, greaterThanOrEqualTo(1));
  expect(record.bestStars, inInclusiveRange(1, 3));
  await settle(tester, const Duration(seconds: 3));
}

void main() {
  setUp(setUpTestEnvironment);

  for (final entry in screens.entries) {
    group('main sampai selesai @ ${entry.key}', () {
      for (final (i, level) in levels.indexed) {
        testWidgets('${level.id} ${level.game}', (tester) async {
          await setScreen(tester, entry.value);
          await _playThrough(tester, level, seed: i * 31 + entry.key.length);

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
        await _playThrough(tester, level, seed: 500 + i);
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
    expect(_visible(_roundHost), isTrue);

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
    expect(_visible(_resultScreen), isTrue);
    // 3 kesalahan + 1 bantuan otomatis → 2 bintang.
    expect(AppStore.instance.profile.levels['u1-l1']!.lastStars, 2);
    await tearDownApp(tester);
  });
}
