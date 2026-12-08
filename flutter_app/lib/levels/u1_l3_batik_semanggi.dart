/// Unit 1 · Level 3 — "Batik Semanggi" (Perkalian dasar, Sanggar Batik Surabaya)
/// Indikator: mengenal kelompok sama banyak (empat-empat) & menghitung loncat.
///
/// Ronde 1  Cap Daun    : cap daun satu per satu → satu motif = 4 daun.
/// Ronde 2  Hitung Daun : ketuk motif untuk menghitung loncat empat.
/// Ronde 3  Susun Kain  : cap motif sampai jumlah daun sesuai pesanan.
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
import '../services/sfx.dart';
import 'common.dart';

class Unit1Level3 extends StatelessWidget {
  const Unit1Level3({super.key});

  static List<RoundDef> createRounds() {
    final motifs = randInt(2, 3);
    final target = const [8, 12, 16][randInt(0, 2)];
    return [
      RoundDef(id: 'stamp', title: 'Cap Daun', build: (api) => StampRound(api: api)),
      RoundDef(id: 'count', title: 'Hitung Daun', build: (api) => CountRound(api: api, motifs: motifs)),
      RoundDef(id: 'order', title: 'Susun Kain', build: (api) => OrderRound(api: api, target: target)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u1-l3',
      mascot: MascotName.ning,
      theme: GameThemes.batik,
      scenery: BatikScenery(),
      cover: Sprite('batik', fit: BoxFit.cover, semanticLabel: 'Batik Semanggi Surabaya'),
      intro: 'Ini sanggar Batik Semanggi! Daun semanggi punya empat helai. Ayo jadi pengrajin batik dan berhitung empat-empat.',
      createRounds: createRounds,
    );
  }
}

const _brown = Color(0xFF7A3F0C);

/// Kain batik: bingkai cokelat, latar krem bergaris miring & jahitan putus-putus.
class _Cloth extends StatelessWidget {
  const _Cloth({required this.child, this.width, this.height, this.minHeight = 0});
  final Widget child;
  final double? width;
  final double? height;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _brown, width: 6),
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF6E3), Color(0xFFFBE8C6)]),
        boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          painter: _ClothPainter(),
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
      ),
    );
  }
}

class _ClothPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final diag = Paint()
      ..color = const Color(0x1A7A3F0C)
      ..strokeWidth = 6;
    for (var x = -size.height; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), diag);
    }
    final dash = Paint()
      ..color = const Color(0x80B5651D)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(6, 6, size.width - 12, size.height - 12), const Radius.circular(16));
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 5), dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _badge(String text, {Color color = GColors.gold, Color ink = GColors.goldInk, double size = 40}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4)],
      ),
      child: Text(text, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink, height: 1)),
    );

// ---------------------------------------------------------------------------
// Ronde 1 — Cap Daun
// ---------------------------------------------------------------------------

class StampRound extends StatefulWidget {
  const StampRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<StampRound> createState() => _StampRoundState();
}

class _StampRoundState extends State<StampRound> with MountMixin {
  int _leaves = 0;

  RoundApi get api => widget.api;

  @override
  void onMount() => api.instruct('Ayo membatik! Ketuk tombol cap untuk mengecap daun semanggi satu per satu.');

