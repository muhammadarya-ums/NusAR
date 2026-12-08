import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/catalog.dart';
import '../core/scoring.dart';
import '../core/store.dart';
import '../core/store_core.dart' show LevelRecord, Profile, formatHistoryTime, guestKey;
import '../ui/shell.dart';
import '../ui/tw.dart';

const _h2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Tw.slate800);

void _openLevel(BuildContext context, LevelDef level) => Navigator.of(context).pushNamed(level.route);

/// Grid responsif: satu kolom di ponsel, [columns] kolom bila lebar ≥ [breakpoint].
class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({required this.children, this.columns = 2, this.breakpoint = 600, this.gap = 12});
  final List<Widget> children;
  final int columns;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth >= breakpoint ? columns : 1;
        if (cols == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final (i, c) in children.indexed) ...[if (i > 0) SizedBox(height: gap), c]],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += cols) {
          final slice = children.sublist(i, (i + cols).clamp(0, children.length));
          rows.add(IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) SizedBox(width: gap),
                  Expanded(child: j < slice.length ? slice[j] : const SizedBox.shrink()),
                ],
              ],
            ),
          ));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final (i, r) in rows.indexed) ...[if (i > 0) SizedBox(height: gap), r]],
        );
      });
}

class _PlayDot extends StatelessWidget {
  const _PlayDot({this.size = 44, this.filled = false});
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? Tw.teal500 : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Icon(Icons.play_arrow_rounded, size: size * 0.5, color: filled ? Colors.white : Tw.teal600),
      );
}

// ───────────────────────────── Cara Pakai ─────────────────────────────

const _steps = [
  (Icons.person_outline_rounded, 'Masuk dengan nama panggilan', 'Buka menu Profile, tulis nama panggilan. Progres tiap anak disimpan terpisah, jadi satu tablet bisa dipakai bergantian.'),
  (Icons.menu_book_outlined, 'Pilih unit & level', 'Buka Modules, pilih Unit 1–3, lalu sentuh kartu level. Semua level terbuka dan boleh dicoba kapan saja.'),
  (Icons.play_arrow_rounded, 'Tekan MAINKAN', 'Setiap level punya 3 ronde permainan. Tidak ada batas waktu — anak boleh bermain pelan-pelan.'),
  (Icons.volume_up_rounded, 'Dengarkan Cak & Ning', 'Instruksi dibacakan. Sentuh ikon speaker di balon kata untuk mendengar ulang.'),
  (Icons.back_hand_outlined, 'Sentuh atau seret', 'Benda bisa diseret ke tempatnya, atau disentuh lalu disentuh tujuannya — pilih yang paling nyaman.'),
  (Icons.lightbulb_outline_rounded, 'Lampu bantuan', 'Tekan ikon lampu bila anak butuh bantuan. Bantuan juga muncul otomatis setelah dua kali mencoba.'),
  (Icons.pause_rounded, 'Jeda kapan saja', 'Tombol jeda untuk istirahat, mengulang level, atau mematikan suara.'),
  (Icons.qr_code_rounded, 'Scan marker AR', 'Menu Scan membuka kamera untuk memindai kode/marker pada kartu E-Modul.'),
];

const _tips = [
  'Dampingi anak, beri satu instruksi dalam satu waktu, dan beri pujian atas usahanya.',
  'Warna hijau berarti aman/benar, merah berarti bahaya — dipakai konsisten di semua permainan.',
  'Untuk Unit 3 (mitigasi bencana), diskusikan bersama anak dengan tenang setelah bermain.',
  'Uji coba di perangkat sekolah sebelum dipakai di kelas, dan atur volume secukupnya.',
];

