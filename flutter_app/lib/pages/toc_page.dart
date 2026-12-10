import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/store.dart';
import '../ui/shell.dart';
import '../ui/tw.dart';

class _Row {
  const _Row(this.page, this.name, this.sub, this.route);
  final String page;
  final String name;
  final String sub;
  final String? route;
}

const _introRows = [
  _Row('1', 'Kata Pengantar', 'Pengenalan E-Modul NusAR', Routes.pendahuluan),
  _Row('2', 'Pendahuluan & Identitas', 'Sasaran dan pendekatan modul', Routes.pendahuluan),
  _Row('3', 'Petunjuk Penggunaan', 'Panduan untuk guru & orang tua', Routes.pendahuluan),
  _Row('4', 'Peta Konsep', 'Alur 3 unit pembelajaran', Routes.pendahuluan),
  _Row('5', 'Capaian Pembelajaran', 'Target kompetensi tiap level', Routes.pendahuluan),
  _Row('6', 'Tujuan Pembelajaran', 'Manfaat literasi & mitigasi', Routes.pendahuluan),
];

const _stageRows = [
  _Row('7–10', 'Unit 1: Numerasi Dasar', 'Bilangan & Berhitung di Kenjeran', '/stage1'),
  _Row('11–13', 'Unit 2: Ruang & Waktu', 'Menyusuri Peneleh, Menuju Tugu Pahlawan', '/stage2'),
  _Row('14–16', 'Unit 3: Mitigasi Bencana', 'Siaga Bencana Pesisir Kenjeran', '/stage3'),
  _Row('17–19', 'Rangkuman & Lampiran', 'Lembar observasi dan glosarium', Routes.rangkuman),
];

const _closingRows = [_Row('20', 'Kerja Bagus!', 'Kamu berhasil menyelesaikannya!', null)];

enum _Tone { blue, green, orange }

/// Nomor halaman dari teks "7–10" atau "3".
List<int> parsePages(String page) {
  final parts = page.split(RegExp('[-–]')).map((s) => int.tryParse(s.trim())).toList();
  if (parts.length == 2 && parts[0] != null && parts[1] != null) {
    return [for (var i = parts[0]!; i <= parts[1]!; i++) i];
  }
  final single = parts.first;
  return single == null ? const [] : [single];
}

class TocPage extends StatelessWidget {
  const TocPage({super.key});

  void _open(BuildContext context, _Row row) {
    final store = AppStore.instance;
    store.markTocPages(parsePages(row.page));
    if (store.state.isLoggedIn) store.addHistory(row.name);
    final route = row.route;
    if (route != null) AppNav.push(context, route);
  }

