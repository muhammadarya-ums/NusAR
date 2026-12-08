/// Unit 3 · Level 2 — "Jalur Aman Banjir Rob" (Kenjeran)
/// Indikator: menunjukkan titik berbahaya saat banjir rob & memilih jalur aman.
/// Merah hanya untuk penanda bahaya, hijau untuk aman (konsisten, E-Modul O.2).
///
/// Ronde 1  Titik Bahaya : temukan 3 titik bahaya di jalan yang tergenang.
/// Ronde 2  Pilih Aman   : pilih jalan & tindakan yang aman.
/// Ronde 3  Ke Posko     : jalan ke posko pengungsian lewat jalan yang kering.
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
import 'common.dart';

Widget _svg(String body, String viewBox, {BoxFit fit = BoxFit.contain}) =>
    SvgPicture.string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$body</svg>', fit: fit, excludeFromSemantics: true);

// ---------------------------------------------------------------------------
// Ilustrasi
// ---------------------------------------------------------------------------

class FloodStreet extends StatelessWidget {
  const FloodStreet({super.key});

  @override
  Widget build(BuildContext context) {
    final waves = StringBuffer();
    for (final (i, y) in const [62, 72, 82, 92].indexed) {
      waves.write('<path d="M${i.isOdd ? -8 : 0} $y q8 -3 16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0" '
          'fill="none" stroke="#ffffff" stroke-opacity=".45" stroke-width="1.2"/>');
    }
    return _svg(
      '<rect width="160" height="100" fill="#c9dbe8"/>'
      '<g fill="#9fb7c9"><path d="M0 58 V30 L14 20 L28 30 V58 Z"/><rect x="30" y="34" width="24" height="24"/>'
      '<path d="M96 58 V32 L110 22 L124 32 V58 Z"/><rect x="126" y="36" width="34" height="22"/></g>'
      '<rect y="54" width="160" height="46" fill="#5b9cc4" fill-opacity=".85"/>$waves',
      '0 0 160 100',
      fit: BoxFit.fill,
    );
  }
}

class _FallenWire extends StatelessWidget {
  const _FallenWire();

  @override
  Widget build(BuildContext context) => _svg(
        '<rect x="22" y="4" width="7" height="92" rx="2" fill="#6b7280"/><rect x="10" y="10" width="32" height="5" rx="2" fill="#4b5563"/>'
        '<path d="M40 13 Q52 40 44 70 Q40 84 50 92" fill="none" stroke="#111827" stroke-width="3.5" stroke-linecap="round"/>'
        '<path d="M44 74 l6 -8 l-2 7 l6 -2 l-8 10 l2 -7 z" fill="#facc15" stroke="#a16207" stroke-width="1"/>',
        '0 0 60 100',
      );
}

class _Whirl extends StatelessWidget {
  const _Whirl();

  @override
  Widget build(BuildContext context) => _svg(
        '<ellipse cx="50" cy="30" rx="44" ry="22" fill="#2f6f99" fill-opacity=".8"/>'
        '<path d="M50 30 m-30 0 a30 14 0 1 1 30 14 a20 9 0 1 1 -14 -9 a10 5 0 1 1 10 4" fill="none" stroke="#e0f2fe" stroke-width="3" stroke-linecap="round"/>',
        '0 0 100 60',
      );
}

class _Current extends StatelessWidget {
  const _Current();

  @override
  Widget build(BuildContext context) {
    final b = StringBuffer('<g fill="none" stroke="#e0f2fe" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">');
    for (final y in const [14, 30, 46]) {
      b.write('<path d="M6 $y q12 -8 24 0 t24 0 t24 0"/><path d="M80 ${y - 6} l10 6 l-10 6"/>');
    }
    b.write('</g>');
    return _svg(b.toString(), '0 0 100 60');
  }
}