  void _stamp() {
    if (_leaves >= 4) return;
    setState(() => _leaves++);
    api.sfx(Sfx.stamp);
    if (_leaves == 4) {
      api.say('Empat. Motif semanggi jadi! Satu motif punya berapa daun?');
    } else {
      api.say(numberWord(_leaves));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width * 0.62;
    final cloth = size.clamp(0, 260).toDouble();
    final full = _leaves == 4;
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Cloth(
            width: cloth,
            height: cloth,
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.85,
                heightFactor: 0.85,
                child: _leaves == 0 ? const Semanggi(leaves: 0) : PopIn(key: ValueKey(_leaves), child: Semanggi(leaves: _leaves)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!full)
            GButton(
              label: 'Cap Daun ($_leaves/4)',
              icon: Icons.approval_rounded,
              style: GButtonStyle.gold,
              fontSize: 20,
              glow: api.hint,
              onPressed: _stamp,
            )
          else
            NumberChoices(
              api: api,
              choices: const [3, 4, 5],
              answer: 4,
              onCorrect: () => api.complete('Betul! Satu motif semanggi punya empat daun.'),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 2 — Hitung Daun (lompat empat)
// ---------------------------------------------------------------------------

class CountRound extends StatefulWidget {
  const CountRound({super.key, required this.api, required this.motifs});
  final RoundApi api;
  final int motifs;

  @override
  State<CountRound> createState() => _CountRoundState();
}

class _CountRoundState extends State<CountRound> with MountMixin {
  final List<int> _counted = [];
  late final int _total = widget.motifs * 4;
  late final List<int> _choices = [_total - 4, _total, _total + 4];

  RoundApi get api => widget.api;

  @override
  void onMount() => api.instruct(
      'Ada ${numberWord(widget.motifs)} motif semanggi. Setiap motif punya empat daun. Ketuk motifnya untuk menghitung empat-empat, lalu pilih jumlah semua daunnya.');

  void _tap(int i) {
    if (_counted.contains(i)) return;
    setState(() => _counted.add(i));
    api.sfx(Sfx.pop);
    api.say(numberWord(_counted.length * 4));
  }

  @override
  Widget build(BuildContext context) {
    final size = isWide(context) ? 130.0 : 104.0;
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Cloth(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: isWide(context) ? 20 : 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < widget.motifs; i++)
                  HintGlow(
                    active: api.hint && !_counted.contains(i),
                    radius: 999,
                    child: Pressable(
                      onTap: () => _tap(i),
                      semanticLabel: 'Motif ${i + 1}',
                      builder: (context, pressed) => AnimatedScale(
                        scale: pressed ? 0.95 : 1,
                        duration: const Duration(milliseconds: 100),
                        child: SizedBox(
                          width: size,
                          height: size,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(child: Semanggi(highlight: _counted.contains(i))),
                              if (_counted.contains(i))
                                Positioned(right: -4, top: -4, child: PopIn(child: _badge('${(_counted.indexOf(i) + 1) * 4}'))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NumberChoices(
            api: api,
            choices: _choices,
            answer: _total,
            onCorrect: () => api.complete('Betul! ${numberWord(widget.motifs)} kelompok empat daun ada ${numberWord(_total)} daun.'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Susun Kain sesuai pesanan
// ---------------------------------------------------------------------------

class OrderRound extends StatefulWidget {
  const OrderRound({super.key, required this.api, required this.target});
  final RoundApi api;
  final int target;

  @override
  State<OrderRound> createState() => _OrderRoundState();
}

class _OrderRoundState extends State<OrderRound> with MountMixin {
  final List<int> _motifs = [];
  int _nextId = 0;

  RoundApi get api => widget.api;
  int get _leaves => _motifs.length * 4;

  @override
  void onMount() => api.instruct(
      'Ada pesanan kain dengan ${numberWord(widget.target)} daun semanggi. Cap motif sampai daunnya ${numberWord(widget.target)}, lalu tekan Selesai.');

  void _add() {
    if (_motifs.length >= 5) return;
    setState(() => _motifs.add(_nextId++));
    api.sfx(Sfx.stamp);
    api.say(numberWord(_leaves));
  }

  void _remove(int id) {
    setState(() => _motifs.remove(id));
    api.sfx(Sfx.drop);
    api.say('Motif dihapus. Sekarang ${numberWord(_leaves)} daun.');
  }

  void _finish() {
    api.tap();
    final target = widget.target;
    if (_leaves == target) {
      api.complete('Kain selesai! ${numberWord(target ~/ 4)} motif, ${numberWord(target)} daun. Pembeli senang sekali!');
    } else if (_leaves < target) {
      api.mistake('Baru ${numberWord(_leaves)} daun. Tambah motif lagi, ya.');
    } else {
      api.mistake('Ada ${numberWord(_leaves)} daun, kebanyakan. Ketuk motif untuk menghapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = isWide(context) ? 104.0 : 84.0;
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _brown, letterSpacing: 0.5);
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _brown, width: 4),
              boxShadow: const [BoxShadow(color: Color(0xFF5A2E08), offset: Offset(0, 5))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('PESANAN', style: label),
                const SizedBox(width: 12),
                Text('${widget.target}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.1)),
                const SizedBox(width: 8),
                const SizedBox(width: 32, height: 32, child: Semanggi(leaves: 1)),
                const SizedBox(width: 8),
                const Text('DAUN', style: label),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 672),
            child: _Cloth(
              width: double.infinity,
              minHeight: 150,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 114),
                child: Center(
                  child: _motifs.isEmpty
                      ? Text('Kain masih kosong', style: TextStyle(fontWeight: FontWeight.w700, color: _brown.withValues(alpha: 0.6)))
                      : Wrap(
                          alignment: WrapAlignment.center,
                          spacing: isWide(context) ? 16 : 8,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < _motifs.length; i++)
                              PopIn(
                                key: ValueKey(_motifs[i]),
                                child: HintGlow(
                                  active: api.hint && _leaves > widget.target && i == _motifs.length - 1,
                                  radius: 999,
                                  child: Pressable(
                                    onTap: () => _remove(_motifs[i]),
                                    semanticLabel: 'Hapus motif',
                                    builder: (_, _) => SizedBox(
                                      width: size,
                                      height: size,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          const Positioned.fill(child: Semanggi()),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            bottom: -4,
                                            child: Center(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                                decoration: BoxDecoration(color: GColors.green, borderRadius: BorderRadius.circular(999)),
                                                child: Text('${(i + 1) * 4}',
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              GPill(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: Text('Daun: $_leaves', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              GButton(
                label: 'Cap Motif',
                icon: Icons.approval_rounded,
                style: GButtonStyle.gold,
                glow: api.hint && _leaves < widget.target,
                onPressed: _motifs.length >= 5 ? null : _add,
              ),
              GButton(
                label: 'Selesai',
                icon: Icons.check_circle_rounded,
                glow: api.hint && _leaves == widget.target,
                onPressed: _finish,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
