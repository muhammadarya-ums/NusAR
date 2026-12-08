/// Unit 2 · Level 1 — "Pak Pos Peneleh" (Konsep Ruang, Kampung Peneleh)
/// Indikator: mengikuti instruksi arah sederhana & menemukan rumah sesuai penanda.
///
/// Ronde 1  Ikuti Panah  : berjalan mengikuti panah kuning + suara arah.
/// Ronde 2  Antar Surat  : berjalan hanya dengan instruksi suara (panah = bantuan).
/// Ronde 3  Rumah Mana?  : pilih rumah di kiri/kanan/atas/bawah penanda.
library;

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

// '.' jalan · 'S' mulai · 'G' rumah tujuan · 'H' rumah · 'T' pohon
const _mapsEasy = [
  ['S..TH', 'HT.HT', 'TH..G', 'HTTHT'],
  ['HT..G', 'TH.TH', 'S..HT', 'THTHT'],
];
const _mapsHard = [
  ['HTHTHT', 'S..H.G', 'HT.T.H', 'TH...T', 'HTHTHT'],
  ['THTHTH', 'S...TH', 'HTH.HT', 'G...TH', 'THTHTH'],
];

List<String> _mirror(List<String> map) => [for (final row in map) row.split('').reversed.join()];

Pos _find(List<String> map, String ch) {
  for (var r = 0; r < map.length; r++) {
    final c = map[r].indexOf(ch);
    if (c >= 0) return Pos(r, c);
  }
  throw StateError('Peta tanpa $ch');
}

bool _walkable(List<String> map, Pos p) => '.SG'.contains(map[p.r][p.c]);

List<Dir> routeFor(List<String> map) {
  final start = _find(map, 'S');
  final path = shortestPath(map.length, map[0].length, start, _find(map, 'G'), (p) => _walkable(map, p));
  final dirs = <Dir>[];
  var cur = start;
  for (final p in path) {
    dirs.add(dirBetween(cur, p));
    cur = p;
  }
  return dirs;
}

const _roofs = [Color(0xFFC2410C), Color(0xFF0F766E), Color(0xFF7C3AED), Color(0xFFB91C1C), Color(0xFF1D4ED8)];

class Unit2Level1 extends StatelessWidget {
  const Unit2Level1({super.key});

