/// Unit 3 · Level 3 — "Detektif Api & Tas Siaga" (Respon Preventif)
/// Indikator: menunjukkan minimal 2 sumber bahaya kebakaran & menyusun tas siaga.
///
/// Catatan keselamatan konten: anak TIDAK diajak memegang kabel/kompor atau
/// memadamkan api sendiri. Tindakan anak = melapor ke orang dewasa, keluar,
/// dan menuju titik kumpul; pemadaman dicontohkan oleh orang dewasa.
///
/// Ronde 1  Detektif Api : temukan 3 sumber bahaya di dapur.
/// Ronde 2  Kalau Ada Api: pilih tindakan aman (lapor → keluar → titik kumpul).
/// Ronde 3  Tas Siaga    : masukkan 4 barang penting ke tas siaga.
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/scoring.dart';
import '../game/art.dart';
import '../game/game_shell.dart';
import '../game/mechanics.dart';
import '../game/round_api.dart';
import '../game/scenery.dart';
import '../game/theme.dart';
import '../game/widgets.dart';
import '../services/sfx.dart';
import 'common.dart';

Widget _svg(String body, String viewBox, {BoxFit fit = BoxFit.contain}) =>
    SvgPicture.string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$body</svg>', fit: fit, excludeFromSemantics: true);

// ---------------------------------------------------------------------------
// Ilustrasi dapur
// ---------------------------------------------------------------------------

class Kitchen extends StatelessWidget {
  const Kitchen({super.key});

  @override
  Widget build(BuildContext context) {
    final b = StringBuffer('<rect width="160" height="100" fill="#f6eddc"/><g stroke="#e7dcc6" stroke-width=".6">');
    for (var i = 0; i < 16; i++) {
      b.write('<line x1="${i * 10}" y1="0" x2="${i * 10}" y2="62"/>');
    }
    b
      ..write('</g>')
      ..write('<rect x="20" y="8" width="26" height="20" rx="2" fill="#bfe6ff" stroke="#8a6d4a" stroke-width="1.6"/>')
      ..write('<line x1="33" y1="8" x2="33" y2="28" stroke="#8a6d4a" stroke-width="1.2"/>')
      ..write('<rect x="0" y="52" width="62" height="10" fill="#c08a55"/><rect x="0" y="62" width="62" height="16" fill="#a06d3c"/>')
      ..write('<rect y="78" width="160" height="22" fill="#d8c3a0"/><g stroke="#c7ae86" stroke-width=".6">');
    for (var i = 0; i < 9; i++) {
      b.write('<line x1="${i * 20}" y1="78" x2="${i * 20 - 8}" y2="100"/>');
    }
    b.write('</g>');
    return _svg(b.toString(), '0 0 160 100', fit: BoxFit.fill);
  }
}

class Stove extends StatelessWidget {
  const Stove({super.key});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          _svg(
            '<rect x="6" y="40" width="88" height="20" rx="4" fill="#374151"/>'
            '<rect x="18" y="34" width="26" height="7" rx="2" fill="#6b7280"/><rect x="56" y="34" width="26" height="7" rx="2" fill="#6b7280"/>'
            '<circle cx="24" cy="50" r="4" fill="#d1d5db"/><circle cx="76" cy="50" r="4" fill="#d1d5db"/>',
            '0 0 100 80',
          ),
          Bob(
            amplitude: 2,
            child: _svg(
              '<path d="M31 34 C22 22 30 12 31 4 C36 14 44 18 38 30 C42 26 42 22 41 18 C48 26 44 34 38 34 Z" fill="#f97316"/>'
              '<path d="M32 34 C28 28 32 22 33 16 C36 24 40 28 36 34 Z" fill="#fde047"/>',
              '0 0 100 80',
            ),
          ),
        ],
      );
}

class _Socket extends StatelessWidget {
  const _Socket();

