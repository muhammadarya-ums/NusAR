/// Unit 1 · Level 2 — "Lapak Ikan Kenjeran" (Operasi Hitung, Pasar Ikan Kenjeran)
/// Indikator: hasil penjumlahan/pengurangan konkret & soal cerita bergambar.
///
/// Ronde 1  Gabung Ikan  : pindahkan ikan dua keranjang ke tampah, lalu jawab totalnya.
/// Ronde 2  Ikan Terjual : berikan k ikan ke pembeli, lalu jawab sisanya.
/// Ronde 3  Cerita Kue   : soal cerita bergambar (klepon/lapis) tambah & kurang.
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

class Unit1Level2 extends StatelessWidget {
  const Unit1Level2({super.key});

  static List<RoundDef> createRounds() {
    final a = randInt(2, 5);
    final b = randInt(1, math.min(5, 10 - a));
    final n = randInt(5, 9);
    final k = randInt(1, math.min(4, n - 2));
    final firstKlepon = randDouble() < 0.5;
    final x1 = randInt(2, 5);
    final sub = randInt(5, 8);
    final stories = [
      CakeStory(add: true, klepon: firstKlepon, x: x1, y: randInt(1, math.min(4, 9 - x1))),
      CakeStory(add: false, klepon: !firstKlepon, x: sub, y: randInt(1, math.min(4, sub - 1))),
    ];
    return [
      RoundDef(
        id: 'merge',
        title: 'Gabung Ikan',
        build: (api) => MergeRound(api: api, a: a, b: b),
      ),
      RoundDef(
        id: 'sell',
        title: 'Ikan Terjual',
        build: (api) => SellRound(api: api, n: n, k: k),
      ),
      RoundDef(
        id: 'story',
        title: 'Cerita Kue',
        build: (api) => StoryRound(api: api, stories: stories),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u1-l2',
      mascot: MascotName.ning,
      theme: GameThemes.market,
      scenery: MarketScenery(),
      cover: Sprite('market', fit: BoxFit.cover, semanticLabel: 'Pasar Ikan Kenjeran'),
      intro: 'Halo, aku Ning! Ayo ke Pasar Ikan Kenjeran. Kita bantu pedagang menggabungkan dan menjual ikan sambil berhitung.',
      createRounds: createRounds,
    );
  }
}

class _Equation extends StatelessWidget {
  const _Equation(this.parts);
  final List<String> parts;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final wide = isWide(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 5))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final p in parts)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: switch (p) {
                '+' => Icon(Icons.add_rounded, size: 30, color: theme.accent, weight: 800),
                '-' => Icon(Icons.remove_rounded, size: 30, color: theme.accent, weight: 800),
                '?' => Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.accent, width: 4),
                  ),
                  child: Text(
                    '?',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: theme.accent, height: 1),
                  ),
                ),
                _ => Text(
                  p,
                  style: TextStyle(fontSize: wide ? 36 : 30, fontWeight: FontWeight.w800, height: 1.2),
                ),
              },
            ),
        ],
      ),
    );
  }
}

class _Basket extends StatelessWidget {
  const _Basket({required this.label, required this.tone, required this.children});
  final String label;
  final Color tone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isWide(context) ? 160 : 104,
          constraints: const BoxConstraints(minHeight: 118),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EC),
            border: Border.all(color: tone, width: 5),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(40)),
          ),
          child: CustomPaint(
            painter: _StripePainter(tone.withValues(alpha: 0.13)),
            child: Center(
              child: Wrap(alignment: WrapAlignment.center, spacing: 4, runSpacing: 4, children: children),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(999)),
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 0.0; y < size.height; y += 14) {
      canvas.drawRect(Rect.fromLTWH(-8, y, size.width + 16, 8), paint);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.color != color;
}