  @override
  Widget build(BuildContext context) {
    // Lebar di dalam area aman (ponsel lanskap punya poni di kiri/kanan).
    final width = MediaQuery.sizeOf(context).width - MediaQuery.paddingOf(context).horizontal;
    final phone = width < 620;
    final mid = width < 900;
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!phone)
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(width: 78, child: _HeadCell('Hal')),
                SizedBox(width: 4),
                Expanded(child: _HeadCell('Judul Halaman')),
                SizedBox(width: 4),
                SizedBox(width: 90, child: _HeadCell('Ikon')),
              ],
            ),
          ),
        _Section(title: 'Bagian 1', tone: _Tone.blue, icon: Icons.menu_book_outlined, rows: _introRows, phone: phone, onTap: (r) => _open(context, r)),
        _Section(title: 'Bagian 2', tone: _Tone.green, icon: Icons.circle_outlined, rows: _stageRows, phone: phone, onTap: (r) => _open(context, r)),
        _Section(title: 'Bagian 3', tone: _Tone.orange, icon: Icons.star_outline_rounded, rows: _closingRows, phone: phone, onTap: (r) => _open(context, r)),
      ],
    );

    Widget layout;
    if (phone) {
      layout = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [const _Mascot(portrait: true), const SizedBox(height: 16), main, const SizedBox(height: 16), const _ProgressPanel(columns: 5, button: 42)],
      );
    } else if (mid) {
      layout = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: SizedBox(width: 420, child: _Mascot(portrait: false))),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: main), const SizedBox(width: 16), const SizedBox(width: 145, child: _ProgressPanel(columns: 2, button: 36))],
          ),
        ],
      );
    } else {
      layout = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 220, child: _Mascot(portrait: false)),
          const SizedBox(width: 16),
          Expanded(child: main),
          const SizedBox(width: 16),
          const SizedBox(width: 160, child: _ProgressPanel(columns: 2, button: 36)),
        ],
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFA),
      drawer: const Drawer(width: 260, backgroundColor: Color(0xFFF0FAF7), child: SideMenu(active: 'Modules', inDrawer: true)),
      body: CustomPaint(
        painter: phone ? null : _EdgePainter(),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(phone ? 20 : (width * 0.05).clamp(16, 70), phone ? 12 : 18, phone ? 20 : (width * 0.05).clamp(16, 70), 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_Header(phone: phone, showBrand: !mid), const SizedBox(height: 22), layout],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Garis batik biru-oranye di tepi kiri & kanan (desktop/tablet).
class _EdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final navy = Paint()..color = Brand.tocNavy;
    final orange = Paint()..color = Brand.tocOrange;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, 5, size.height), navy)
      ..drawRect(Rect.fromLTWH(12, 0, 4, size.height), orange)
      ..drawRect(Rect.fromLTWH(size.width - 5, 0, 5, size.height), navy)
      ..drawRect(Rect.fromLTWH(size.width - 16, 0, 4, size.height), orange);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Header extends StatelessWidget {
  const _Header({required this.phone, required this.showBrand});
  final bool phone;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final progress = ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final done = AppStore.instance.profile.tocPages.length;
        return Semantics(
          label: '$done dari 20 halaman dipelajari',
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$done', style: TextStyle(fontSize: phone ? 20 : 28, fontWeight: FontWeight.w800, color: Brand.tocNavy, height: 1.1)),
                Text('dari 20 halaman', style: TextStyle(fontSize: phone ? 10 : 12, color: Brand.tocNavy)),
              ],
            ),
          ),
        );
      },
    );
    final pill = Container(
      padding: EdgeInsets.symmetric(horizontal: phone ? 8 : 22, vertical: 10),
      decoration: BoxDecoration(border: Border.all(color: Brand.tocNavy, width: 3), borderRadius: BorderRadius.circular(28)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_outlined, size: phone ? 20 : 30, color: Brand.tocNavy),
          SizedBox(width: phone ? 6 : 15),
          Flexible(
            child: Semantics(
              header: true,
              child: Text.rich(
                const TextSpan(children: [
                  TextSpan(text: 'E-Modul NusAR '),
                  TextSpan(text: 'Daftar Isi', style: TextStyle(fontWeight: FontWeight.w900)),
                ]),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: phone ? 20 : 32, fontWeight: FontWeight.w700, color: Brand.tocNavy, height: 1.1),
              ),
            ),
          ),
          SizedBox(width: phone ? 6 : 15),
          Icon(Icons.menu_book_outlined, size: phone ? 20 : 30, color: Brand.tocNavy),
        ],
      ),
    );
    final menu = Tap(
      semanticLabel: 'Buka menu',
      onTap: () => Scaffold.of(context).openDrawer(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: const Color(0xFFEAF5FC), borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.menu_rounded, color: Brand.tocNavy, size: 24),
      ),
    );
    if (phone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [menu, const Spacer(), progress]),
          const SizedBox(height: 10),
          pill,
        ],
      );
    }
    return Row(
      children: [
        menu,
        if (showBrand) ...[const SizedBox(width: 22), const BrandLogo(size: 31, mark: false)],
        SizedBox(width: showBrand ? 22 : 10),
        Expanded(child: pill),
        SizedBox(width: showBrand ? 22 : 10),
        ConstrainedBox(constraints: const BoxConstraints(minWidth: 100), child: progress),
      ],
    );
  }
}

class _Mascot extends StatelessWidget {
  const _Mascot({required this.portrait});
  final bool portrait;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Image.asset(
        'assets/images/ui/${portrait ? 'main-toc-l' : 'main-toc-p'}.webp',
        fit: BoxFit.cover,
        semanticLabel: 'Belajar bareng Cak dan Ning!',
      ),
    );
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: portrait ? 320 : double.infinity),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), boxShadow: shadowMd),
        child: image,
      ),
    );
  }
}

