import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../ui/doc.dart';
import '../ui/shell.dart';
import '../ui/tw.dart';

class _Item {
  const _Item(this.id, this.title, this.desc, this.icon);
  final int id;
  final String title;
  final String desc;
  final IconData icon;
}

const _items = [
  _Item(1, 'Kata Pengantar', 'Pengenalan E-Modul NusAR', Icons.description_outlined),
  _Item(2, 'Pendahuluan & Identitas', 'Sasaran dan pendekatan modul', Icons.info_outline_rounded),
  _Item(3, 'Petunjuk Penggunaan', 'Panduan untuk guru & orang tua', Icons.checklist_rounded),
  _Item(4, 'Peta Konsep', 'Alur 3 unit pembelajaran', Icons.map_outlined),
  _Item(5, 'Capaian Pembelajaran', 'Target kompetensi tiap level', Icons.track_changes_rounded),
  _Item(6, 'Tujuan Pembelajaran', 'Manfaat literasi & mitigasi', Icons.flag_outlined),
];

const _blue = Brand.tocBlue;

class PendahuluanPage extends StatefulWidget {
  const PendahuluanPage({super.key});

  @override
  State<PendahuluanPage> createState() => _PendahuluanPageState();
}

class _PendahuluanPageState extends State<PendahuluanPage> {
  int? _active;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(int? id) {
    setState(() => _active = id);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _backToToc() {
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
    final aside = Container(
      width: wide ? 256 : double.infinity,
      color: _blue,
      padding: EdgeInsets.all(wide ? 32 : 24),
      child: SafeArea(
        bottom: false,
        right: false,
        child: Stack(
          children: [
            Align(
              alignment: wide ? Alignment.topLeft : Alignment.topLeft,
              child: Tap(
                semanticLabel: 'Kembali ke Daftar Isi',
                onTap: _backToToc,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: wide ? 0 : 24),
              child: Center(
                heightFactor: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: wide ? 96 : 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.menu_book_outlined, size: 48, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text('Bagian 1', style: TextStyle(fontSize: wide ? 30 : 24, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
                    const SizedBox(height: 8),
                    const Text('Pendahuluan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Tw.blue100, letterSpacing: 0.4)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final body = _active == null ? _menu(wide) : _content(wide, _items[_active! - 1]);
    final content = ColoredBox(
      color: const Color(0xFFF0F4F8),
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 16, wide ? 32 : 16, 48),
        child: SafeArea(
          top: wide,
          left: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(anim), child: child),
            ),
            child: KeyedSubtree(key: ValueKey(_active), child: body),
          ),
        ),
      ),
    );

    return PopScope(
      canPop: _active == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(null);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4F8),
        body: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [aside, Expanded(child: content)])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [aside, Expanded(child: content)]),
      ),
    );
  }

  Widget _menu(bool wide) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 768),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Text('Daftar Materi Pendahuluan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Brand.tocNavy)),
                ),
              for (final item in _items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Tap(
                    scale: 0.98,
                    semanticLabel: '${item.id}. ${item.title}. ${item.desc}',
                    onTap: () => _open(item.id),
                    child: Container(
                      padding: EdgeInsets.all(wide ? 20 : 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Tw.gray100),
                        boxShadow: shadowSm,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: wide ? 48 : 32,
                            child: Text('${item.id}',
                                textAlign: TextAlign.center, style: TextStyle(fontSize: wide ? 30 : 24, fontWeight: FontWeight.w900, color: Brand.tocNavy)),
                          ),
                          SizedBox(width: wide ? 24 : 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: TextStyle(fontSize: wide ? 20 : 18, fontWeight: FontWeight.w700, color: Tw.gray800)),
                                Text(item.desc, style: TextStyle(fontSize: wide ? 16 : 14, fontWeight: FontWeight.w500, color: Tw.gray500)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 28, color: Tw.gray300),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _content(bool wide, _Item item) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 896),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tap(
                semanticLabel: 'Kembali ke Menu Bagian 1',
                onTap: () => _open(null),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: shadowSm),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 20, color: _blue),
                      SizedBox(width: 8),
                      Text('Kembali ke Menu Bagian 1', style: TextStyle(fontWeight: FontWeight.w700, color: _blue)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(wide ? 40 : 24, wide ? 40 : 24, wide ? 40 : 24, wide ? 40 : 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: const Border(top: BorderSide(color: _blue, width: 8)),
                  boxShadow: shadowLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 24),
                      margin: const EdgeInsets.only(bottom: 32),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Tw.gray100, width: 2))),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Tw.blue50, borderRadius: BorderRadius.circular(16)),
                            child: Icon(item.icon, size: 32, color: _blue),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(item.title, style: TextStyle(fontSize: wide ? 30 : 24, fontWeight: FontWeight.w900, color: Brand.tocNavy, height: 1.2)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ..._sections[item.id]!(),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

Widget _gap([double h = 16]) => SizedBox(height: h);

Widget _h3(String text, {Color color = Brand.tocNavy}) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 16),
      child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
    );