Widget _counter(BuildContext context, int value, {double size = 44}) {
  final theme = GameThemeScope.of(context);
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: theme.accent,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8)],
    ),
    child: Text(
      '$value',
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1),
    ),
  );
}

/// Tampilkan pilihan jawaban setelah syarat terpenuhi (memudar masuk).
class _Reveal extends StatelessWidget {
  const _Reveal({required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !visible,
    child: AnimatedOpacity(opacity: visible ? 1 : 0, duration: const Duration(milliseconds: 250), child: child),
  );
}

// ---------------------------------------------------------------------------
// Ronde 1 — Gabung Ikan (penjumlahan)
// ---------------------------------------------------------------------------

class MergeRound extends StatefulWidget {
  const MergeRound({super.key, required this.api, required this.a, required this.b});
  final RoundApi api;
  final int a;
  final int b;

  @override
  State<MergeRound> createState() => _MergeRoundState();
}

class _MergeRoundState extends State<MergeRound> with MountMixin {
  late final List<(String, bool)> _fish = [for (var i = 0; i < widget.a; i++) ('a$i', true), for (var i = 0; i < widget.b; i++) ('b$i', false)];
  final List<String> _moved = [];
  late final List<int> _choices = numberChoices(widget.a + widget.b, 3, min: 2, max: 12);
  late final DndController _dnd = DndController((item, zone) => zone == 'tray' && _move(item));

  RoundApi get api => widget.api;
  int get _total => widget.a + widget.b;

  @override
  void onMount() =>
      api.instruct('Pak Darto punya ${numberWord(widget.a)} ikan merah. Bu Sri punya ${numberWord(widget.b)} ikan biru. Pindahkan semua ikan ke tampah!');

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  bool _move(String id) {
    if (_moved.contains(id)) return false;
    setState(() => _moved.add(id));
    api.sfx(Sfx.drop);
    if (_moved.length == _total) {
      api.say('${numberWord(_moved.length)}. Semua ikan sudah di tampah. Sekarang ada berapa ikan?');
    } else {
      api.say(numberWord(_moved.length));
    }
    return true;
  }

