/// Unit 1 · Level 1 — "Nelayan Cilik" (Bilangan, Kampung Nelayan Kenjeran)
/// Indikator: membilang benda konkret hingga 15 & membandingkan dua kuantitas.
///
/// Ronde 1  Isi Perahu   : muat N ikan ke perahu (3–6), lalu berangkat.
/// Ronde 2  Hitung Jaring: hitung ikan di jaring (7–15, tersusun per lima).
/// Ronde 3  Banyak Mana  : pilih tampah yang lebih banyak / lebih sedikit.
library;

import 'dart:math' as math;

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

class Unit1Level1 extends StatelessWidget {
  const Unit1Level1({super.key});

  static List<RoundDef> createRounds() {
    final target = randInt(3, 6);
    final net = randInt(7, 15);
    final netChoices = numberChoices(net, 3, min: 5, max: 18, spread: 2);
    return [
      RoundDef(
        id: 'boat',
        title: 'Isi Perahu',
        build: (api) => BoatRound(api: api, target: target),
      ),
      RoundDef(
        id: 'net',
        title: 'Hitung Jaring',
        build: (api) => NetRound(api: api, count: net, choices: netChoices),
      ),
      RoundDef(
        id: 'compare',
        title: 'Banyak Mana?',
        build: (api) => CompareRound(api: api),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u1-l1',
      mascot: MascotName.cak,
      theme: GameThemes.sea,
      scenery: SeaScenery(),
      cover: Padding(
        padding: EdgeInsets.all(12),
        child: FloatAnim(child: Sprite('boat', semanticLabel: 'Perahu nelayan Kenjeran')),
      ),
      intro: 'Halo! Aku Cak. Hari ini kita jadi nelayan cilik di Pantai Kenjeran. Ayo bantu Pak Nelayan menghitung ikan!',
      createRounds: createRounds,
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 1 — Isi Perahu
// ---------------------------------------------------------------------------

class _Swim extends StatelessWidget {
  const _Swim({required this.dist, required this.seconds, required this.phase, required this.child});
  final double dist;
  final double seconds;
  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) => Loop(
    period: Duration(milliseconds: (seconds * 1000).round()),
    phase: phase,
    builder: (_, t, child) {
      final forward = t < 0.5;
      final k = Curves.easeInOut.transform((forward ? t / 0.5 : (t - 0.5) / 0.5).clamp(0.0, 1.0));
      final x = forward ? dist * k : dist * (1 - k);
      return Transform.translate(
        offset: Offset(x, 0),
        child: Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(forward ? 1 : -1, 1, 1), child: child),
      );
    },
    child: child,
  );
}

class BoatRound extends StatefulWidget {
  const BoatRound({super.key, required this.api, required this.target});
  final RoundApi api;
  final int target;

  @override
  State<BoatRound> createState() => _BoatRoundState();
}

class _BoatRoundState extends State<BoatRound> with MountMixin {
  late final List<String> _fish = List.generate(widget.target + 3, (i) => 'f$i');
  late final List<(double, double, double)> _swim = [for (final _ in _fish) (6 + randDouble() * 12, 3 + randDouble() * 3, randDouble())];
  final List<String> _inBoat = [];
  bool _sailing = false;
  late final DndController _dnd = DndController((item, zone) => zone == 'boat' && _load(item));

  RoundApi get api => widget.api;

  @override
  void onMount() => api.instruct('Bantu Pak Nelayan! Masukkan ${numberWord(widget.target)} ikan ke perahu, lalu tekan tombol Berangkat.');

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  bool _load(String id) {
    if (_sailing || _inBoat.contains(id)) return false;
    setState(() => _inBoat.add(id));
    api.sfx(Sfx.splash);
    api.say(numberWord(_inBoat.length));
    return true;
  }

  void _unload(String id) {
    if (_sailing) return;
    setState(() => _inBoat.remove(id));
    api.sfx(Sfx.drop);
    api.say('Ikan kembali ke laut. Sekarang ${numberWord(_inBoat.length)}.');
  }

  void _depart() {
    if (_sailing) return;
    api.tap();
    final n = _inBoat.length;
    if (n == widget.target) {
      setState(() => _sailing = true);
      api.sfx(Sfx.whoosh);
      api.complete('Hebat! Ada ${numberWord(widget.target)} ikan. Perahu berangkat!');
    } else if (n < widget.target) {
      api.mistake('Baru ${numberWord(n)} ikan. Masih kurang, tambah lagi ya.');
    } else {
      api.mistake('Ada ${numberWord(n)} ikan, kebanyakan. Ketuk ikan di perahu untuk mengeluarkannya.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final fishW = wide ? 100.0 : 86.0;
    final fishH = wide ? 70.0 : 60.0;
    final sea = _fish.where((f) => !_inBoat.contains(f)).toList();
    final needMore = _inBoat.length < widget.target;
    final hintSea = api.hint && needMore && sea.isNotEmpty ? sea.first : null;
    final hintBoat = api.hint && _inBoat.length > widget.target ? _inBoat.last : null;
    final boatW = wide ? 280.0 : 230.0;

    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WoodTag(
            children: [
              const Text(
                'MUAT',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF6F4520)),
              ),
              const SizedBox(width: 8),
              Text(
                '${widget.target}',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF40240A), height: 1.1),
              ),
              const SizedBox(width: 6),
              const SizedBox(width: 40, height: 28, child: FishArt()),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxWidth: 768, minHeight: 140),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x4D2AA6CF),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0x99FFFFFF), width: 4),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                for (var i = 0; i < _fish.length; i++)
                  if (_inBoat.contains(_fish[i]))
                    SizedBox(width: fishW, height: fishH)
                  else
                    DragItem(
                      key: ValueKey(_fish[i]),
                      controller: _dnd,
                      id: _fish[i],
                      label: 'Ikan',
                      hint: hintSea == _fish[i],
                      onTap: () => _load(_fish[i]),
                      child: SizedBox(
                        width: fishW,
                        height: fishH,
                        child: _Swim(dist: _swim[i].$1, seconds: _swim[i].$2, phase: _swim[i].$3, child: const FishArt()),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 8,
            children: [
              DropZone(
                controller: _dnd,
                id: 'boat',
                label: 'Perahu',
                child: SizedBox(
                  width: boatW,
                  child: AnimatedSlide(
                    offset: _sailing ? const Offset(4, 0) : Offset.zero,
                    duration: const Duration(milliseconds: 1600),
                    curve: Curves.easeIn,
                    child: FloatAnim(
                      child: AspectRatio(
                        aspectRatio: 560 / 394,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Positioned.fill(child: Sprite('boat', semanticLabel: 'Perahu nelayan')),
                            Positioned(
                              left: boatW * 0.18,
                              right: boatW * 0.18,
                              top: boatW * 394 / 560 * 0.44,
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 2,
                                runSpacing: 2,
                                children: [
                                  for (final id in _inBoat)
                                    HintGlow(
                                      key: ValueKey('b$id'),
                                      active: hintBoat == id,
                                      radius: 8,
                                      child: Pressable(
                                        onTap: () => _unload(id),
                                        semanticLabel: 'Keluarkan ikan',
                                        builder: (_, _) => const PopIn(child: SizedBox(width: 46, height: 34, child: FishArt())),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: -8,
                              top: -8,
                              child: Builder(
                                builder: (context) {
                                  final theme = GameThemeScope.of(context);
                                  return Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: theme.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 4),
                                      boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8)],
                                    ),
                                    child: Text(
                                      '${_inBoat.length}',
                                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GButton(
                  label: 'Berangkat',
                  icon: Icons.sailing_rounded,
                  style: GButtonStyle.gold,
                  glow: api.hint && _inBoat.length == widget.target,
                  onPressed: _sailing ? null : _depart,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 2 — Hitung Jaring
// ---------------------------------------------------------------------------

class NetRound extends StatefulWidget {
  const NetRound({super.key, required this.api, required this.count, required this.choices});
  final RoundApi api;
  final int count;
  final List<int> choices;

  @override
  State<NetRound> createState() => _NetRoundState();
}

class _NetRoundState extends State<NetRound> with MountMixin {
  final List<int> _tapped = [];

  @override
  void onMount() => widget.api.instruct('Wah, jaringnya penuh ikan! Ada berapa ikan? Ketuk ikannya satu per satu untuk menghitung.');

  @override
  void didUpdateWidget(NetRound oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.api.hint && !oldWidget.api.hint) {
      _tapped
        ..clear()
        ..addAll(List.generate(widget.count, (i) => i));
    }
  }

  void _tapFish(int i) {
    if (_tapped.contains(i)) return;
    setState(() => _tapped.add(i));
    widget.api.sfx(Sfx.pop);
    widget.api.say(numberWord(_tapped.length));
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final groups = <List<int>>[
      for (var i = 0; i < widget.count; i += 5) [for (var k = i; k < math.min(i + 5, widget.count); k++) k],
    ];
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 672),
            padding: EdgeInsets.all(wide ? 16 : 12),
            decoration: BoxDecoration(
              color: const Color(0xFF5BBFD9),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFF8A5A2B), width: 6),
              boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 8))],
            ),
            child: CustomPaint(
              painter: _NetPainter(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final g in groups)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(16)),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final i in g)
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: wide ? 4 : 3),
                                child: Pressable(
                                  onTap: () => _tapFish(i),
                                  semanticLabel: 'Hitung ikan',
                                  builder: (context, pressed) => AnimatedScale(
                                    scale: pressed ? 0.95 : 1,
                                    duration: const Duration(milliseconds: 100),
                                    child: SizedBox(
                                      width: wide ? 74 : 62,
                                      height: wide ? 54 : 46,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Positioned.fill(child: FishArt(opacity: _tapped.contains(i) ? 0.55 : 1)),
                                          if (_tapped.contains(i))
                                            PopIn(
                                              child: Container(
                                                width: 32,
                                                height: 32,
                                                alignment: Alignment.center,
                                                decoration: const BoxDecoration(
                                                  color: GColors.gold,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 4)],
                                                ),
                                                child: Text(
                                                  '${_tapped.indexOf(i) + 1}',
                                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: GColors.goldInk, height: 1),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          NumberChoices(
            api: widget.api,
            choices: widget.choices,
            answer: widget.count,
            onCorrect: () => widget.api.complete('Betul! Ada ${numberWord(widget.count)} ikan di jaring.'),
          ),
        ],
      ),
    );
  }
}

/// Anyaman jaring (garis diagonal putih tipis).
class _NetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x80FFFFFF)
      ..strokeWidth = 2;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
      canvas.drawLine(Offset(x + size.height, 0), Offset(x, size.height), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Ronde 3 — Banyak Mana?
// ---------------------------------------------------------------------------

class _Tray extends StatelessWidget {
  const _Tray({required this.count, required this.label});
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final size = wide ? 190.0 : 150.0;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                const Positioned.fill(child: Sprite('tray', semanticLabel: 'Tampah')),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(size * 0.18),
                    child: Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        runAlignment: WrapAlignment.center,
                        spacing: 2,
                        runSpacing: 2,
                        children: [for (var i = 0; i < count; i++) SizedBox(width: wide ? 40 : 34, height: wide ? 28 : 24, child: const FishArt())],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SmallTag(label),
        ],
      ),
    );
  }
}