  static List<RoundDef> createRounds() {
    List<String> flip(List<String> m) => randDouble() < 0.5 ? _mirror(m) : m;
    final easy = flip(pickOne(_mapsEasy));
    final hard = flip(pickOne(_mapsHard));
    final asks = shuffled(Dir.values).take(2).toList();
    return [
      RoundDef(id: 'guided', title: 'Ikuti Panah', build: (api) => MazeRound(api: api, map: easy, guided: true)),
      RoundDef(id: 'voice', title: 'Antar Surat', build: (api) => MazeRound(api: api, map: hard, guided: false)),
      RoundDef(id: 'where', title: 'Rumah Mana?', build: (api) => WhereRound(api: api, asks: asks)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u2-l1',
      mascot: MascotName.cak,
      theme: GameThemes.kampung,
      scenery: KampungScenery(),
      cover: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: AspectRatio(aspectRatio: 1, child: HouseArt(roof: Color(0xFFC2410C)))),
            SizedBox(width: 4),
            Expanded(
              child: Bob(child: AspectRatio(aspectRatio: 1, child: MascotToken(ring: Color(0xFF3B82F6), badge: EnvelopeArt()))),
            ),
            SizedBox(width: 4),
            Expanded(child: AspectRatio(aspectRatio: 1, child: HouseArt(roof: Color(0xFF1D4ED8), flower: true))),
          ],
        ),
      ),
      intro: 'Selamat datang di Kampung Peneleh! Hari ini kamu jadi Pak Pos cilik. Dengarkan arah dengan baik dan antar surat ke rumah yang benar.',
      createRounds: createRounds,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.ch, required this.r, required this.c});
  final String ch;
  final int r;
  final int c;

  @override
  Widget build(BuildContext context) {
    if (ch == 'H' || ch == 'T') {
      return ColoredBox(
        color: const Color(0xFF8FD16A),
        child: CustomPaint(
          painter: _DotsPainter(),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ch == 'H' ? HouseArt(roof: _roofs[(r * 3 + c) % _roofs.length]) : const TreeArt(),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFC9C2B6), border: Border.all(color: const Color(0x59FFFFFF), width: 2)),
      child: const Center(
        child: FractionallySizedBox(
          widthFactor: 0.16,
          heightFactor: 0.16,
          child: DecoratedBox(decoration: BoxDecoration(color: Color(0x80FFFFFF), shape: BoxShape.circle)),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x40FFFFFF);
    for (var y = 5.0; y < size.height; y += 10) {
      for (var x = 5.0; x < size.width; x += 10) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Ronde 1 & 2 — Labirin kampung
// ---------------------------------------------------------------------------

class MazeRound extends StatefulWidget {
  const MazeRound({super.key, required this.api, required this.map, required this.guided});
  final RoundApi api;
  final List<String> map;
  final bool guided;

  @override
  State<MazeRound> createState() => _MazeRoundState();
}

class _MazeRoundState extends State<MazeRound> {
  late final List<Dir> _route = routeFor(widget.map);
  late final Pos _start = _find(widget.map, 'S');
  late final Pos _goal = _find(widget.map, 'G');
  bool _first = true;

  void _onRouteStep(Dir dir, int steps) {
    final step = 'Ayo jalan ke ${dirWord[dir]!.toUpperCase()}, ${numberWord(steps)} langkah.';
    if (_first) {
      _first = false;
      widget.api.instruct(widget.guided
          ? 'Antar surat ke rumah berbintang! Tekan tombol panah yang bersinar. $step'
          : 'Sekarang dengarkan baik-baik, tanpa panah ya! $step');
    } else {
      widget.api.instruct(step);
    }
  }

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
          start: _start,
          goal: _goal,
          check: (p) => _walkable(map, p) ? const CellOk() : const CellWall(),
          route: _route,
          showGuide: widget.guided,
          onRouteStep: _onRouteStep,
          wrongDirText: (want) => 'Hmm, coba dengarkan lagi. Ke ${dirWord[want]}, ya.',
          cellBuilder: (p) => _Tile(ch: map[p.r][p.c], r: p.r, c: p.c),
          goalNode: const Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: HouseArt(roof: Color(0xFFF59E0B), door: Color(0xFF16A34A), flower: true)),
              Positioned(
                right: -4,
                top: -4,
                child: Twinkle(child: Icon(Icons.star_rounded, size: 26, color: GColors.gold, shadows: [Shadow(color: Color(0xFFC48600), blurRadius: 1)])),
              ),
            ],
          ),
          player: const MascotToken(ring: Color(0xFF3B82F6), badge: EnvelopeArt()),
          onArrive: () => widget.api.complete('Surat sampai! Terima kasih, Pak Pos cilik!'),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Rumah Mana? (kiri/kanan/atas/bawah)
// ---------------------------------------------------------------------------

class _Look {
  const _Look(this.roof, this.door, this.name);
  final Color roof;
  final Color door;
  final String name;
}

const Map<Dir, _Look> _houseLook = {
  Dir.up: _Look(Color(0xFF7C3AED), Color(0xFFF59E0B), 'Bu Sri'),
  Dir.down: _Look(Color(0xFF0F766E), Color(0xFFEF4444), 'Pak Darto'),
  Dir.left: _Look(Color(0xFFB91C1C), Color(0xFF2563EB), 'Mbak Tari'),
  Dir.right: _Look(Color(0xFF1D4ED8), Color(0xFF16A34A), 'Mas Yudi'),
};
const Map<Dir, String> _spotPhrase = {Dir.up: 'di ATAS', Dir.down: 'di BAWAH', Dir.left: 'di sebelah KIRI', Dir.right: 'di sebelah KANAN'};

class WhereRound extends StatefulWidget {
  const WhereRound({super.key, required this.api, required this.asks});
  final RoundApi api;
  final List<Dir> asks;

  @override
  State<WhereRound> createState() => _WhereRoundState();
}

class _WhereRoundState extends State<WhereRound> with MountMixin {
  int _step = 0;

  String _question(Dir s) => 'Antar surat ke rumah yang ada ${_spotPhrase[s]!.toLowerCase()} pohon beringin.';

  @override
  void onMount() => widget.api.instruct(_question(widget.asks[0]));

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final want = widget.asks[_step];
    final cell = isWide(context) ? 118.0 : 92.0;
    final gap = isWide(context) ? 12.0 : 8.0;
    const options = [Dir.up, Dir.left, Dir.right, Dir.down];
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GPill(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('Rumah ${_spotPhrase[want]} pohon', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          ChoiceGrid<Dir>(
            key: ValueKey(_step),
            api: api,
            options: options,
            keyOf: (o) => o,
            isCorrect: (o) => o == want,
            labelOf: (o) => 'Rumah ${_houseLook[o]!.name}',
            cardWidth: cell,
            cardHeight: cell,
            cardPadding: const EdgeInsets.all(4),
            layout: (cards) {
              final empty = SizedBox(width: cell, height: cell);
              final tree = SizedBox(
                width: cell,
                height: cell,
                child: Center(
                  child: Container(
                    width: cell * 0.9,
                    height: cell * 0.9,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xB38FD16A), shape: BoxShape.circle),
                    child: const TreeArt(),
                  ),
                ),
              );
              Widget row(List<Widget> items) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [for (var i = 0; i < items.length; i++) ...[if (i > 0) SizedBox(width: gap), items[i]]],
                  );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  row([empty, cards[0], empty]),
                  SizedBox(height: gap),
                  row([cards[1], tree, cards[2]]),
                  SizedBox(height: gap),
                  row([empty, cards[3], empty]),
                ],
              );
            },
            builder: (context, o, _) => Column(
              children: [
                Expanded(child: HouseArt(roof: _houseLook[o]!.roof, door: _houseLook[o]!.door)),
                Text(_houseLook[o]!.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, height: 1)),
              ],
            ),
            onCorrect: (o) {
              final sentence = 'Betul! Rumah ${_houseLook[o]!.name} ada ${_spotPhrase[o]!.toLowerCase()} pohon.';
              if (_step < widget.asks.length - 1) {
                api.good(sentence).then((_) => api.after(300, () {
                      setState(() => _step++);
                      api.instruct(_question(widget.asks[_step]));
                    }));
              } else {
                api.complete(sentence);
              }
            },
          ),
        ],
      ),
    );
  }
}