class _StiltHouse extends StatelessWidget {
  const _StiltHouse();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            const Expanded(flex: 3, child: HouseArt(roof: Color(0xFF0F766E), door: Color(0xFFB45309))),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: box.maxWidth * 0.22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [for (var i = 0; i < 3; i++) Container(width: box.maxWidth * 0.056, color: const Color(0xFF7A4A1E))],
                ),
              ),
            ),
          ],
        ),
      );
}

const _spots = [
  Hotspot(
      id: 'kabel',
      hazard: true,
      label: 'Kabel listrik jatuh ke air',
      x: 4,
      y: 12,
      w: 14,
      h: 66,
      art: _FallenWire(),
      say: 'Betul! Kabel listrik di air sangat berbahaya. Jangan didekati, beri tahu orang dewasa.'),
  Hotspot(
      id: 'got',
      hazard: true,
      label: 'Lubang got tertutup air',
      x: 40,
      y: 72,
      w: 18,
      h: 18,
      art: _Whirl(),
      say: 'Betul! Ada lubang got di bawah air. Kita bisa terperosok.'),
  Hotspot(
      id: 'arus',
      hazard: true,
      label: 'Arus air yang deras',
      x: 66,
      y: 58,
      w: 20,
      h: 16,
      art: _Current(),
      say: 'Betul! Arus air yang deras bisa menyeret kita.'),
  Hotspot(
      id: 'rumah',
      hazard: false,
      label: 'Rumah panggung',
      x: 78,
      y: 10,
      w: 18,
      h: 44,
      art: _StiltHouse(),
      say: 'Itu rumah panggung, aman dari air. Cari yang berbahaya, ya.'),
  Hotspot(
      id: 'perahu',
      hazard: false,
      label: 'Perahu tim penolong',
      x: 22,
      y: 50,
      w: 14,
      h: 18,
      art: Emo('🚣'),
      say: 'Itu perahu tim penolong. Mereka membantu kita. Cari yang lain, ya.'),
  Hotspot(id: 'pohon', hazard: false, label: 'Pohon', x: 48, y: 14, w: 14, h: 40, art: TreeArt(), say: 'Itu pohon. Coba cari yang berbahaya.'),
];

class Unit3Level2 extends StatelessWidget {
  const Unit3Level2({super.key});