  @override
  Widget build(BuildContext context) {
    const plugs = [(14, 46), (30, 50), (46, 48), (62, 46)];
    const colors = ['#ef4444', '#f59e0b', '#3b82f6', '#10b981'];
    final b = StringBuffer('<rect x="18" y="8" width="44" height="34" rx="5" fill="#f9fafb" stroke="#9ca3af" stroke-width="2.5"/>'
        '<circle cx="32" cy="25" r="5" fill="#6b7280"/><circle cx="48" cy="25" r="5" fill="#6b7280"/>');
    for (final (i, (x, y)) in plugs.indexed) {
      b
        ..write('<rect x="$x" y="$y" width="12" height="14" rx="3" fill="${colors[i]}"/>')
        ..write('<path d="M${x + 6} ${y + 14} q${i.isOdd ? 8 : -8} 10 0 18" fill="none" stroke="#111827" stroke-width="2"/>');
    }
    b.write('<path d="M36 0 l6 8 l-4 0 l6 8" fill="none" stroke="#facc15" stroke-width="3" stroke-linejoin="round"/>');
    return _svg(b.toString(), '0 0 80 80');
  }
}

class _FrayedCable extends StatelessWidget {
  const _FrayedCable();

  @override
  Widget build(BuildContext context) => _svg(
        '<path d="M2 30 Q30 14 46 28" fill="none" stroke="#111827" stroke-width="6" stroke-linecap="round"/>'
        '<path d="M58 28 Q76 40 98 24" fill="none" stroke="#111827" stroke-width="6" stroke-linecap="round"/>'
        '<path d="M46 28 L52 22 M46 28 L53 30 M58 28 L52 24 M58 28 L51 33" stroke="#d97706" stroke-width="2.5" stroke-linecap="round"/>'
        '<path d="M50 8 l5 8 h-4 l5 9" fill="none" stroke="#facc15" stroke-width="3" stroke-linejoin="round"/>',
        '0 0 100 50',
      );
}

class _Matches extends StatelessWidget {
  const _Matches();

  @override
  Widget build(BuildContext context) {
    final b = StringBuffer('<rect x="10" y="22" width="52" height="30" rx="3" fill="#dc2626" stroke="#7f1d1d" stroke-width="2"/>'
        '<rect x="16" y="28" width="40" height="18" rx="2" fill="#fde68a"/>');
    for (var i = 0; i < 3; i++) {
      b.write('<g transform="rotate(${-20 + i * 14} 40 20)"><rect x="38" y="2" width="4" height="26" fill="#f5deb3"/><circle cx="40" cy="3" r="3.5" fill="#b91c1c"/></g>');
    }
    return _svg(b.toString(), '0 0 80 60');
  }
}

class _Fridge extends StatelessWidget {
  const _Fridge();

  @override
  Widget build(BuildContext context) => _svg(
        '<rect x="4" y="2" width="42" height="96" rx="6" fill="#e5f2f9" stroke="#94a3b8" stroke-width="2.5"/>'
        '<line x1="4" y1="38" x2="46" y2="38" stroke="#94a3b8" stroke-width="2.5"/>'
        '<rect x="36" y="14" width="4" height="16" rx="2" fill="#64748b"/><rect x="36" y="46" width="4" height="22" rx="2" fill="#64748b"/>',
        '0 0 50 100',
      );
}