class HowToUsePage extends StatelessWidget {
  const HowToUsePage({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        eyebrow: 'PANDUAN',
        title: 'Cara',
        titleEm: 'Pakai.',
        topTitle: 'Cara Pakai',
        topSubtitle: 'Panduan singkat NusAR',
        children: [
          ShellCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (icon, title, text)) in _steps.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Semantics(
                    label: 'Langkah ${i + 1}. $title. $text',
                    excludeSemantics: true,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Tw.slate50, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  decoration: BoxDecoration(color: Tw.teal100, borderRadius: BorderRadius.circular(16)),
                                  alignment: Alignment.center,
                                  child: Icon(icon, size: 24, color: Tw.teal600),
                                ),
                                Positioned(
                                  left: -6,
                                  top: -6,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(color: Tw.teal500, shape: BoxShape.circle),
                                    child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate800, fontSize: 16)),
                                const SizedBox(height: 2),
                                Text(text, style: const TextStyle(fontSize: 14, color: Tw.slate600, height: 1.6)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ShellCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(Icons.school_outlined, color: Tw.slate800),
                    SizedBox(width: 8),
                    Expanded(child: Text('Tips untuk Guru & Orang Tua', style: _h2)),
                  ],
                ),
                const SizedBox(height: 12),
                for (final (i, tip) in _tips.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8, left: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(width: 16, child: Text('•', style: TextStyle(fontSize: 14, color: Tw.slate600, height: 1.6))),
                        Expanded(child: Text(tip, style: const TextStyle(fontSize: 14, color: Tw.slate600, height: 1.6))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
}

// ───────────────────────────── Permainan ─────────────────────────────

const _unitTone = [Tw.teal500, Tw.blue500, Tw.orange500];

class QuizzesPage extends StatelessWidget {
  const QuizzesPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final profile = AppStore.instance.profile;
          return AppShell(
            eyebrow: 'PERMAINAN',
            title: 'Ayo',
            titleEm: 'Bermain.',
            topTitle: 'Permainan',
            topSubtitle: '9 level, 3 unit',
            children: [
              for (final (ui, unit) in units.indexed)
                ShellCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('UNIT ${unit.number}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Tw.slate400, letterSpacing: 1.6)),
                      Text(unit.title, style: _h2),
                      const SizedBox(height: 16),
                      LayoutBuilder(builder: (context, box) {
                        final wide = box.maxWidth >= 560;
                        return _ResponsiveGrid(
                          columns: 3,
                          breakpoint: 560,
                          children: [
                            for (final level in unit.levels) _QuizTile(level: level, record: profile.levels[level.id], tone: _unitTone[ui], wide: wide),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
            ],
          );
        },
      );
}

class _QuizTile extends StatelessWidget {
  const _QuizTile({required this.level, required this.record, required this.tone, required this.wide});
  final LevelDef level;
  final LevelRecord? record;
  final Color tone;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final number = Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(16)),
      child: Text('${level.number}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(level.game, style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate800, fontSize: 16, height: 1.2)),
        const SizedBox(height: 2),
        Text('${level.title} · ${level.place}', style: const TextStyle(fontSize: 12, color: Tw.slate500)),
        const SizedBox(height: 4),
        MiniStars(value: record?.bestStars ?? 0),
      ],
    );
    return Tap(
      scale: 0.98,
      semanticLabel: 'Level ${level.number}: ${level.game}. ${level.title}, ${level.place}. ${record?.bestStars ?? 0} bintang',
      onTap: () => _openLevel(context, level),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Tw.slate50, borderRadius: BorderRadius.circular(16)),
        child: wide
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  number,
                  const SizedBox(height: 12),
                  info,
                  const Spacer(),
                  const SizedBox(height: 12),
                  const Align(alignment: Alignment.centerRight, child: _PlayDot()),
                ],
              )
            : Row(children: [number, const SizedBox(width: 12), Expanded(child: info), const SizedBox(width: 12), const _PlayDot()]),
      ),
    );
  }
}

// ───────────────────────────── Galeri ─────────────────────────────

class _GalleryItem {
  const _GalleryItem(this.asset, this.title, this.text, this.levelId, this.aspect);
  final String asset;
  final String title;
  final String text;
  final String levelId;
  final double aspect;
}

