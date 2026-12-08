/// Katalog unit & level E-Modul NusAR (sumber tunggal untuk rute, judul,
/// indikator rubrik, dan urutan level). Lihat dokumen E-Modul bagian D–J.
library;

class LevelDef {
  const LevelDef({
    required this.id,
    required this.unit,
    required this.number,
    required this.title,
    required this.game,
    required this.place,
    required this.rubric,
  });

  /// Contoh: `u1-l1`.
  final String id;
  final int unit;
  final int number;
  final String title;

  /// Nama permainan yang tampil di layar mulai.
  final String game;
  final String place;

  /// Indikator Lembar Observasi (Bagian J) untuk level ini.
  final List<String> rubric;

  String get route => '/stage$unit/level$number';
}

class UnitDef {
  const UnitDef({required this.number, required this.title, required this.subtitle, required this.levels});

  final int number;
  final String title;
  final String subtitle;
  final List<LevelDef> levels;

  String get hubRoute => '/stage$number';
}

const List<UnitDef> units = [
  UnitDef(
    number: 1,
    title: 'Numerasi Dasar',
    subtitle: 'Bilangan & Berhitung di Kenjeran',
    levels: [
      LevelDef(
        id: 'u1-l1', unit: 1, number: 1, title: 'Bilangan', game: 'Nelayan Cilik', place: 'Kampung Nelayan Kenjeran',
        rubric: ['Mampu membilang benda konkret hingga 15', 'Mampu membandingkan dua kuantitas dengan benar'],
      ),
      LevelDef(
        id: 'u1-l2', unit: 1, number: 2, title: 'Operasi Hitung', game: 'Lapak Ikan Kenjeran', place: 'Pasar Ikan Kenjeran',
        rubric: ['Mampu menunjukkan hasil penjumlahan/pengurangan konkret', 'Mampu menjawab soal cerita bergambar sederhana'],
      ),
      LevelDef(
        id: 'u1-l3', unit: 1, number: 3, title: 'Berhitung Berkelompok', game: 'Pengrajin Batik Semanggi', place: 'Batik Semanggi',
        rubric: ['Mampu menghitung total dua kelompok isi 4 (Batik Semanggi)', 'Mampu menyusun kain AR sesuai jumlah motif yang diminta'],
      ),
    ],
  ),
  UnitDef(
    number: 2,
    title: 'Ruang & Waktu',
    subtitle: 'Menyusuri Peneleh, Menuju Tugu Pahlawan',
    levels: [
      LevelDef(
        id: 'u2-l1', unit: 2, number: 1, title: 'Konsep Ruang', game: 'Pak Pos Peneleh', place: 'Kampung Peneleh',
        rubric: ['Mampu mengikuti instruksi arah sederhana', 'Mampu menemukan lokasi/rumah sesuai penanda'],
      ),
      LevelDef(
        id: 'u2-l2', unit: 2, number: 2, title: 'Konsep Waktu', game: 'Sehari di Tugu Pahlawan', place: 'Tugu Pahlawan',
        rubric: ['Mampu mengenali bagian hari (pagi/siang/sore/malam)', 'Mampu mencocokkan aktivitas dengan bagian hari yang sesuai'],
      ),
      LevelDef(
        id: 'u2-l3', unit: 2, number: 3, title: 'Mengurutkan Peristiwa', game: 'Kisah Hari Pahlawan', place: 'Hari Pahlawan',
        rubric: ['Mampu menyusun 3–4 kartu peristiwa secara berurutan', 'Mampu menceritakan ulang urutan dengan bantuan gambar'],
      ),
    ],
  ),
  UnitDef(
    number: 3,
    title: 'Mitigasi Bencana',
    subtitle: 'Siaga Bencana Pesisir Kenjeran',
    levels: [
      LevelDef(
        id: 'u3-l1', unit: 3, number: 1, title: 'Evakuasi Virtual', game: 'Siaga Gempa', place: 'Gempa & Tsunami',
        rubric: ['Mampu menunjukkan sikap aman saat simulasi gempa', 'Mampu memilih jalur menuju titik kumpul dengan benar'],
      ),
      LevelDef(
        id: 'u3-l2', unit: 3, number: 2, title: 'Jalur Aman', game: 'Jalur Aman Banjir Rob', place: 'Banjir Rob',
        rubric: ['Mampu menunjukkan titik berbahaya saat banjir rob', 'Mampu memilih jalur aman dengan benar'],
      ),
      LevelDef(
        id: 'u3-l3', unit: 3, number: 3, title: 'Respon Preventif', game: 'Detektif Api & Tas Siaga', place: 'Kebakaran & Siaga',
        rubric: ['Mampu menunjukkan minimal 2 sumber bahaya kebakaran', 'Mampu menyusun isi tas siaga bencana dengan bantuan visual'],
      ),
    ],
  ),
];

final List<LevelDef> levels = [for (final u in units) ...u.levels];

final List<String> levelIds = [for (final l in levels) l.id];

final RegExp levelIdPattern = RegExp(r'^u[1-3]-l[1-3]$');

LevelDef getLevel(String id) =>
    levels.firstWhere((l) => l.id == id, orElse: () => throw ArgumentError('Level tidak dikenal: $id'));

UnitDef getUnit(int unit) => units[unit - 1];

/// Level berikutnya di unit yang sama, atau null jika ini level terakhir unit.
LevelDef? nextLevelInUnit(String id) {
  final level = getLevel(id);
  for (final l in getUnit(level.unit).levels) {
    if (l.number == level.number + 1) return l;
  }
  return null;
}

String levelLabel(LevelDef level) => 'Unit ${level.unit} · Level ${level.number}: ${level.title}';