const _spots = [
  Hotspot(
      id: 'kompor',
      hazard: true,
      label: 'Kompor menyala ditinggal',
      x: 4,
      y: 31,
      w: 26,
      h: 30,
      art: Stove(),
      say: 'Betul! Kompor menyala tidak boleh ditinggal. Beri tahu orang dewasa, ya.'),
  Hotspot(
      id: 'stopkontak',
      hazard: true,
      label: 'Stopkontak penuh colokan',
      x: 44,
      y: 18,
      w: 14,
      h: 26,
      art: _Socket(),
      say: 'Betul! Terlalu banyak colokan bisa panas dan terbakar.'),
  Hotspot(
      id: 'kabel',
      hazard: true,
      label: 'Kabel terkelupas',
      x: 56,
      y: 76,
      w: 22,
      h: 14,
      art: _FrayedCable(),
      say: 'Betul! Kabel terkelupas berbahaya. Jangan disentuh, panggil orang dewasa.'),
  Hotspot(
      id: 'korek',
      hazard: true,
      label: 'Korek api di lantai',
      x: 30,
      y: 80,
      w: 12,
      h: 14,
      art: _Matches(),
      say: 'Betul! Korek api bukan mainan. Berikan pada orang dewasa.'),
  Hotspot(id: 'kulkas', hazard: false, label: 'Kulkas', x: 72, y: 14, w: 13, h: 62, art: _Fridge(), say: 'Itu kulkas, aman. Cari sumber bahaya yang lain, ya.'),
  Hotspot(
      id: 'apar',
      hazard: false,
      label: 'Alat pemadam api',
      x: 88,
      y: 50,
      w: 9,
      h: 26,
      art: Emo('🧯'),
      say: 'Itu alat pemadam api untuk orang dewasa. Bukan bahaya. Cari yang lain, ya.'),
  Hotspot(id: 'tanaman', hazard: false, label: 'Tanaman', x: 2, y: 78, w: 10, h: 16, art: Emo('🪴'), say: 'Itu tanaman, aman. Coba cari lagi.'),
  Hotspot(id: 'jam', hazard: false, label: 'Jam dinding', x: 56, y: 2, w: 10, h: 16, art: Emo('🕰️'), say: 'Itu jam dinding, aman. Cari yang berbahaya.'),
];

class BagItem {
  const BagItem(this.id, this.label, this.emoji, {this.need = true, this.why = ''});
  final String id;
  final String label;
  final String emoji;
  final bool need;
  final String why;
}

const _needed = [
  BagItem('senter', 'Senter', '🔦'),
  BagItem('air', 'Air minum', '💧'),
  BagItem('obat', 'Obat & plester', '🩹'),
  BagItem('biskuit', 'Makanan ringan', '🍪'),
  BagItem('jaket', 'Jaket', '🧥'),
];
const _extra = [
  BagItem('bola', 'Bola', '⚽', need: false, why: 'Bola tidak penting saat bencana.'),
  BagItem('tv', 'Televisi', '📺', need: false, why: 'Televisi terlalu berat dan tidak perlu dibawa.'),
  BagItem('gitar', 'Gitar', '🎸', need: false, why: 'Gitar besar dan tidak penting saat bencana.'),
  BagItem('game', 'Mainan game', '🎮', need: false, why: 'Mainan game tidak kita perlukan di pengungsian.'),
];

class _Backpack extends StatelessWidget {
  const _Backpack({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: const Color(0xFFF08A24), borderRadius: BorderRadius.circular(32)),
        child: Icon(Icons.backpack_outlined, size: size * 0.7, color: Colors.white),
      );
}

class Unit3Level3 extends StatelessWidget {
  const Unit3Level3({super.key});