const _gallery = [
  _GalleryItem('assets/images/game/boat.webp', 'Perahu Nelayan Kenjeran', 'Nelayan di Pantai Kenjeran berangkat melaut dengan perahu kayu berwarna cerah.', 'u1-l1', 560 / 394),
  _GalleryItem('assets/images/game/market.webp', 'Pasar Ikan Kenjeran', 'Tempat warga menjual hasil laut: ikan, kerang, dan aneka olahan ikan asap.', 'u1-l2', 760 / 507),
  _GalleryItem('assets/images/game/batik.webp', 'Batik Semanggi', 'Motif daun semanggi berhelai empat, terinspirasi dari kuliner khas Surabaya, Semanggi Suroboyo.', 'u1-l3', 760 / 507),
  _GalleryItem('assets/images/ui/main-hero.webp', 'Tugu Pahlawan', 'Monumen setinggi 41 meter untuk mengenang perjuangan arek-arek Suroboyo pada 10 November 1945.', 'u2-l3', 1600 / 478),
  _GalleryItem('assets/images/ui/scan-card-content.webp', 'Ikon Kota Surabaya', 'Tugu Pahlawan, Jembatan Suramadu, dan Kampung Peneleh — jejak sejarah dan kebanggaan kota.', 'u2-l1', 1670 / 942),
  _GalleryItem('assets/images/game/klepon.webp', 'Kue Klepon', 'Kue tradisional dari tepung ketan berisi gula merah dan bertabur kelapa parut.', 'u1-l2', 220 / 222),
  _GalleryItem('assets/images/game/lapis.webp', 'Kue Lapis', 'Kue berlapis-lapis warna yang lembut, sering hadir di pasar tradisional.', 'u1-l2', 220 / 218),
];

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        eyebrow: 'GALERI',
        title: 'Budaya',
        titleEm: 'Surabaya.',
        topTitle: 'Galeri',
        topSubtitle: 'Kenali budaya Surabaya',
        children: [
          const SizedBox(height: 16),
          _ResponsiveGrid(
            gap: 16,
            children: [for (final item in _gallery) _GalleryCard(item: item)],
          ),
        ],
      );
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({required this.item});
  final _GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final contain = item.aspect < 1.3;
    final level = getLevel(item.levelId);
    return ShellCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ColoredBox(
                color: Tw.slate100,
                child: Padding(
                  padding: EdgeInsets.all(contain ? 16 : 0),
                  child: Image.asset(item.asset, fit: contain ? BoxFit.contain : BoxFit.cover, semanticLabel: item.title),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Tw.slate800)),
                  const SizedBox(height: 4),
                  Text(item.text, style: const TextStyle(fontSize: 14, color: Tw.slate600, height: 1.6)),
                  const SizedBox(height: 4),
                  Tap(
                    semanticLabel: 'Main di level terkait: ${level.game}',
                    onTap: () => _openLevel(context, level),
                    child: const SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Main di level terkait', style: TextStyle(fontWeight: FontWeight.w700, color: Tw.teal600, fontSize: 16)),
                          SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, size: 20, color: Tw.teal600),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Bookmarks ─────────────────────────────

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final profile = AppStore.instance.profile;
          final played = levels.where((l) => profile.levels[l.id]?.lastPlayedAt != null).toList()
            ..sort((a, b) => (profile.levels[b.id]!.lastPlayedAt ?? 0).compareTo(profile.levels[a.id]!.lastPlayedAt ?? 0));
          final notYet = levels.where((l) => (profile.levels[l.id]?.completions ?? 0) == 0).toList();
          final now = DateTime.now().millisecondsSinceEpoch;
          return AppShell(
            eyebrow: 'LANJUTKAN',
            title: 'Main',
            titleEm: 'Lagi.',
            topTitle: 'Bookmarks',
            topSubtitle: 'Lanjutkan belajarmu',
            children: [
              ShellCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Terakhir dimainkan', style: _h2),
                    const SizedBox(height: 12),
                    if (played.isEmpty)
                      const Text('Belum ada level yang dimainkan. Yuk mulai dari Unit 1!', style: TextStyle(color: Tw.slate500, fontSize: 16))
                    else
                      for (final (i, level) in played.take(5).indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _RecentTile(level: level, record: profile.levels[level.id]!, now: now),
                      ],
                  ],
                ),
              ),
              if (notYet.isNotEmpty)
                ShellCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Belum diselesaikan', style: _h2),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final level in notYet)
                            Tap(
                              semanticLabel: 'Unit ${level.unit} Level ${level.number}: ${level.game}',
                              onTap: () => _openLevel(context, level),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 44),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(color: Tw.slate100, borderRadius: BorderRadius.circular(999)),
                                child: Text('U${level.unit}·L${level.number} ${level.game}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Tw.slate700)),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.level, required this.record, required this.now});
  final LevelDef level;
  final LevelRecord record;
  final int now;

  @override
  Widget build(BuildContext context) => Tap(
        scale: 0.99,
        semanticLabel: '${level.game}, Unit ${level.unit} Level ${level.number}. ${record.bestStars} bintang',
        onTap: () => _openLevel(context, level),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Tw.slate50, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.game, style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate800, fontSize: 16)),
                    Text('Unit ${level.unit} · Level ${level.number} · ${formatHistoryTime(record.lastPlayedAt, now)}',
                        style: const TextStyle(fontSize: 12, color: Tw.slate500)),
                    const SizedBox(height: 4),
                    MiniStars(value: record.bestStars),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _PlayDot(size: 48, filled: true),
            ],
          ),
        ),
      );
}