class _HeadCell extends StatelessWidget {
  const _HeadCell(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Brand.tocNavy, borderRadius: BorderRadius.circular(9)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.tone, required this.icon, required this.rows, required this.phone, required this.onTap});
  final String title;
  final _Tone tone;
  final IconData icon;
  final List<_Row> rows;
  final bool phone;
  final void Function(_Row row) onTap;

  (Color, Color, String) get _colors => switch (tone) {
        _Tone.blue => (Brand.tocBlue, const Color(0xFFEAF5FC), 'Pendahuluan'),
        _Tone.green => (Brand.tocGreen, const Color(0xFFEFF8E9), 'Unit Belajar'),
        _Tone.orange => (Brand.tocOrange, const Color(0xFFFFF5E5), 'Penutup'),
      };

  @override
  Widget build(BuildContext context) {
    final (strong, light, kind) = _colors;
    final label = Container(
      color: strong,
      constraints: BoxConstraints(minHeight: phone ? 72 : 0),
      padding: phone ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12) : const EdgeInsets.all(12),
      child: phone
          ? Row(
              children: [
                Icon(icon, size: 34, color: Colors.white),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text(kind, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 34, color: Colors.white),
                const SizedBox(height: 8),
                Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(kind, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
    );
    final list = Padding(
      padding: EdgeInsets.all(phone ? 6 : 3),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const SizedBox(height: 3),
            _TocRow(row: row, tone: tone, color: strong, phone: phone, onTap: () => onTap(row)),
          ],
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: light, borderRadius: BorderRadius.circular(9)),
      child: phone
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [label, list])
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [SizedBox(width: 112, child: label), const SizedBox(width: 5), Expanded(child: list)],
              ),
            ),
    );
  }
}

class _TocRow extends StatelessWidget {
  const _TocRow({required this.row, required this.tone, required this.color, required this.phone, required this.onTap});
  final _Row row;
  final _Tone tone;
  final Color color;
  final bool phone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final art = switch (tone) {
      _Tone.blue => Icon(Icons.menu_book_outlined, size: 26, color: color),
      _Tone.green => Text('123', style: TextStyle(color: color, fontSize: phone ? 20 : 25, fontWeight: FontWeight.w900)),
      _Tone.orange => Icon(Icons.star_outline_rounded, size: 28, color: color),
    };
    return Tap(
      scale: 0.98,
      semanticLabel: 'Halaman ${row.page}: ${row.name}. ${row.sub}',
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: phone ? 64 : 50),
        padding: phone ? const EdgeInsets.symmetric(horizontal: 8, vertical: 7) : const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: const Color(0xAAFFFFFF), borderRadius: BorderRadius.circular(7)),
        child: Row(
          children: [
            SizedBox(
              width: phone ? 45 : 62,
              child: Text(row.page, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: Brand.tocNavy)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.name, style: TextStyle(fontSize: phone ? 13.5 : 14, fontWeight: FontWeight.w700, color: Brand.tocNavy)),
                  const SizedBox(height: 3),
                  Text(row.sub, style: TextStyle(fontSize: phone ? 11 : 11.5, color: const Color(0xFF5C7282))),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(width: phone ? 34 : 90, child: Center(child: art)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 22, color: Brand.tocNavy),
          ],
        ),
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.columns, required this.button});
  final int columns;
  final double button;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFD9E5E8), width: 2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Brand.tocNavy,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
            child: const Text('Progres 20 Halaman', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          ListenableBuilder(
            listenable: AppStore.instance,
            builder: (context, _) {
              final done = AppStore.instance.profile.tocPages.toSet();
              return Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(builder: (context, box) {
                  final cell = (box.maxWidth - 7 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (var page = 1; page <= 20; page++)
                        SizedBox(
                          width: cell,
                          child: Center(
                            child: Semantics(
                              label: done.contains(page) ? 'Halaman $page selesai' : 'Halaman $page belum dipelajari',
                              child: ExcludeSemantics(
                                child: Container(
                                  width: button,
                                  height: button,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: done.contains(page) ? Brand.tocGreen : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: done.contains(page) ? Brand.tocGreen : Brand.tocBlue, width: 2),
                                  ),
                                  child: done.contains(page)
                                      ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                                      : Text('$page', style: const TextStyle(color: Brand.tocNavy, fontWeight: FontWeight.w800)),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 13),
            child: Text('Sentuh judul bab untuk mulai belajar', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF69808C), fontSize: 12, height: 1.3)),
          ),
        ],
      ),
    );
  }
}
