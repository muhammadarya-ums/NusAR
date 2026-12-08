/// Unit 3 · Level 1 — "Siaga Gempa" (Evakuasi Virtual, Gempa & Tsunami)
/// Indikator: sikap aman saat simulasi gempa & memilih jalur ke titik kumpul.
/// Audio & animasi dibuat tenang (tanpa efek menakutkan) sesuai E-Modul O.4.
///
/// Ronde 1  Bumi Bergoyang : pilih sikap paling aman saat gempa.
/// Ronde 2  3 Langkah Aman : susun Merunduk → Berlindung → Berpegangan.
/// Ronde 3  Ke Titik Kumpul: jalan ke bendera di bukit, menjauhi pantai.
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
import 'common.dart';

/// Anak berlindung di bawah meja sambil melindungi kepala.
class TableShelter extends StatelessWidget {
  const TableShelter({super.key});

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
    '<rect x="8" y="34" width="84" height="9" rx="3" fill="#b7793f" stroke="#7a4a1e" stroke-width="2.5"/>'
    '<rect x="14" y="43" width="7" height="48" rx="2" fill="#9a6230"/><rect x="79" y="43" width="7" height="48" rx="2" fill="#9a6230"/>'
    '<circle cx="50" cy="62" r="11" fill="#f2c79b" stroke="#7a4a1e" stroke-width="2"/>'
    '<path d="M38 58 Q50 44 62 58" fill="none" stroke="#2563eb" stroke-width="6" stroke-linecap="round"/>'
    '<path d="M36 90 Q38 72 50 72 Q62 72 64 90 Z" fill="#16a39b"/></svg>',
    excludeFromSemantics: true,
  );
}

class _Room extends StatelessWidget {
  const _Room({required this.shaking});
  final bool shaking;