// ───────────────────────────── Untuk Guru ─────────────────────────────

String formatDuration(int? ms) {
  if (ms == null) return '–';
  final s = (ms / 1000).round();
  return s < 60 ? '$s dtk' : '${s ~/ 60} mnt ${s % 60} dtk';
}

class ForTeachersPage extends StatefulWidget {
  const ForTeachersPage({super.key});

  @override
  State<ForTeachersPage> createState() => _ForTeachersPageState();
}

class _ForTeachersPageState extends State<ForTeachersPage> {
  String? _selected;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final state = AppStore.instance.state;
          final keys = state.profiles.keys.toList()
            ..sort((a, b) {
              if (a == guestKey) return 1;
              if (b == guestKey) return -1;
              return state.profiles[a]!.name.toLowerCase().compareTo(state.profiles[b]!.name.toLowerCase());
            });
          final key = _selected != null && state.profiles.containsKey(_selected) ? _selected! : (state.activeProfile ?? keys.first);
          final profile = state.profiles[key];
          return AppShell(
            eyebrow: 'UNTUK GURU',
            title: 'Catatan',
            titleEm: 'Belajar.',
            topTitle: 'Untuk Guru',
            topSubtitle: 'Pantau perkembangan siswa',
            children: [
              ShellCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text.rich(
                      TextSpan(children: [
                        TextSpan(text: 'Data di bawah dicatat otomatis saat siswa bermain. '),
                        TextSpan(text: 'Saran skor', style: TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(
                            text:
                                ' dihitung dari jumlah bintang (3 = Mandiri, 2 = Bantuan sebagian, 1 = Bantuan penuh) dan hanya menjadi bahan pertimbangan — skor akhir tetap diisi guru berdasarkan pengamatan pada Lembar Observasi.'),
                      ]),
                      style: TextStyle(fontSize: 14, color: Tw.slate600, height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in keys)
                          Tap(
                            selected: k == key,
                            semanticLabel: 'Profil ${state.profiles[k]!.name}',
                            onTap: () => setState(() => _selected = k),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              constraints: const BoxConstraints(minHeight: 44),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(color: k == key ? Tw.teal500 : Tw.slate100, borderRadius: BorderRadius.circular(999)),
                              child: Text(state.profiles[k]!.name,
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: k == key ? Colors.white : Tw.slate600)),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (profile != null)
                for (final unit in units) _UnitTable(unit: unit, profile: profile),
              ShellCard(
                child: BlockButton(
                  label: 'Buka Lembar Observasi',
                  icon: Icons.assignment_outlined,
                  fontSize: 16,
                  weight: FontWeight.w900,
                  onTap: () => Navigator.of(context).pushNamed(Routes.rangkuman),
                ),
              ),
            ],
          );
        },
      );
}

class _UnitTable extends StatelessWidget {
  const _UnitTable({required this.unit, required this.profile});
  final UnitDef unit;
  final Profile profile;