  static List<RoundDef> createRounds() {
    final map = pickOne(_maps);
    final dryFirst = randDouble() < 0.5;
    return [
      RoundDef(id: 'hunt', title: 'Titik Bahaya', build: (api) => HuntRound(api: api)),
      RoundDef(id: 'choose', title: 'Pilih yang Aman', build: (api) => ChooseRound(api: api, dryFirst: dryFirst)),
      RoundDef(id: 'posko', title: 'Ke Posko', build: (api) => PoskoRound(api: api, map: map)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u3-l2',
      mascot: MascotName.cak,
      theme: GameThemes.flood,
      scenery: RainScenery(),
      cover: FloodStreet(),
      intro: 'Di pesisir Kenjeran, air laut kadang naik ke jalan. Namanya banjir rob. Ayo belajar mengenali bahaya dan memilih jalur yang aman!',
      createRounds: createRounds,
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 1 — Titik Bahaya
// ---------------------------------------------------------------------------

class HuntRound extends StatefulWidget {
  const HuntRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<HuntRound> createState() => _HuntRoundState();
}

class _HuntRoundState extends State<HuntRound> with MountMixin {
  @override
  void onMount() => widget.api.instruct('Air laut naik ke jalan. Ini namanya banjir rob. Ketuk tiga hal yang berbahaya!');

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: HazardScene(
          api: widget.api,
          spots: _spots,
          required: 3,
          background: const FloodStreet(),
          onDone: () => widget.api.complete('Hebat! Kamu menemukan semua titik bahaya. Kita harus menjauhinya.'),
        ),
      );
}

// ---------------------------------------------------------------------------
// Ronde 2 — Pilih yang Aman
// ---------------------------------------------------------------------------

class _RoadPicture extends StatelessWidget {
  const _RoadPicture({required this.flooded});
  final bool flooded;

  @override
  Widget build(BuildContext context) {
    final body = flooded
        ? '<path d="M0 80 L40 34 L80 34 L120 80 Z" fill="#8a8f98"/>'
            '<rect y="44" width="120" height="36" fill="#5b9cc4" fill-opacity=".9"/>'
            '<path d="M0 52 q10 -4 20 0 t20 0 t20 0 t20 0 t20 0 t20 0" fill="none" stroke="#e0f2fe" stroke-width="2"/>'
            '<path d="M0 64 q10 -4 20 0 t20 0 t20 0 t20 0 t20 0 t20 0" fill="none" stroke="#e0f2fe" stroke-width="2"/>'
            '<rect x="88" y="30" width="5" height="22" fill="#6b7280"/><rect x="82" y="22" width="18" height="10" rx="2" fill="#fff" stroke="#6b7280"/>'
        : '<path d="M0 80 L44 30 L76 30 L120 80 Z" fill="#9ca3af"/>'
            '<path d="M60 32 L60 80" stroke="#fff" stroke-width="2" stroke-dasharray="5 5"/>'
            '<rect x="0" y="66" width="120" height="14" fill="#5b9cc4" fill-opacity=".5"/>'
            '<circle cx="16" cy="44" r="10" fill="#4cb85a"/><circle cx="104" cy="44" r="10" fill="#4cb85a"/>';
    return ClipRRect(borderRadius: BorderRadius.circular(16), child: _svg('<rect width="120" height="80" fill="#cfe3ef"/>$body', '0 0 120 80', fit: BoxFit.cover));
  }
}

class _Action {
  const _Action(this.id, this.safe, this.label, this.emoji, this.why);
  final String id;
  final bool safe;
  final String label;
  final String emoji;
  final String why;
}

const _actions = [
  _Action('tinggi', true, 'Pergi ke tempat tinggi bersama orang dewasa', '⛰️', ''),
  _Action('main', false, 'Bermain air banjir', '🤽', 'Air banjir kotor dan bisa ada arus. Jangan bermain di air banjir, ya.'),
  _Action('mainan', false, 'Berenang mengambil mainan', '🧸', 'Mainan bisa diambil nanti. Keselamatan kita lebih penting.'),
];

class ChooseRound extends StatefulWidget {
  const ChooseRound({super.key, required this.api, required this.dryFirst});
  final RoundApi api;
  final bool dryFirst;

  @override
  State<ChooseRound> createState() => _ChooseRoundState();
}

class _ChooseRoundState extends State<ChooseRound> with MountMixin {
  int _step = 0;
  late final List<_Action> _shuffledActions = shuffled(_actions);

  @override
  void onMount() => widget.api.instruct('Kita mau pulang. Jalan mana yang aman dilewati?');

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final wide = isWide(context);
    if (_step == 0) {
      final roads = widget.dryFirst ? const [false, true] : const [true, false];
      final w = (MediaQuery.sizeOf(context).width * 0.42).clamp(0, 240).toDouble();
      return RoundScroll(
        child: ChoiceGrid<bool>(
          key: const ValueKey('road'),
          api: api,
          options: roads,
          keyOf: (flooded) => flooded,
          isCorrect: (flooded) => !flooded,
          spacing: 16,
          cardWidth: w,
          cardHeight: w * 2 / 3,
          cardPadding: const EdgeInsets.all(6),
          wrongText: (_) => 'Jalan itu tergenang air. Kita tidak tahu ada lubang atau tidak. Pilih jalan yang kering.',
          labelOf: (flooded) => flooded ? 'Jalan tergenang air' : 'Jalan yang lebih tinggi dan kering',
          builder: (context, flooded, _) => _RoadPicture(flooded: flooded),
          onCorrect: (_) => api.good('Betul! Jalan yang lebih tinggi dan kering lebih aman.').then((_) => api.after(300, () {
                setState(() => _step = 1);
                api.instruct('Air terus naik. Apa yang sebaiknya kita lakukan?');
              })),
        ),
      );
    }
    return RoundScroll(
      child: ChoiceGrid<_Action>(
        key: const ValueKey('action'),
        api: api,
        options: _shuffledActions,
        keyOf: (o) => o.id,
        isCorrect: (o) => o.safe,
        wrongText: (o) => o.why,
        labelOf: (o) => o.label,
        cardWidth: wide ? 160 : 128,
        builder: (context, o, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: wide ? 80 : 64, height: wide ? 80 : 64, child: Emo(o.emoji)),
            const SizedBox(height: 4),
            Text(o.label, textAlign: TextAlign.center, style: TextStyle(fontSize: wide ? 14 : 12, fontWeight: FontWeight.w800, height: 1.15)),
          ],
        ),
        onCorrect: (_) => api.complete('Betul! Pergi ke tempat yang tinggi bersama orang dewasa.'),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Ke Posko
// ---------------------------------------------------------------------------

// '.' jalan kering · '~' air dalam (bahaya) · 'H' rumah · 'T' pohon · 'S' mulai · 'G' posko
const _maps = [
  ['S.~~TH', 'H.~.HT', 'T...~~', 'H~~.~H', 'TH~..G'],
  ['HT~~.G', 'S.~T.H', 'H..~.T', 'T~...~', 'HT~~~H'],
];

Pos _find(List<String> map, String ch) {
  final r = map.indexWhere((row) => row.contains(ch));
  return Pos(r, map[r].indexOf(ch));
}

class _FloodTile extends StatelessWidget {
  const _FloodTile(this.ch);
  final String ch;

  @override
  Widget build(BuildContext context) => switch (ch) {
        '~' => ColoredBox(color: const Color(0xFF4F93BD), child: CustomPaint(painter: _RipplePainter())),
        'H' => const ColoredBox(color: Color(0xFF9CC8A0), child: Padding(padding: EdgeInsets.all(4), child: HouseArt(roof: Color(0xFF475569)))),
        'T' => const ColoredBox(color: Color(0xFF9CC8A0), child: Padding(padding: EdgeInsets.all(4), child: TreeArt())),
        _ => Container(decoration: BoxDecoration(color: const Color(0xFFD6D0C4), border: Border.all(color: const Color(0x66FFFFFF), width: 2))),
      };
}

class _RipplePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var y = 9.0; y < size.height; y += 12) {
      for (var x = 0.0; x < size.width; x += 20) {
        canvas.drawArc(Rect.fromLTWH(x + 4, y - 4, 12, 8), 3.4, 2.6, false, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PoskoRound extends StatefulWidget {
  const PoskoRound({super.key, required this.api, required this.map});
  final RoundApi api;
  final List<String> map;

  @override
  State<PoskoRound> createState() => _PoskoRoundState();
}

class _PoskoRoundState extends State<PoskoRound> with MountMixin {
  @override
  void onMount() => widget.api.instruct('Ayo ke posko pengungsian! Lewati jalan yang kering saja, jangan masuk ke air yang dalam.');

  CellCheck _check(Pos p) => switch (widget.map[p.r][p.c]) {
        '~' => const CellDanger('Airnya dalam di sana. Cari jalan yang kering, ya.'),
        'H' || 'T' => const CellWall(),
        _ => const CellOk(),
      };

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Center(
        child: GridMaze(
          api: widget.api,
          rows: map.length,
          cols: map[0].length,
          start: _find(map, 'S'),
          goal: _find(map, 'G'),
          check: _check,
          cellBuilder: (p) => _FloodTile(map[p.r][p.c]),
          goalNode: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              const Emo('⛺'),
              Positioned(
                top: -4,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: const Color(0xFF16A34A), borderRadius: BorderRadius.circular(4)),
                    child: const Text('POSKO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          player: const MascotToken(ring: Color(0xFF2F80ED)),
          onArrive: () => widget.api.complete('Sampai di posko! Di sini kita aman dan kering.'),
        ),
      ),
    );
  }
}