  @override
  Widget build(BuildContext context) {
    return Quake(
      active: shaking,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
          color: const Color(0xFFFDF6EA),
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              return Stack(
                children: [
                  Positioned(
                    left: w * 0.08,
                    top: h * 0.10,
                    width: w * 0.26,
                    height: h * 0.34,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFBFE6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF8A6D4A), width: 5),
                      ),
                    ),
                  ),
                  Positioned(
                    left: w * 0.44 - 18,
                    top: 0,
                    child: SizedBox(
                      width: 38,
                      height: h * 0.22 + 24,
                      child: Swing(
                        degrees: shaking ? 9 : 0,
                        child: Column(
                          children: [
                            Container(width: 2, height: h * 0.22, color: const Color(0xFF57534E)),
                            Container(
                              width: 36,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: GColors.gold,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(999)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: w * 0.08,
                    top: h * 0.18,
                    width: w * 0.18,
                    height: h * 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFC08A55),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF7A4A1E), width: 4),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < 3; i++)
                            Container(
                              margin: const EdgeInsets.only(left: 4, right: 4, top: 8),
                              height: 8,
                              decoration: BoxDecoration(color: const Color(0x667A4A1E), borderRadius: BorderRadius.circular(4)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: h * 0.24,
                    child: const ColoredBox(color: Color(0xFFE2CFAE)),
                  ),
                  Positioned(
                    left: w * 0.30,
                    bottom: h * 0.12,
                    width: w * 0.40,
                    height: h * 0.36,
                    child: SvgPicture.string(
                      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 60">'
                      '<rect x="4" y="4" width="92" height="10" rx="3" fill="#b7793f" stroke="#7a4a1e" stroke-width="2.5"/>'
                      '<rect x="10" y="14" width="8" height="44" rx="2" fill="#9a6230"/><rect x="82" y="14" width="8" height="44" rx="2" fill="#9a6230"/></svg>',
                      excludeFromSemantics: true,
                    ),
                  ),
                  if (shaking)
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFF08A24), borderRadius: BorderRadius.circular(999)),
                        child: const Text(
                          'Bumi bergoyang…',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class Unit3Level1 extends StatelessWidget {
  const Unit3Level1({super.key});

  static List<RoundDef> createRounds() {
    final map = pickOne(_maps);
    return [
      RoundDef(
        id: 'quake',
        title: 'Bumi Bergoyang',
        build: (api) => QuakeRound(api: api),
      ),
      RoundDef(
        id: 'steps',
        title: '3 Langkah Aman',
        build: (api) => StepsRound(api: api),
      ),
      RoundDef(
        id: 'evac',
        title: 'Ke Titik Kumpul',
        build: (api) => EvacRound(api: api, map: map),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u3-l1',
      mascot: MascotName.ning,
      theme: GameThemes.quake,
      scenery: CoastScenery(),
      cover: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: TableShelter()),
            SizedBox(width: 8),
            Expanded(child: FractionallySizedBox(heightFactor: 0.8, child: AssemblyFlag())),
          ],
        ),
      ),
      intro: 'Kita belajar siaga gempa, yuk! Kalau bumi bergoyang, kita tetap tenang. Ingat langkah aman dan cari bendera hijau titik kumpul.',
      createRounds: createRounds,
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 1 — Bumi Bergoyang
// ---------------------------------------------------------------------------

class _Choice {
  const _Choice(this.id, this.safe, this.label, this.art, this.why);
  final String id;
  final bool safe;
  final String label;
  final Widget art;
  final String why;
}

const _choices = [
  _Choice('meja', true, 'Berlindung di bawah meja', TableShelter(), ''),
  _Choice('jendela', false, 'Berdiri dekat jendela kaca', Emo('🪟'), 'Kaca jendela bisa pecah. Lebih aman berlindung di bawah meja.'),
  _Choice('lari', false, 'Berlari sambil mendorong teman', Emo('🏃'), 'Berlari dan mendorong bisa membuat jatuh. Tetap tenang, ya.'),
];

class QuakeRound extends StatefulWidget {
  const QuakeRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<QuakeRound> createState() => _QuakeRoundState();
}

class _QuakeRoundState extends State<QuakeRound> with MountMixin {
  late final List<_Choice> _options = shuffled(_choices);
  bool _calm = false;

  @override
  void onMount() => widget.api.instruct('Tenang ya. Bumi bergoyang, ada gempa. Apa yang paling aman kita lakukan?');

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final wide = isWide(context);
    final roomW = (MediaQuery.sizeOf(context).width * 0.88).clamp(0, 430).toDouble();
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: roomW,
            height: roomW * 9 / 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8))],
            ),
            child: _Room(shaking: !_calm),
          ),
          const SizedBox(height: 12),
          ChoiceGrid<_Choice>(
            api: api,
            options: _options,
            keyOf: (o) => o.id,
            isCorrect: (o) => o.safe,
            wrongText: (o) => o.why,
            labelOf: (o) => o.label,
            spacing: wide ? 12 : 8,
            cardWidth: wide ? 150 : 118,
            builder: (context, o, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: wide ? 80 : 64, height: wide ? 80 : 64, child: o.art),
                const SizedBox(height: 4),
                Text(
                  o.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: wide ? 14 : 12, fontWeight: FontWeight.w800, height: 1.15),
                ),
              ],
            ),
            onCorrect: (_) {
              setState(() => _calm = true);
              api.complete('Betul! Berlindung di bawah meja yang kuat dan lindungi kepala.');
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 2 — Merunduk, Berlindung, Berpegangan
// ---------------------------------------------------------------------------

class StepsRound extends StatefulWidget {
  const StepsRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<StepsRound> createState() => _StepsRoundState();
}

class _StepsRoundState extends State<StepsRound> with MountMixin {
  // Label kartu tidak memuat nomor urut agar jawaban tidak terbocorkan.
  late final List<SeqCard> _cards = shuffled(const [
    SeqCard(id: 'merunduk', order: 0, label: 'Merunduk', art: Emo('🧎')),
    SeqCard(id: 'berlindung', order: 1, label: 'Berlindung', art: TableShelter()),
    SeqCard(id: 'berpegangan', order: 2, label: 'Berpegangan', art: Emo('✊')),
  ]);

  @override
  void onMount() => widget.api.instruct('Ada tiga langkah aman saat gempa. Susun urutannya! Apa yang kita lakukan pertama?');

  @override
  Widget build(BuildContext context) => RoundScroll(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Center(
      child: SequenceBoard(
        api: widget.api,
        cards: _cards,
        onSolved: () => widget.api.complete('Hebat! Merunduk, berlindung, lalu berpegangan sampai gempa berhenti.'),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Ronde 3 — Ke Titik Kumpul
// ---------------------------------------------------------------------------

// '.' jalan · '^' bukit · '~' laut (bahaya) · 'H' rumah · 'T' pohon · 'S' mulai · 'G' titik kumpul
const _maps = [
  ['TT^^^^G', 'H.H.H.^', '..T....', 'H...H.H', '~~S~~~~'],
  ['G^^^^TT', '^.H.H.H', '....T..', 'H.H...H', '~~~~S~~'],
];

Pos _find(List<String> map, String ch) {
  final r = map.indexWhere((row) => row.contains(ch));
  return Pos(r, map[r].indexOf(ch));
}

class _CoastTile extends StatelessWidget {
  const _CoastTile(this.ch);
  final String ch;

  @override
  Widget build(BuildContext context) {
    return switch (ch) {
      '~' => ColoredBox(
        color: const Color(0xFF5FB6DC),
        child: CustomPaint(painter: _WaterPainter()),
      ),
      '^' || 'G' => ColoredBox(
        color: const Color(0xFF7CC47A),
        child: CustomPaint(painter: _HillPainter()),
      ),
      'H' => const ColoredBox(
        color: Color(0xFFA8D5A2),
        child: Padding(
          padding: EdgeInsets.all(4),
          child: HouseArt(roof: Color(0xFFB45309)),
        ),
      ),
      'T' => const ColoredBox(
        color: Color(0xFFA8D5A2),
        child: Padding(padding: EdgeInsets.all(4), child: TreeArt()),
      ),
      _ => Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE9DCC0),
          border: Border.all(color: const Color(0x59FFFFFF), width: 2),
        ),
      ),
    };
  }
}

class _WaterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x73FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var y = 10.0; y < size.height; y += 14) {
      for (var x = 0.0; x < size.width; x += 22) {
        canvas.drawArc(Rect.fromLTWH(x + 4, y - 4, 14, 8), 3.4, 2.6, false, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x2EFFFFFF);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += 16) {
      for (var x = 0.0; x < size.width; x += 16) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + 8, y)
            ..lineTo(x, y + 8)
            ..close(),
          paint,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EvacRound extends StatefulWidget {
  const EvacRound({super.key, required this.api, required this.map});
  final RoundApi api;
  final List<String> map;

  @override
  State<EvacRound> createState() => _EvacRoundState();
}

class _EvacRoundState extends State<EvacRound> with MountMixin {
  @override
  void onMount() => widget.api.instruct('Gempa sudah berhenti. Ayo keluar dengan tenang menuju bendera hijau di bukit. Jauhi pantai, ya!');

  CellCheck _check(Pos p) => switch (widget.map[p.r][p.c]) {
    '~' => const CellDanger('Itu ke arah laut. Setelah gempa, jauhi pantai dan cari tempat yang tinggi.'),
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
          cellBuilder: (p) => _CoastTile(map[p.r][p.c]),
          goalNode: const AssemblyFlag(),
          player: const MascotToken(who: MascotName.ning, ring: Color(0xFFF08A24)),
          onArrive: () => widget.api.complete('Kita sampai di titik kumpul! Di sini aman. Tunggu bersama guru dan orang dewasa, ya.'),
        ),
      ),
    );
  }
}