(int, int) _pair() {
  final a = randInt(2, 9);
  var b = randInt(2, 9);
  while ((a - b).abs() < 2) {
    b = randInt(2, 9);
  }
  return (a, b);
}

class CompareRound extends StatefulWidget {
  const CompareRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<CompareRound> createState() => _CompareRoundState();
}

class _CompareRoundState extends State<CompareRound> with MountMixin {
  int _step = 0;
  late final List<(bool, (int, int))> _questions = () {
    final firstMore = randDouble() < 0.5;
    return [(firstMore, _pair()), (!firstMore, _pair())];
  }();

  @override
  void onMount() => _ask();

  void _ask() {
    final more = _questions[_step].$1;
    widget.api.instruct('Lihat dua tampah ini. Tampah mana yang ikannya ${more ? 'lebih banyak' : 'lebih sedikit'}?');
  }

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final (more, (a, b)) = _questions[_step];
    final answer = more ? (a > b ? 0 : 1) : (a < b ? 0 : 1);
    final options = [(0, a, 'Tampah Cak'), (1, b, 'Tampah Ning')];
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GPill(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Mana yang '),
                  accentSpan(more ? 'LEBIH BANYAK' : 'LEBIH SEDIKIT', more ? const Color(0xFF16A39B) : const Color(0xFFF08A24)),
                  const TextSpan(text: '?'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ChoiceGrid<(int, int, String)>(
            key: ValueKey(_step),
            api: api,
            options: options,
            keyOf: (o) => o.$1,
            isCorrect: (o) => o.$1 == answer,
            labelOf: (o) => o.$3,
            spacing: isWide(context) ? 32 : 16,
            builder: (context, o, _) => _Tray(count: o.$2, label: o.$3),
            onCorrect: (o) {
              final other = options[1 - o.$1].$2;
              final sentence = more
                  ? 'Betul! ${numberWord(o.$2)} lebih banyak dari ${numberWord(other)}.'
                  : 'Betul! ${numberWord(o.$2)} lebih sedikit dari ${numberWord(other)}.';
              if (_step == 0) {
                api
                    .good(sentence)
                    .then(
                      (_) => api.after(300, () {
                        setState(() => _step = 1);
                        _ask();
                      }),
                    );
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