  static List<RoundDef> createRounds() {
    final needed = shuffled(_needed).take(4);
    final extra = shuffled(_extra).take(4);
    final items = shuffled([...needed, ...extra]);
    return [
      RoundDef(id: 'detective', title: 'Detektif Api', build: (api) => DetectiveRound(api: api)),
      RoundDef(id: 'fire', title: 'Kalau Ada Api', build: (api) => FireRound(api: api)),
      RoundDef(id: 'bag', title: 'Tas Siaga', build: (api) => BagRound(api: api, items: items, goal: 4)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      levelId: 'u3-l3',
      mascot: MascotName.ning,
      theme: GameThemes.home,
      scenery: const HomeScenery(),
      cover: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Expanded(child: Stove()),
            const SizedBox(width: 12),
            Expanded(child: LayoutBuilder(builder: (context, box) => Center(child: _Backpack(size: box.biggest.shortestSide)))),
          ],
        ),
      ),
      intro: 'Ayo jadi detektif api! Kita cari benda yang bisa menyebabkan kebakaran, belajar apa yang harus dilakukan, dan menyiapkan tas siaga.',
      createRounds: createRounds,
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 1 — Detektif Api
// ---------------------------------------------------------------------------

class DetectiveRound extends StatefulWidget {
  const DetectiveRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<DetectiveRound> createState() => _DetectiveRoundState();
}

class _DetectiveRoundState extends State<DetectiveRound> with MountMixin {
  @override
  void onMount() => widget.api.instruct('Ayo jadi detektif api! Temukan tiga sumber bahaya kebakaran di dapur ini.');

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: HazardScene(
          api: widget.api,
          spots: _spots,
          required: 3,
          background: const Kitchen(),
          onDone: () => widget.api.complete('Hebat, detektif! Kalau melihat bahaya seperti itu, segera beri tahu orang dewasa.'),
        ),
      );
}

// ---------------------------------------------------------------------------
// Ronde 2 — Kalau Ada Api
// ---------------------------------------------------------------------------

class _Option {
  const _Option(this.id, this.ok, this.label, this.art, [this.why = '']);
  final String id;
  final bool ok;
  final String label;
  final Widget art;
  final String why;
}

class _Question {
  const _Question(this.ask, this.options, this.praise);
  final String ask;
  final List<_Option> options;
  final String praise;
}

const _questions = [
  _Question(
    'Kalau kamu melihat api, apa yang kamu lakukan?',
    [
      _Option('lapor', true, 'Teriak "Api!" dan beri tahu orang dewasa', Emo('📣')),
      _Option('sembunyi', false, 'Bersembunyi di bawah kasur', Emo('🛏️'), 'Bersembunyi membuat kita sulit ditemukan. Lebih baik beri tahu orang dewasa.'),
      _Option('sendiri', false, 'Memadamkan api sendiri', Emo('🪣'), 'Memadamkan api itu tugas orang dewasa. Tugas kita memberi tahu mereka.'),
    ],
    'Betul! Teriak "Api!" dan beri tahu orang dewasa.',
  ),
  _Question(
    'Orang dewasa mengurus apinya. Lalu ke mana kita pergi?',
    [
      _Option('kumpul', true, 'Keluar ke titik kumpul', AssemblyFlag()),
      _Option('mainan', false, 'Kembali mengambil mainan', Emo('🧸'), 'Mainan bisa diganti, kamu tidak. Jangan kembali ke dalam, ya.'),
      _Option('lemari', false, 'Masuk ke dalam lemari', Emo('🚪'), 'Di dalam lemari tidak aman. Ayo keluar rumah ke titik kumpul.'),
    ],
    'Betul! Keluar dengan tenang dan tunggu di titik kumpul.',
  ),
];

class FireRound extends StatefulWidget {
  const FireRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<FireRound> createState() => _FireRoundState();
}

class _FireRoundState extends State<FireRound> with MountMixin {
  int _step = 0;
  late final List<List<_Option>> _options = [for (final q in _questions) shuffled(q.options)];