  static const _head = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Tw.slate500, letterSpacing: 0.6);
  static const _cell = TextStyle(fontSize: 14, color: Tw.slate800);

  @override
  Widget build(BuildContext context) {
    Widget center(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), child: Center(child: child));
    Widget head(String text, {bool left = false}) => Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Text(text.toUpperCase(), textAlign: left ? TextAlign.start : TextAlign.center, style: _head),
        );

    final table = Table(
      columnWidths: const {
        0: FlexColumnWidth(2.6),
        1: FixedColumnWidth(72),
        2: FixedColumnWidth(72),
        3: FixedColumnWidth(84),
        4: FixedColumnWidth(96),
        5: FixedColumnWidth(84),
        6: FixedColumnWidth(110),
        7: FixedColumnWidth(170),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(children: [
          head('Level', left: true),
          head('Dicoba'),
          head('Selesai'),
          head('Bintang'),
          head('Kesalahan*'),
          head('Bantuan*'),
          head('Waktu terbaik'),
          head('Saran skor', left: true),
        ]),
        for (final level in unit.levels) ...[
          const TableRow(children: [SizedBox(height: 8), SizedBox(), SizedBox(), SizedBox(), SizedBox(), SizedBox(), SizedBox(), SizedBox()]),
          _row(level, center),
        ],
      ],
    );

    return ShellCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Unit ${unit.number}: ${unit.title}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Tw.slate800)),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, box) {
            const min = 900.0;
            if (box.maxWidth >= min) return table;
            return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: min, child: table));
          }),
          const SizedBox(height: 4),
          const Text('*Pada permainan terakhir yang diselesaikan.', style: TextStyle(fontSize: 12, color: Tw.slate400)),
        ],
      ),
    );
  }

  TableRow _row(LevelDef level, Widget Function(Widget) center) {
    final r = profile.levels[level.id];
    final score = rubricFromStars(r?.bestStars);
    final done = (r?.completions ?? 0) > 0;
    final (bg, fg) = switch (score) {
      3 => (Tw.teal100, Tw.teal700),
      2 => (Tw.sky100, Tw.sky700),
      1 => (Tw.amber100, Tw.amber700),
      _ => (Tw.slate200, Tw.slate500),
    };
    return TableRow(
      decoration: BoxDecoration(color: Tw.slate50, borderRadius: BorderRadius.circular(12)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('L${level.number} · ${level.title}', style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate800, fontSize: 14)),
              Text('${level.rubric[0]}; ${level.rubric[1].toLowerCase()}', style: const TextStyle(fontSize: 12, color: Tw.slate500)),
            ],
          ),
        ),
        center(Text('${r?.attempts ?? 0}', style: _cell.copyWith(fontWeight: FontWeight.w700))),
        center(Text('${r?.completions ?? 0}', style: _cell.copyWith(fontWeight: FontWeight.w700))),
        center(MiniStars(value: r?.bestStars ?? 0)),
        center(Text(done ? '${r!.lastMistakes}' : '–', style: _cell)),
        center(Text(done ? '${r!.lastHints}' : '–', style: _cell)),
        center(Text(formatDuration(r?.bestTimeMs), style: _cell)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
              child: Text('$score · ${rubricLabels[score]}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: fg)),
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── 404 ─────────────────────────────

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Brand.background,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Tw.gray100),
                  boxShadow: shadowSm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('404', style: TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: Brand.teal, height: 1)),
                    const SizedBox(height: 8),
                    const Text('Halaman tidak ditemukan',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Brand.navy)),
                    const SizedBox(height: 8),
                    const Text('Sepertinya Cak & Ning tersesat. Yuk kembali ke beranda.', textAlign: TextAlign.center, style: TextStyle(color: Tw.slate500, fontSize: 16)),
                    const SizedBox(height: 24),
                    BlockButton(
                      label: 'Ke Beranda',
                      color: Brand.teal,
                      shadowColor: null,
                      height: 52,
                      fontSize: 16,
                      weight: FontWeight.w900,
                      onTap: () => AppNav.openTab(context, Routes.home),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
