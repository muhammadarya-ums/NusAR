/// Logika penilaian murni (tanpa dependensi Flutter) agar mudah diuji.
///
/// Prinsip E-Modul: umpan balik selalu positif. Menyelesaikan level selalu
/// mendapat minimal 1 bintang; jumlah bintang mencerminkan tingkat bantuan.
library;

import 'dart:math';

/// 1–3 bintang berdasarkan jumlah kesalahan & bantuan.
int computeStars({required int mistakes, required int hints}) {
  if (hints == 0 && mistakes <= 1) return 3;
  if (hints <= 1 && mistakes <= 4) return 2;
  return 1;
}

/// Skala Lembar Observasi: 0 Belum bisa · 1 Bantuan penuh · 2 Bantuan sebagian · 3 Mandiri.
int rubricFromStars(int? stars) {
  if (stars == null || stars < 1) return 0;
  if (stars >= 3) return 3;
  return stars == 2 ? 2 : 1;
}

const Map<int, String> rubricLabels = {
  0: 'Belum bisa',
  1: 'Bantuan penuh',
  2: 'Bantuan sebagian',
  3: 'Mandiri',
};

String praiseFor(int stars) {
  if (stars == 3) return 'Luar biasa! Kamu hebat sekali!';
  if (stars == 2) return 'Hebat! Kamu berhasil!';
  return 'Bagus! Kamu sudah menyelesaikannya!';
}

/// Ambang kesalahan dalam satu ronde sebelum bantuan (hint) muncul.
const int hintAfterMistakes = 2;

final Random _random = Random();

/// Acak urutan (Fisher–Yates) tanpa mengubah list asli.
List<T> shuffled<T>(Iterable<T> items, [Random? random]) {
  final r = random ?? _random;
  final copy = items.toList();
  for (var i = copy.length - 1; i > 0; i--) {
    final j = r.nextInt(i + 1);
    final tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

int randInt(int min, int max, [Random? random]) => min + (random ?? _random).nextInt(max - min + 1);

double randDouble([Random? random]) => (random ?? _random).nextDouble();

T pickOne<T>(List<T> list, [Random? random]) => list[(random ?? _random).nextInt(list.length)];

/// Pilihan jawaban angka: jawaban benar + pengecoh berbeda dalam [min, max],
/// diurutkan naik agar mudah dibaca anak.
List<int> numberChoices(int answer, int count, {int min = 0, int max = 20, int spread = 2, Random? random}) {
  final set = <int>{answer};
  final candidates = <int>[];
  for (var d = 1; d <= (spread > count ? spread : count); d++) {
    candidates
      ..add(answer - d)
      ..add(answer + d);
  }
  for (final c in shuffled(candidates, random)) {
    if (set.length >= count) break;
    if (c >= min && c <= max) set.add(c);
  }
  var filler = min;
  while (set.length < count && filler <= max) {
    set.add(filler++);
  }
  return set.toList()..sort();
}

/// Perkiraan waktu ucap (ms), dipakai saat narasi dimatikan / TTS tidak ada.
int estimateSpeechMs(String text, [double rate = 1]) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final ms = (words * 430 / (rate < 0.5 ? 0.5 : rate)).round();
  return ms < 900 ? 900 : ms;
}

const List<String> _words = [
  'nol', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'delapan', 'sembilan', 'sepuluh', 'sebelas',
];

/// Ucapan bilangan Bahasa Indonesia (0–99) untuk narasi berhitung.
String numberWord(int n) {
  if (n < 0) return 'minus ${numberWord(-n)}';
  if (n < 12) return _words[n];
  if (n < 20) return '${_words[n - 10]} belas';
  if (n < 100) {
    final tens = n ~/ 10;
    final rest = n % 10;
    final head = tens == 1 ? 'sepuluh' : '${_words[tens]} puluh';
    return rest == 0 ? head : '$head ${_words[rest]}';
  }
  return '$n';
}
