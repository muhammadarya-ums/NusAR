import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/game/game_shell.dart';
import 'package:nusar/game/mechanics.dart';
import 'package:nusar/game/round_api.dart';

import 'helpers.dart';

final Finder roundHost = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RoundHost');
final Finder resultScreen = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ResultScreen');

bool isVisible(Finder f) => f.evaluate().isNotEmpty;

/// Ketuk & seret acak di dalam area ronde untuk memastikan tidak ada crash /
/// overflow pada interaksi apa pun (jawaban benar maupun salah).
Future<void> poke(WidgetTester tester, Random random) async {
  for (var i = 0; i < 10; i++) {
    if (!isVisible(roundHost) || isVisible(resultScreen)) return;
    final targets = find
        .descendant(of: roundHost, matching: find.byWidgetPredicate((w) => w is GestureDetector || w is Listener))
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
    if (!isVisible(roundHost) || isVisible(resultScreen)) return;
    final items = find.descendant(of: roundHost, matching: find.byType(DragItem)).hitTestable();
    final zones = find.descendant(of: roundHost, matching: find.byType(DropZone)).hitTestable();
    if (!isVisible(items) || !isVisible(zones)) return;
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
Future<void> playThrough(WidgetTester tester, LevelDef level, {required int seed}) async {
  final random = Random(seed);
  await pumpApp(tester, level.route);
  expect(find.text('MAINKAN'), findsOneWidget, reason: '${level.id}: layar mulai');
  await tapVisible(tester, find.text('MAINKAN'));
  expect(isVisible(roundHost), isTrue, reason: '${level.id}: ronde pertama tampil');

  final core = tester.state(find.byType(GameShell)) as GameCore;
  for (var guard = 0; guard < 12 && !isVisible(resultScreen); guard++) {
    await poke(tester, random);
    if (isVisible(resultScreen)) break;
    core.complete();
    // Banner ronde + ucapan "hebat" (narasi tiruan) + jeda 1,5 detik.
    await settle(tester, const Duration(seconds: 9));
  }
  expect(isVisible(resultScreen), isTrue, reason: '${level.id}: layar hasil');
  final record = AppStore.instance.profile.levels[level.id];
  expect(record, isNotNull);
  expect(record!.completions, greaterThanOrEqualTo(1));
  expect(record.bestStars, inInclusiveRange(1, 3));
  await settle(tester, const Duration(seconds: 3));
}