Widget _numberedHeading(int n, String text, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color))),
        ],
      ),
    );

final Map<int, List<Widget> Function()> _sections = {
  1: () => [
        const Md(
            'Puji syukur kami panjatkan atas terselesaikannya penyusunan E-Modul Ethno-STEAM Berbasis Augmented Reality ini, yang didesain sebagai bagian dari program pengabdian kepada masyarakat berjudul "Penguatan Kompetensi Literasi Digital Numerasi Siswa Tunagrahita melalui Pendekatan __Deep Learning__ dengan E-Modul Ethno-STEAM Berbasis Augmented Reality (AR)".'),
        _gap(),
        const Md(
            'E-Modul ini lahir dari keprihatinan bersama terhadap dua kebutuhan mendasar siswa tunagrahita yang selama ini belum banyak tersentuh media pembelajaran adaptif, yaitu penguatan literasi digital-numerasi dan kesiapsiagaan menghadapi bencana. Keduanya kami padukan dalam satu aplikasi bernama **NusAR**, yang menghadirkan konsep matematika dan mitigasi bencana secara konkret, multisensori, dan menyenangkan melalui teknologi AR.'),
        _gap(),
        const Md(
            'Sebagai kota dengan kekayaan sejarah dan budaya pesisir, Surabaya kami jadikan latar utama pembelajaran, mulai dari kehidupan nelayan Kampung Kenjeran, motif Batik Semanggi, lorong bersejarah Kampung Peneleh, hingga Tugu Pahlawan. Kami berharap kedekatan konteks lokal ini membantu siswa memahami materi bukan sebagai sesuatu yang asing, melainkan bagian dari lingkungan dan identitas mereka sendiri. Untuk materi mitigasi bencana, kami secara khusus menyesuaikan konten dengan potensi bencana nyata di kawasan pesisir Kenjeran, seperti gempa bumi, tsunami, banjir rob, dan kebakaran, agar pengetahuan yang diperoleh siswa benar-benar relevan dengan risiko di lingkungan tempat tinggal mereka.'),
        _gap(),
        const Md(
            'Penyusunan E-Modul ini menggunakan pendekatan __deep learning__, yang menekankan pembelajaran bermakna, bertahap, dan disesuaikan dengan kemampuan masing-masing siswa, bukan sekadar transfer informasi satu arah. Kami menyadari bahwa siswa tunagrahita memiliki karakteristik belajar yang unik, sehingga E-Modul ini disusun dalam 3 unit pembelajaran yang masing-masing terdiri atas 3 level bertahap, dengan prinsip instruksi sederhana, pengulangan tanpa batas, dan umpan balik yang selalu membesarkan hati, bukan menghakimi.'),
        _gap(),
        const Md(
            'Kami menyampaikan terima kasih kepada Hibah BIMA Kemdiktisaintek, sekolah, guru, orang tua, dan seluruh pemangku kepentingan yang telah bersedia menjadi mitra dalam proses identifikasi kebutuhan, uji coba, dan penyempurnaan E-Modul ini. Tanpa keterlibatan aktif mereka, penyusunan modul yang benar-benar sesuai kebutuhan lapangan tidak akan tercapai.'),
        _gap(),
        const Md(
            'Kami menyadari bahwa E-Modul ini masih jauh dari sempurna dan akan terus disempurnakan seiring masukan dari lapangan. Besar harapan kami, E-Modul Ethno-STEAM Berbasis AR ini dapat menjadi jembatan yang mempermudah siswa tunagrahita dalam memahami numerasi dan kesiapsiagaan bencana, sekaligus memperkuat rasa bangga mereka terhadap kekayaan budaya lokal Surabaya.'),
        _gap(32),
        const Text('Surabaya, 2026', textAlign: TextAlign.right, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Tw.gray700)),
        const Text('Tim Penyusun', textAlign: TextAlign.right, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Tw.gray700)),
      ],
  2: () => [
        const Md(
            'Siswa tunagrahita menghadapi dua tantangan utama dalam konteks pendidikan dan kehidupan sehari-hari, yaitu rendahnya pemahaman literasi digital-numerasi dasar, dan minimnya kesiapsiagaan menghadapi potensi bencana di lingkungan tempat tinggal mereka. Media pembelajaran konvensional yang bersifat satu arah dan berbasis teks seringkali kurang efektif bagi karakteristik belajar siswa tunagrahita yang membutuhkan pendekatan konkret, berulang, dan multisensori.'),
        _gap(24),
        const Md('E-Modul ini disusun untuk menjawab kedua tantangan tersebut melalui empat pilar pendekatan yang saling terintegrasi:'),
        _gap(),
        const NumberedList([
          '**Deep Learning:** pendekatan pembelajaran yang menekankan tujuan pembelajaran yang jelas, aktivitas bermakna, diferensiasi sesuai kemampuan siswa, dan asesmen berkelanjutan di setiap tahap.',
          '**Ethno-STEAM:** materi dibungkus dalam konteks kearifan lokal Surabaya, mengintegrasikan unsur __Science, Technology, Engineering, Arts, dan Mathematics__ secara alami lewat cerita dan budaya setempat.',
          '**Augmented Reality (AR):** visualisasi konkret dan multisensori, karena siswa tunagrahita lebih mudah memahami konsep abstrak lewat objek yang bisa "dilihat" dan disentuh, bukan simbol tertulis semata.',
          '**Adaptasi Tunagrahita:** instruksi singkat satu langkah per layar, umpan balik instan tanpa unsur menghukum, pengulangan tanpa batas, dan durasi sesi pendek yang disesuaikan rentang atensi siswa.',
        ], style: TextStyle(fontSize: 17, height: 1.6, color: Tw.gray700, fontWeight: FontWeight.w500)),
        _gap(16),
        _h3('A. Identitas Modul'),
        DocTable(
          widths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2)},
          rows: [
            for (final (a, b) in const [
              ('Nama Aplikasi/E-Modul', 'NusAR — E-Modul Ethno-STEAM Berbasis Augmented Reality'),
              ('Jenjang', 'Sekolah Dasar (SD) di Sekolah Luar Biasa (SLB)'),
              ('Target Pengguna', 'Siswa tunagrahita ringan–sedang'),
              ('Struktur', '3 unit pembelajaran, masing-masing terdiri atas 3 level bertahap (total 9 level)'),
              ('Pendekatan', 'Deep Learning, Ethno-STEAM, Augmented Reality'),
              ('Konteks Budaya', 'Kampung Nelayan Kenjeran, Batik Semanggi, Kampung Peneleh, Tugu Pahlawan (Surabaya)'),
              ('Alokasi Waktu', 'Disesuaikan kebutuhan siswa; disarankan 1 level per 1–2 sesi pertemuan (3–7 menit aktif per level, dengan pendampingan)'),
              ('Perangkat yang Dibutuhkan', 'Ponsel pintar/tablet berkamera, marker/kartu penanda AR'),
            ])
              [DocCell(a, bold: true), DocCell(b, color: Tw.gray600)],
          ],
        ),
      ],
  3: () => [
        _numberedHeading(1, 'Untuk Guru / Pendamping', _blue),
        const NumberedList([
          'Pastikan perangkat (ponsel/tablet) telah terpasang aplikasi NusAR dan marker/kartu penanda tersedia dalam kondisi baik (tidak terlipat/rusak).',
          'Dampingi siswa pada percobaan pertama di setiap level baru — perkenalkan cara menyentuh layar dan mengarahkan kamera ke marker.',
          'Biarkan siswa mengulang level sesuai kebutuhan; jangan terburu-buru memindahkan ke level berikutnya, apalagi ke unit berikutnya.',
          'Gunakan **Lembar Observasi/Rubrik Pendampingan** (Bagian J) untuk mencatat perkembangan siswa di setiap level.',
          'Sesi belajar sebaiknya dilakukan dalam durasi singkat (maksimal 10–15 menit per pertemuan) untuk menjaga fokus siswa.',
        ], gap: 12),
        _gap(40),
        _numberedHeading(2, 'Untuk Orang Tua', const Color(0xFFE98608)),
        const NumberedList([
          'E-Modul dapat digunakan di rumah sebagai pengulangan dari yang telah dipelajari di sekolah.',
          'Dampingi anak, terutama pada **Unit 3** yang melibatkan simulasi mitigasi bencana, agar pemahaman yang diperoleh dapat dikaitkan dengan kondisi nyata di rumah.',
          'Berikan pujian dan dukungan tanpa tekanan; hindari membandingkan capaian anak dengan anak lain.',
        ], gap: 12),
      ],
  4: () => [
        const Md('Kerangka E-Modul NusAR disusun atas 3 unit pembelajaran yang saling melengkapi, masing-masing terdiri atas 3 level bertahap:'),
        _gap(24),
        const DocTable(
          minWidth: 620,
          stripe: false,
          fontSize: 14,
          widths: {0: FixedColumnWidth(64), 1: FlexColumnWidth(1.4), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1), 4: FlexColumnWidth(1)},
          header: [
            DocCell('Unit', center: true),
            DocCell('Judul Unit'),
            DocCell('Level 1', center: true, background: Color(0xFF3B91CA)),
            DocCell('Level 2', center: true, background: Color(0xFFE98608)),
            DocCell('Level 3', center: true, background: Color(0xFF5EA138)),
          ],
          rows: [
            [
              DocCell('1', center: true, big: true, bold: true),
              DocCell('Numerasi Dasar', sub: '"Bilangan & Berhitung di Kenjeran"', bold: true, color: Tw.blue900),
              DocCell('**Bilangan**', sub: '(Kampung Nelayan Kenjeran)', center: true),
              DocCell('**Operasi Hitung**', sub: '(Pasar Ikan Kenjeran)', center: true),
              DocCell('**Berhitung Berkelompok**', sub: '(Batik Semanggi)', center: true),
            ],
            [
              DocCell('2', center: true, big: true, bold: true),
              DocCell('Ruang & Waktu', sub: '"Menyusuri Peneleh, Menuju Tugu Pahlawan"', bold: true, color: Tw.blue900),
              DocCell('**Konsep Ruang**', sub: '(Kampung Peneleh)', center: true),
              DocCell('**Konsep Waktu**', sub: '(Tugu Pahlawan)', center: true),
              DocCell('**Mengurutkan Peristiwa**', sub: '(Tugu Pahlawan)', center: true),
            ],
            [
              DocCell('3', center: true, big: true, bold: true),
              DocCell('Mitigasi Bencana', sub: '"Siaga Bencana Pesisir Kenjeran"', bold: true, color: Tw.blue900),
              DocCell('**Evakuasi Virtual**', sub: '(Gempa & Tsunami)', center: true),
              DocCell('**Jalur Aman**', sub: '(Banjir Rob)', center: true),
              DocCell('**Respon Preventif**', sub: '(Kebakaran)', center: true),
            ],
          ],
        ),
        _gap(24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Tw.blue50,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
            border: Border(left: BorderSide(color: Tw.blue400, width: 4)),
          ),
          child: const Md(
            'Setiap level dibangun di atas tiga lapisan yang sama: konten Ethno-STEAM (materi + konteks budaya), pendekatan __deep learning__ (aktivitas bermakna & bertahap), dan visualisasi AR (objek 3D interaktif). Siswa disarankan menyelesaikan level secara berurutan dalam satu unit sebelum berpindah ke unit berikutnya.',
            style: TextStyle(fontSize: 14, height: 1.6, color: Tw.gray700),
            align: TextAlign.start,
          ),
        ),
      ],
  5: () {
    const tones = [Tw.blue50, Tw.orange50, Tw.green50];
    const rows = [
      (1, 1, 'Siswa mampu membilang benda konkret 1–15 dan membandingkan dua kuantitas'),
      (1, 2, 'Siswa memahami penjumlahan dan pengurangan sebagai proses konkret'),
      (1, 3, 'Siswa mengenal konsep berhitung berkelompok (kelompok isi 4) sebagai dasar penjumlahan berulang'),
      (2, 1, 'Siswa mengenal konsep ruang (arah, posisi) dan mampu mengikuti navigasi sederhana'),
      (2, 2, 'Siswa mengenal konsep waktu (bagian hari: pagi–siang–sore–malam)'),
      (2, 3, 'Siswa mampu mengurutkan peristiwa (sebelum–sesudah) menggunakan kartu bergambar'),
      (3, 1, 'Siswa mampu mengenali tanda bahaya gempa/tsunami dan mempraktikkan langkah evakuasi dasar'),
      (3, 2, 'Siswa mampu mengidentifikasi jalur aman saat banjir rob dan menghindari titik berbahaya'),
      (3, 3, 'Siswa mengenal tindakan pencegahan kebakaran dan langkah kesiapsiagaan umum'),
    ];
    return [
      DocTable(
        widths: const {0: FixedColumnWidth(76), 1: FixedColumnWidth(64), 2: FlexColumnWidth()},
        header: const [DocCell('Unit', center: true), DocCell('Level', center: true), DocCell('Capaian Pembelajaran')],
        rowColors: [for (final r in rows) tones[r.$1 - 1]],
        rows: [
          for (final (u, l, text) in rows)
            [
              DocCell('Unit $u', center: true, bold: true, color: Tw.gray700),
              DocCell('Lvl $l', center: true, bold: true, color: Tw.gray600),
              DocCell(text, color: Tw.gray800),
            ],
        ],
      ),
    ];
  },
  6: () => [
        const Md('Secara umum, E-Modul ini bertujuan agar siswa tunagrahita:'),
        _gap(),
        const NumberedList([
          'Memiliki kemampuan literasi digital-numerasi dasar yang dapat diterapkan dalam kehidupan sehari-hari.',
          'Memiliki kesiapsiagaan dan pengetahuan dasar mitigasi bencana yang relevan dengan lingkungan tempat tinggalnya.',
          'Mengenal dan menghargai kekayaan budaya lokal Surabaya sebagai bagian dari proses belajar.',
          'Belajar melalui pengalaman yang konkret, menyenangkan, dan bebas dari tekanan atau rasa gagal.',
          'Mendapatkan pendampingan yang terukur dari guru dan orang tua berdasarkan data perkembangan yang tercatat di setiap level.',
        ], gap: 16, style: TextStyle(fontSize: 18, height: 1.6, color: Tw.gray700, fontWeight: FontWeight.w500)),
      ],
};