  List<Widget> _source(bool red, String? hint) {
    final w = isWide(context) ? 52.0 : 48.0;
    return [
      for (final (id, isRed) in _fish)
        if (isRed == red)
          _moved.contains(id)
              ? SizedBox(width: w, height: 38)
              : DragItem(
                  key: ValueKey(id),
                  controller: _dnd,
                  id: id,
                  label: 'Ikan',
                  hint: hint == id,
                  radius: 8,
                  onTap: () => _move(id),
                  child: SizedBox(
                    width: w,
                    height: 38,
                    child: FishArt(red: isRed),
                  ),
                ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final allIn = _moved.length == _total;
    String? hint;
    if (api.hint && !allIn) {
      for (final (id, _) in _fish) {
        if (!_moved.contains(id)) {
          hint = id;
          break;
        }
      }
    }
    final tray = wide ? 210.0 : 136.0;
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Equation(['${widget.a}', '+', '${widget.b}', '=', allIn ? '?' : '…']),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Basket(label: 'Pak Darto', tone: const Color(0xFFE05A3A), children: _source(true, hint)),
                SizedBox(width: wide ? 24 : 8),
                DropZone(
                  controller: _dnd,
                  id: 'tray',
                  label: 'Tampah',
                  hint: api.hint && !allIn,
                  radius: 999,
                  child: SizedBox(
                    width: tray,
                    height: tray,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Positioned.fill(child: Sprite('tray', semanticLabel: 'Tampah')),
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.all(tray * 0.17),
                            child: Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 2,
                                runSpacing: 2,
                                children: [
                                  for (final (id, red) in _fish)
                                    if (_moved.contains(id))
                                      PopIn(
                                        key: ValueKey('t$id'),
                                        child: SizedBox(
                                          width: wide ? 42 : 34,
                                          height: wide ? 30 : 24,
                                          child: FishArt(red: red),
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(right: -4, top: -4, child: _counter(context, _moved.length)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: wide ? 24 : 8),
                _Basket(label: 'Bu Sri', tone: const Color(0xFF2F80ED), children: _source(false, hint)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Reveal(
            visible: allIn,
            child: NumberChoices(
              api: api,
              choices: _choices,
              answer: _total,
              onCorrect: () => api.complete('Betul! ${numberWord(widget.a)} tambah ${numberWord(widget.b)} sama dengan ${numberWord(_total)}.'),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 2 — Ikan Terjual (pengurangan)
// ---------------------------------------------------------------------------

class SellRound extends StatefulWidget {
  const SellRound({super.key, required this.api, required this.n, required this.k});
  final RoundApi api;
  final int n;
  final int k;

  @override
  State<SellRound> createState() => _SellRoundState();
}

class _SellRoundState extends State<SellRound> with MountMixin {
  late final List<String> _ids = List.generate(widget.n, (i) => 's$i');
  final List<String> _sold = [];
  late final List<int> _choices = numberChoices(widget.n - widget.k, 3, min: 0, max: 10);
  late final DndController _dnd = DndController((item, zone) => zone == 'buyer' && _give(item));

  RoundApi get api => widget.api;

  @override
  void onMount() =>
      api.instruct('Ada pembeli datang! Dia mau membeli ${numberWord(widget.k)} ikan. Berikan ${numberWord(widget.k)} ikan ke keranjang pembeli.');

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  bool _give(String id) {
    if (_sold.contains(id)) return false;
    if (_sold.length >= widget.k) {
      api.mistake('Pembeli hanya membeli ${numberWord(widget.k)} ikan, ya.');
      return false;
    }
    setState(() => _sold.add(id));
    api.sfx(Sfx.drop);
    if (_sold.length == widget.k) {
      api.say('${numberWord(widget.k)}. Terima kasih! Sekarang, sisa berapa ikan di tampah?');
    } else {
      api.say(numberWord(_sold.length));
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final done = _sold.length == widget.k;
    final left = widget.n - widget.k;
    final hint = api.hint && !done ? _ids.where((i) => !_sold.contains(i)).firstOrNull : null;
    final tray = wide ? 230.0 : 170.0;
    final fw = wide ? 50.0 : 42.0;
    final fh = wide ? 36.0 : 30.0;
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Equation(['${widget.n}', '-', '${widget.k}', '=', done ? '?' : '…']),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: wide ? 40 : 16,
            runSpacing: 12,
            children: [
              SizedBox(
                width: tray,
                height: tray,
                child: Stack(
                  children: [
                    const Positioned.fill(child: Sprite('tray', semanticLabel: 'Tampah')),
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(tray * 0.16),
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 2,
                            runSpacing: 2,
                            children: [
                              for (final id in _ids)
                                _sold.contains(id)
                                    ? SizedBox(width: fw, height: fh)
                                    : DragItem(
                                        key: ValueKey(id),
                                        controller: _dnd,
                                        id: id,
                                        label: 'Ikan',
                                        hint: hint == id,
                                        radius: 8,
                                        onTap: () => _give(id),
                                        child: SizedBox(width: fw, height: fh, child: const FishArt()),
                                      ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              DropZone(
                controller: _dnd,
                id: 'buyer',
                label: 'Keranjang pembeli',
                hint: api.hint && !done,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 6))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: wide ? 80 : 64, height: wide ? 80 : 64, child: const Emo('🧕')),
                      const SizedBox(height: 4),
                      Container(
                        width: wide ? 140 : 118,
                        constraints: const BoxConstraints(minHeight: 64),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2DC),
                          border: Border.all(color: const Color(0xFFB8743A), width: 5),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(24)),
                        ),
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 2,
                            runSpacing: 2,
                            children: [
                              for (final id in _sold)
                                PopIn(
                                  key: ValueKey('p$id'),
                                  child: const SizedBox(width: 32, height: 22, child: FishArt()),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Pembeli · ${_sold.length}/${widget.k}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Reveal(
            visible: done,
            child: NumberChoices(
              api: api,
              choices: _choices,
              answer: left,
              onCorrect: () => api.complete('Betul! ${numberWord(widget.n)} kurang ${numberWord(widget.k)} sama dengan ${numberWord(left)}.'),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Cerita Kue (soal cerita bergambar)
// ---------------------------------------------------------------------------

class CakeStory {
  const CakeStory({required this.add, required this.klepon, required this.x, required this.y});
  final bool add;
  final bool klepon;
  final int x;
  final int y;

  String get cakeName => klepon ? 'kue klepon' : 'kue lapis';
  String get asset => klepon ? 'klepon' : 'lapis';
  int get answer => add ? x + y : x - y;

  String get text => add
      ? 'Ning punya ${numberWord(x)} $cakeName. Cak memberi ${numberWord(y)} lagi. Berapa $cakeName Ning sekarang?'
      : 'Di piring ada ${numberWord(x)} $cakeName. Cak makan ${numberWord(y)}. Sisa berapa $cakeName?';
}

class _Cake extends StatelessWidget {
  const _Cake({required this.asset, this.eaten = false});
  final String asset;
  final bool eaten;

  @override
  Widget build(BuildContext context) {
    final size = isWide(context) ? 56.0 : 44.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedScale(
            scale: eaten ? 0.75 : 1,
            duration: const Duration(milliseconds: 500),
            child: AnimatedOpacity(
              opacity: eaten ? 0.25 : 1,
              duration: const Duration(milliseconds: 500),
              child: Sprite(asset, semanticLabel: eaten ? null : asset),
            ),
          ),
          if (eaten)
            const Text(
              '✕',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFB35D0A)),
            ),
        ],
      ),
    );
  }
}

class StoryRound extends StatefulWidget {
  const StoryRound({super.key, required this.api, required this.stories});
  final RoundApi api;
  final List<CakeStory> stories;

  @override
  State<StoryRound> createState() => _StoryRoundState();
}

class _StoryRoundState extends State<StoryRound> with MountMixin {
  int _step = 0;
  late final List<List<int>> _choices = [for (final s in widget.stories) numberChoices(s.answer, 3, min: 0, max: 12)];

  @override
  void onMount() => widget.api.instruct(widget.stories[0].text);

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final theme = GameThemeScope.of(context);
    final s = widget.stories[_step];
    Widget group(int count, {int eatenFrom = 1 << 20, bool pill = false}) => Container(
      padding: pill ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12) : const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(pill ? 999 : 16)),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [for (var i = 0; i < count; i++) _Cake(asset: s.asset, eaten: i >= eatenFrom)],
      ),
    );
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopIn(
            key: ValueKey(_step),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 672),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAF1),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 8))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: isWide(context) ? 20 : 18, fontWeight: FontWeight.w700, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: s.add
                        ? [group(s.x), Icon(Icons.add_rounded, size: 34, color: theme.accent), group(s.y)]
                        : [group(s.x, eatenFrom: s.x - s.y, pill: true)],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          NumberChoices(
            key: ValueKey('n$_step'),
            api: api,
            choices: _choices[_step],
            answer: s.answer,
            onCorrect: () {
              final sentence = s.add
                  ? 'Betul! ${numberWord(s.x)} tambah ${numberWord(s.y)} sama dengan ${numberWord(s.answer)}.'
                  : 'Betul! ${numberWord(s.x)} kurang ${numberWord(s.y)} sama dengan ${numberWord(s.answer)}.';
              if (_step < widget.stories.length - 1) {
                api
                    .good(sentence)
                    .then(
                      (_) => api.after(300, () {
                        setState(() => _step++);
                        api.instruct(widget.stories[_step].text);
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
