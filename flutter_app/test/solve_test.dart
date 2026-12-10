import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/store.dart';
import 'package:nusar/game/mechanics.dart';
import 'package:nusar/game/widgets.dart';

import 'helpers.dart';

final Finder _roundHost = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RoundHost');
final Finder _resultScreen = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ResultScreen');
final Finder _roundDone = find.textContaining('selesai!');

bool _visible(Finder f) => f.evaluate().isNotEmpty;

/// Benda yang sedang bersinar sebagai bantuan (muncul setelah 2x salah).
final Finder _hinted = find.descendant(
  of: _roundHost,
  matching: find.byWidgetPredicate(
    (w) =>
        (w is HintGlow && w.active) ||
        (w is GButton && w.glow && w.onPressed != null) ||
        (w is GCard && w.hint) ||
        (w is DragItem && w.hint) ||
        (w is DropZone && w.hint),
  ),
);

/// Menyelesaikan level HANYA dengan ketukan seperti anak yang mencoba-coba
/// (tanpa memanggil `complete()`): kadang acak, kadang mengikuti benda yang
/// bersinar (bantuan). Membuktikan setiap ronde benar-benar bisa diselesaikan
/// dan bantuan otomatis tidak membuat permainan macet.
void main() {
  setUp(setUpTestEnvironment);

  // Android (ponsel) dan iPhone terkecil (iPhone SE gen-1, 320 pt, mode iOS).
  for (final device in [null, iPhoneSE]) {
  for (final (index, level) in levels.indexed) {
    testWidgets('selesaikan ${level.id} ${level.game} hanya dengan ketukan @ ${device ?? 'Android hp'}', (tester) async {
      if (device != null) {
        await setDevice(tester, device);
      } else {
        await setScreen(tester, phone);
      }
      final random = Random(1000 + index);
      await pumpApp(tester, level.route);
      await tapVisible(tester, find.text('MAINKAN'));

      var rounds = 0;
      var taps = 0;
      var roundTaps = 0;
      while (!_visible(_resultScreen)) {
        expect(roundTaps, lessThan(600), reason: '${level.id}: ronde ${rounds + 1} tidak terselesaikan dengan $roundTaps ketukan');
        if (_visible(_roundDone)) {
          rounds++;
          roundTaps = 0;
          // Tunggu perayaan ronde selesai lalu ronde berikutnya / hasil.
          for (var i = 0; i < 60 && _visible(_roundDone); i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
          continue;
        }
        final hinted = _hinted.evaluate().toList();
        final targets = hinted.isNotEmpty && random.nextDouble() < 0.7
            ? hinted
            : find
                .descendant(of: _roundHost, matching: find.byWidgetPredicate((w) => w is GestureDetector || w is Listener))
                .hitTestable()
                .evaluate()
                .toList();
        if (targets.isEmpty) {
          await tester.pump(const Duration(milliseconds: 300));
          roundTaps++;
          continue;
        }
        final box = targets[random.nextInt(targets.length)].renderObject as RenderBox?;
        if (box != null && box.attached && box.hasSize) {
          await tester.tapAt(box.localToGlobal(box.size.center(Offset.zero)));
          taps++;
          roundTaps++;
        }
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      expect(rounds, greaterThanOrEqualTo(3), reason: '${level.id}: harus melewati semua ronde');
      final record = AppStore.instance.profile.levels[level.id]!;
      expect(record.completions, 1);
      // ignore: avoid_print
      print('${level.id} @ ${device ?? 'Android hp'}: $taps ketukan, ${record.lastStars} bintang, ${record.lastMistakes} salah, ${record.lastHints} bantuan');
      await tearDownApp(tester);
    }, variant: TargetPlatformVariant.only(device?.platform ?? TargetPlatform.android));
  }
  }
}
