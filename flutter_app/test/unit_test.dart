import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart' show RouteSettings;
import 'package:flutter_test/flutter_test.dart';
import 'package:nusar/app/app.dart';
import 'package:nusar/app/nav.dart';
import 'package:nusar/core/catalog.dart';
import 'package:nusar/core/scan_logic.dart';
import 'package:nusar/core/scoring.dart';
import 'package:nusar/core/store_core.dart';
import 'package:nusar/pages/info_pages.dart' show formatDuration;
import 'package:nusar/services/rubric_print.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('scoring', () {
    test('computeStars mengikuti aturan web', () {
      expect(computeStars(mistakes: 0, hints: 0), 3);
      expect(computeStars(mistakes: 1, hints: 0), 3);
      expect(computeStars(mistakes: 2, hints: 0), 2);
      expect(computeStars(mistakes: 4, hints: 1), 2);
      expect(computeStars(mistakes: 5, hints: 0), 1);
      expect(computeStars(mistakes: 0, hints: 2), 1);
    });

    test('rubricFromStars', () {
      expect(rubricFromStars(null), 0);
      expect(rubricFromStars(0), 0);
      expect(rubricFromStars(1), 1);
      expect(rubricFromStars(2), 2);
      expect(rubricFromStars(3), 3);
      expect(rubricLabels[3], 'Mandiri');
    });

    test('numberChoices selalu memuat jawaban dan unik', () {
      final r = Random(7);
      for (var i = 0; i < 500; i++) {
        final answer = r.nextInt(16);
        final choices = numberChoices(answer, 3, min: 0, max: 15, random: r);
        expect(choices, contains(answer));
        expect(choices.toSet().length, choices.length);
        expect(choices.every((c) => c >= 0 && c <= 15), isTrue);
      }
    });

    test('shuffled tidak mengubah isi', () {
      final list = List.generate(20, (i) => i);
      expect(shuffled(list, Random(1))..sort(), list);
    });
  });

  group('store_core', () {
    const now = 1760000000000;

    test('login membuat profil baru dan logout kembali ke tamu', () {
      var s = AppState.initial();
      s = login(s, '  Budi   Santoso ', now);
      expect(s.activeProfile, 'budi santoso');
      expect(s.active.name, 'Budi Santoso');
      s = logout(s);
      expect(s.activeProfile, isNull);
      expect(s.active.name, 'Tamu');
    });

    test('rekam level menyimpan bintang terbaik dan riwayat', () {
      var s = login(AppState.initial(), 'Ani', now);
      s = recordLevelStart(s, 'u1-l1', now);
      s = recordLevelComplete(s, 'u1-l1', const CompletionInput(stars: 2, mistakes: 3, hints: 0, durationMs: 60000), 'U1 L1 — 2 bintang', now + 1);
      s = recordLevelStart(s, 'u1-l1', now + 2);
      s = recordLevelComplete(s, 'u1-l1', const CompletionInput(stars: 1, mistakes: 6, hints: 1, durationMs: 90000), 'U1 L1 — 1 bintang', now + 3);
      final r = s.active.levels['u1-l1']!;
      expect(r.attempts, 2);
      expect(r.completions, 2);
      expect(r.bestStars, 2);
      expect(r.lastStars, 1);
      expect(r.bestTimeMs, 60000);
      expect(r.lastMistakes, 6);
      expect(s.active.history, isNotEmpty);
      expect(completedCount(s.active, ['u1-l1', 'u1-l2']), 1);
    });

    test('reset profil menghapus progres', () {
      var s = login(AppState.initial(), 'Ani', now);
      s = recordLevelComplete(s, 'u1-l1', const CompletionInput(stars: 3, mistakes: 0, hints: 0, durationMs: 1000), 'x', now);
      s = resetActiveProfile(s, now);
      expect(s.active.levels, isEmpty);
      expect(s.active.name, 'Ani');
    });

    test('state tersimpan bisa dibaca ulang (round-trip JSON)', () {
      var s = login(AppState.initial(), 'Citra', now);
      s = recordLevelComplete(s, 'u2-l3', const CompletionInput(stars: 3, mistakes: 1, hints: 0, durationMs: 4200), 'x', now);
      s = markTocPages(s, [1, 2, 3]);
      s = updateSettings(s, const Settings(voice: false, slowSpeech: true));
      final back = sanitizeState(jsonDecode(jsonEncode(s.toJson())));
      expect(back.activeProfile, s.activeProfile);
      expect(back.active.levels['u2-l3']!.bestStars, 3);
      expect(back.active.tocPages, containsAll([1, 2, 3]));
      expect(back.settings, s.settings);
    });

    test('data rusak tidak membuat aplikasi crash', () {
      for (final raw in <Object?>[null, 42, 'x', [], {'profiles': 'rusak'}, {'activeProfile': 'hilang', 'profiles': {}}, {'settings': {'voice': 'ya'}}]) {
        final s = sanitizeState(raw);
        expect(s.profiles.containsKey(guestKey), isTrue);
        expect(s.active, isNotNull);
      }
    });

    test('formatHistoryTime', () {
      expect(formatHistoryTime(null, now), '');
      expect(formatHistoryTime(now, now), isNotEmpty);
    });
  });

  group('scan', () {
    test('rute internal', () {
      expect(isInternalRoute('/stage1/level1'), isTrue);
      expect(isInternalRoute('/toc'), isTrue);
      expect(isInternalRoute('//evil.com'), isFalse);
      expect(isInternalRoute('https://example.com'), isFalse);
      expect(isInternalRoute('/stage1/level1?x=1'), isFalse);
      expect(isInternalRoute('javascript:alert(1)'), isFalse);
    });

    test('tautan web', () {
      expect(isWebLink('https://example.com/a'), isTrue);
      expect(isWebLink('http://example.com'), isTrue);
      expect(isWebLink('ftp://example.com'), isFalse);
      expect(isWebLink('halo dunia'), isFalse);
      expect(isWebLink('https://'), isFalse);
    });
  });

  group('routing', () {
    test('semua level di katalog punya halaman', () {
      for (final level in levels) {
        expect(appRoutes.containsKey(level.route), isTrue, reason: level.route);
      }
      for (final unit in units) {
        expect(appRoutes.containsKey(Routes.hub(unit.number)), isTrue);
      }
    });

    test('normalizeRoute', () {
      expect(normalizeRoute('/toc/'), '/toc');
      expect(normalizeRoute('/TOC'), '/toc');
      expect(normalizeRoute(''), '/');
      expect(normalizeRoute(null), '/');
      expect(normalizeRoute('/stage1/level1?from=qr'), '/stage1/level1');
    });

    test('rute tak dikenal tetap menghasilkan halaman (404)', () {
      final route = generateRoute(const RouteSettings(name: '/tidak-ada'));
      expect(route, isNotNull);
    });
  });

  test('formatDuration', () {
    expect(formatDuration(null), '–');
    expect(formatDuration(42000), '42 dtk');
    expect(formatDuration(125000), '2 mnt 5 dtk');
  });

  test('PDF lembar observasi terbentuk', () async {
    final bytes = await RubricPrinter.buildPdf();
    expect(bytes.length, greaterThan(1000));
    expect(utf8.decode(bytes.sublist(0, 4), allowMalformed: true), '%PDF');
  });
}
