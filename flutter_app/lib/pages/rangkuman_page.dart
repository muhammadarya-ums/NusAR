import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/catalog.dart';
import '../services/rubric_print.dart';
import '../ui/doc.dart';
import '../ui/shell.dart';
import '../ui/tw.dart';

class RangkumanPage extends StatefulWidget {
  const RangkumanPage({super.key});

  @override
  State<RangkumanPage> createState() => _RangkumanPageState();
}

class _RangkumanPageState extends State<RangkumanPage> {
  bool _printing = false;

  Future<void> _print() async {
    if (_printing) return;
    setState(() => _printing = true);
    final ok = await RubricPrinter.printRubric();
    if (!mounted) return;
    setState(() => _printing = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perangkat ini belum mendukung pencetakan. Coba bagikan ke aplikasi lain.')),
      );
    }
  }

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      AppNav.openTab(context, Routes.toc);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return Scaffold(
      backgroundColor: Tw.gray50,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(color: Brand.navy, boxShadow: shadowMd),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Tap(
                      semanticLabel: 'Kembali ke menu',
                      onTap: _back,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('E-Modul NusAR', style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 14, fontWeight: FontWeight.w700)),
                          Text('Rangkuman & Rubrik', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    Tap(
                      semanticLabel: 'Cetak lembar observasi',
                      onTap: _printing ? null : _print,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: shadowSm),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _printing
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Brand.navy))
                                : const Icon(Icons.print_outlined, size: 20, color: Brand.navy),
                            if (wide) ...[
                              const SizedBox(width: 8),
                              const Text('Cetak', style: TextStyle(color: Brand.navy, fontWeight: FontWeight.w700)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(wide ? 32 : 16, wide ? 48 : 32, wide ? 32 : 16, 48),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1024),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_summary(wide), const SizedBox(height: 40), _rubric(wide)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required Color accent, required IconData icon, required String title, required List<Widget> children, required bool wide}) => Container(
        padding: EdgeInsets.all(wide ? 40 : 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border(top: BorderSide(color: accent, width: 8)),
          boxShadow: shadowLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(16)),
                  child: Icon(icon, size: 32, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: TextStyle(fontSize: wide ? 30 : 24, fontWeight: FontWeight.w900, color: Brand.navy, height: 1.2)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      );

  Widget _summary(bool wide) => _section(
        wide: wide,
        accent: Brand.teal,
        icon: Icons.menu_book_outlined,
        title: 'I. Rangkuman',
        children: const [
          Md(
            'E-Modul NusAR menghadirkan tiga unit pembelajaran dalam satu aplikasi berbasis AR. Unit 1 (Numerasi Dasar) dan Unit 2 (Ruang & Waktu) mengajak siswa menjelajahi konsep matematika dasar melalui konteks budaya Surabaya seperti Kampung Nelayan Kenjeran, Batik Semanggi, Kampung Peneleh, dan Tugu Pahlawan. Unit 3 (Mitigasi Bencana) mengajak siswa memahami langkah evakuasi, identifikasi jalur aman, dan tindakan preventif terhadap potensi bencana nyata di kawasan pesisir Kenjeran (gempa bumi, tsunami, banjir rob, dan kebakaran).',
            style: TextStyle(fontSize: 18, height: 1.65, color: Tw.gray700),
          ),
          SizedBox(height: 16),
          Md(
            'Ketiga unit dirancang dengan metode yang sama: pembelajaran bertahap (__deep learning__) dalam 3 level berjenjang, visualisasi konkret dan multisensori (AR), serta adaptasi penuh terhadap karakteristik belajar siswa tunagrahita — instruksi sederhana, pengulangan tanpa batas, dan umpan balik yang selalu membesarkan hati.',
            style: TextStyle(fontSize: 18, height: 1.65, color: Tw.gray700),
          ),
        ],
      );

  Widget _rubric(bool wide) => _section(
        wide: wide,
        accent: const Color(0xFFE98608),
        icon: Icons.assignment_outlined,
        title: 'J. Lembar Observasi / Rubrik Pendampingan',
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Tw.orange50,
              borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
              border: Border(left: BorderSide(color: Tw.orange500, width: 4)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.info_outline_rounded, color: Tw.orange600, size: 24)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '(Digunakan oleh guru/pendamping untuk mencatat perkembangan siswa di setiap level — menggantikan Lembar Kerja Siswa konvensional, karena siswa tunagrahita dinilai melalui observasi performa, bukan soal tertulis)',
                    style: TextStyle(color: Tw.gray700, fontWeight: FontWeight.w500, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(color: Tw.gray100, borderRadius: BorderRadius.circular(12)),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: wide ? 24 : 12,
              runSpacing: 8,
              children: [
                const Text('Skala Penilaian:', style: TextStyle(fontWeight: FontWeight.w700, color: Tw.gray800)),
                for (final (n, label) in const [(0, 'Belum bisa'), (1, 'Bantuan penuh'), (2, 'Bantuan sebagian'), (3, 'Mandiri')])
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Tw.gray200), boxShadow: shadowSm),
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '$n', style: const TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: ' = $label'),
                    ])),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          DocTable(
            minWidth: 600,
            headerColor: const Color(0xFF2C3E50),
            widths: const {0: FixedColumnWidth(64), 1: FixedColumnWidth(64), 2: FlexColumnWidth(), 3: FixedColumnWidth(110), 4: FixedColumnWidth(150)},
            header: const [
              DocCell('Unit', center: true),
              DocCell('Level', center: true),
              DocCell('Indikator yang Diamati'),
              DocCell('Skor (0-3)', center: true),
              DocCell('Catatan'),
            ],
            rows: [
              for (final level in levels)
                for (final indicator in level.rubric)
                  [
                    DocCell('${level.unit}', center: true, bold: true, color: Tw.gray600),
                    DocCell('${level.number}', center: true, bold: true, color: Tw.gray600),
                    DocCell(indicator, color: Tw.gray800),
                    const DocCell(''),
                    const DocCell(''),
                  ],
            ],
          ),
        ],
      );
}