  @override
  void onMount() => widget.api.instruct(_questions[0].ask);

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final q = _questions[_step];
    final wide = isWide(context);
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GPill(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(q.ask, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          ChoiceGrid<_Option>(
            key: ValueKey(_step),
            api: api,
            options: _options[_step],
            keyOf: (o) => o.id,
            isCorrect: (o) => o.ok,
            wrongText: (o) => o.why,
            labelOf: (o) => o.label,
            cardWidth: wide ? 160 : 128,
            builder: (context, o, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: wide ? 80 : 64, height: wide ? 80 : 64, child: o.art),
                const SizedBox(height: 4),
                Text(o.label, textAlign: TextAlign.center, style: TextStyle(fontSize: wide ? 14 : 12, fontWeight: FontWeight.w800, height: 1.15)),
              ],
            ),
            onCorrect: (_) {
              if (_step == 0) {
                api.good(q.praise).then((_) => api.after(300, () {
                      setState(() => _step = 1);
                      api.instruct(_questions[1].ask);
                    }));
              } else {
                api.complete('${q.praise} Api dipadamkan oleh orang dewasa atau petugas pemadam kebakaran.');
              }
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Tas Siaga
// ---------------------------------------------------------------------------

class BagRound extends StatefulWidget {
  const BagRound({super.key, required this.api, required this.items, required this.goal});
  final RoundApi api;
  final List<BagItem> items;
  final int goal;

  @override
  State<BagRound> createState() => _BagRoundState();
}

class _BagRoundState extends State<BagRound> with MountMixin {
  final List<String> _packed = [];
  String? _bump;
  int _bumpCount = 0;
  bool _done = false;
  late final DndController _dnd = DndController((item, zone) => zone == 'tas' && _pack(item));

  RoundApi get api => widget.api;

  @override
  void onMount() => api.instruct('Siapkan tas siaga bencana! Masukkan ${widget.goal} barang yang penting ke dalam tas.');

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  bool _pack(String id) {
    if (_done) return false;
    final item = widget.items.where((i) => i.id == id).firstOrNull;
    if (item == null || _packed.contains(id)) return false;
    if (!item.need) {
      setState(() {
        _bump = id;
        _bumpCount++;
      });
      api.mistake('${item.why} Pilih barang yang penting, ya.');
      return false;
    }
    setState(() => _packed.add(id));
    api.sfx(Sfx.drop);
    if (_packed.length >= widget.goal) {
      _done = true;
      api.complete('Tas siaga siap! Senter, air, obat, dan makanan sangat berguna saat bencana.');
    } else {
      api.good('${item.label}, betul! Itu penting.');
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final hintId = api.hint ? widget.items.where((i) => i.need && !_packed.contains(i.id)).firstOrNull?.id : null;
    final cardW = wide ? 90.0 : 76.0;
    final cardH = wide ? 104.0 : 92.0;
    final bag = DropZone(
      controller: _dnd,
      id: 'tas',
      label: 'Tas siaga',
      radius: 32,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xCCFFFFFF),
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 6))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _Backpack(size: wide ? 160 : 130),
                Positioned(
                  right: -8,
                  top: -8,
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Text('${_packed.length}/${widget.goal}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40, maxWidth: 170),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final id in _packed)
                    PopIn(key: ValueKey(id), child: SizedBox(width: 36, height: 36, child: Emo(widget.items.firstWhere((i) => i.id == id).emoji))),
                ],
              ),
            ),
            const Text('Tas Siaga', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
    final grid = SizedBox(
      width: cardW * 4 + (wide ? 36 : 24),
      child: Wrap(
        spacing: wide ? 12 : 8,
        runSpacing: wide ? 12 : 8,
        children: [
          for (final item in widget.items)
            if (_packed.contains(item.id))
              Container(
                width: cardW,
                height: cardH,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xB3FFFFFF), width: 4)),
              )
            else
              Shake(
                trigger: _bump == item.id ? _bumpCount : null,
                child: DragItem(
                  key: ValueKey(item.id),
                  controller: _dnd,
                  id: item.id,
                  label: item.label,
                  hint: hintId == item.id,
                  radius: 24,
                  onTap: () => _pack(item.id),
                  child: Container(
                    width: cardW,
                    height: cardH,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [BoxShadow(color: GColors.cardShadow, offset: Offset(0, 5))],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: wide ? 56 : 48, height: wide ? 56 : 48, child: Emo(item.emoji)),
                        Text(item.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(fontSize: wide ? 12 : 11, fontWeight: FontWeight.w800, height: 1.1)),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
    return RoundScroll(
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        children: [bag, SizedBox(width: wide ? 32 : 0, height: wide ? 0 : 16), grid],
      ),
    );
  }
}
