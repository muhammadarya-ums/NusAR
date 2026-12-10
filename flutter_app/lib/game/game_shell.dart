import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/catalog.dart';
import '../core/scoring.dart';
import '../core/store.dart';
import '../core/store_core.dart' show CompletionInput;
import '../services/haptics.dart';
import '../services/sfx.dart';
import '../services/speech.dart';
import 'round_api.dart';
import 'theme.dart';
import 'widgets.dart';

extension on MascotName {
  String get asset => 'assets/images/game/$name.webp';
  String get label => this == MascotName.cak ? 'Cak' : 'Ning';
}

enum _Phase { start, play, result }

const _praise = ['Hebat!', 'Pintar!', 'Bagus sekali!', 'Keren!', 'Mantap!'];
const _gentle = ['Hampir! Ayo coba lagi.', 'Coba lagi, kamu pasti bisa!', 'Yuk, lihat lagi pelan-pelan.', 'Tidak apa-apa, ayo coba lagi!'];
const _roundDone = ['Hebat! Ronde selesai!', 'Pintar sekali!', 'Kamu berhasil!'];

/// GameShell — mesin permainan bersama untuk 9 level NusAR.
///
/// Alur: Layar Mulai → Ronde 1..n → Layar Hasil (1–3 bintang). Menyediakan
/// HUD (jeda, judul, titik ronde, bantuan), maskot pemandu bersuara, menu
/// jeda, transisi ronde, pencatatan progres untuk guru, dan tombol back
/// Android (saat bermain: membuka/menutup menu jeda).
///
/// Prinsip pedagogis (E-Modul bagian O): satu instruksi per layar, narasi
/// audio + ikon, umpan balik positif, tanpa batas waktu, level tidak dikunci.
class GameShell extends StatefulWidget {
  const GameShell({
    super.key,
    required this.levelId,
    required this.mascot,
    required this.theme,
    required this.intro,
    required this.scenery,
    required this.cover,
    required this.createRounds,
  });

  final String levelId;
  final MascotName mascot;
  final GameTheme theme;

  /// Cerita pembuka yang dibacakan di layar mulai.
  final String intro;

  /// Latar dunia permainan (dekoratif).
  final Widget scenery;

  /// Ilustrasi di kartu layar mulai.
  final Widget cover;

  /// Dipanggil setiap permainan dimulai → soal diacak ulang.
  final List<RoundDef> Function() createRounds;

  @override
  State<GameShell> createState() => _GameShellState();
}

class _Stats {
  int mistakes = 0;
  int hints = 0;
  int roundMistakes = 0;
  bool roundHint = false;
  bool roundDone = false;
  int startedAt = DateTime.now().millisecondsSinceEpoch;
}

class _GameShellState extends State<GameShell> with WidgetsBindingObserver implements GameCore {
  final _random = math.Random();
  late final LevelDef _level = getLevel(widget.levelId);
  late final UnitDef _unit = getUnit(_level.unit);
  late final LevelDef? _next = nextLevelInUnit(widget.levelId);

  _Phase _phase = _Phase.start;
  List<RoundDef> _rounds = const [];
  int _roundIndex = 0;
  int _playKey = 0;
  bool _paused = false;
  bool _hint = false;
  String _bubbleText = '';
  Tone _bubbleTone = Tone.info;
  int _bubbleKey = 0;
  int _cheer = 0;
  String? _banner;
  int _bannerKey = 0;
  int _stars = 1;

  _Stats _stats = _Stats();
  VoidCallback? _pending;
  int _token = 0;
  String _instruction = '';
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bubbleText = widget.intro;
    _instruction = widget.intro;
    _later(450, () => unawaited(SpeechService.instance.speak(widget.intro)));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final t in _timers) {
      t.cancel();
    }
    SpeechService.instance.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_phase == _Phase.play && !_paused) {
        _openPause();
      } else {
        SpeechService.instance.stop();
      }
    }
  }

  void _later(int ms, VoidCallback fn) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      if (mounted) fn();
    });
    _timers.add(timer);
  }

  Future<void> _delay(int ms) {
    final c = Completer<void>();
    _later(ms, c.complete);
    return c.future;
  }

  void _runWhenActive(VoidCallback fn) {
    if (_paused) {
      _pending = fn;
    } else {
      fn();
    }
  }

  // ------------------------------------------------------------------
  // GameCore (dipakai ronde lewat RoundApi)
  // ------------------------------------------------------------------

  @override
  Future<bool> say(String text, [Tone tone = Tone.info]) {
    if (mounted) {
      setState(() {
        _bubbleKey++;
        _bubbleText = text;
        _bubbleTone = tone;
      });
    }
    return SpeechService.instance.speak(text);
  }

  @override
  Future<bool> instruct(String text) {
    _instruction = text;
    return say(text);
  }

  @override
  Future<bool> good([String? text]) {
    SfxService.instance.play(Sfx.correct);
    Haptics.tap();
    setState(() => _cheer++);
    return say(text ?? pickOne(_praise, _random), Tone.good);
  }

  @override
  void playSfx(Sfx name) => SfxService.instance.play(name);

  @override
  void tap() {
    SfxService.instance.play(Sfx.tap);
    Haptics.tap();
  }

  void _activateHint() {
    if (!_stats.roundHint) {
      _stats.roundHint = true;
      _stats.hints++;
    }
    setState(() => _hint = true);
  }

  @override
  void mistake([String? text]) {
    final s = _stats;
    if (s.roundDone || !mounted) return;
    s.mistakes++;
    s.roundMistakes++;
    SfxService.instance.play(Sfx.tryAgain);
    Haptics.soft();
    if (s.roundMistakes >= hintAfterMistakes && !s.roundHint) {
      _activateHint();
      unawaited(say(text != null ? '$text Lihat yang bersinar kuning, ya!' : 'Ayo lihat yang bersinar kuning, ya!', Tone.gentle));
    } else {
      unawaited(say(text ?? pickOne(_gentle, _random), Tone.gentle));
    }
  }

  @override
  void complete([String? text]) {
    final s = _stats;
    if (s.roundDone || !mounted) return;
    s.roundDone = true;
    final token = _token;
    SfxService.instance.play(Sfx.star);
    Haptics.success();
    final isLast = _roundIndex >= _rounds.length - 1;
    setState(() {
      _cheer++;
      _banner = isLast ? 'Semua ronde selesai!' : 'Ronde ${_roundIndex + 1} selesai!';
      _bannerKey++;
    });
    final spoken = say(text ?? pickOne(_roundDone, _random), Tone.good);
    unawaited(Future.wait<Object?>([spoken, _delay(1500)]).then((_) {
      if (!mounted || token != _token) return;
      _runWhenActive(() {
        if (!mounted || token != _token) return;
        if (isLast) {
          setState(() => _banner = null);
          _finish();
          return;
        }
        setState(() {
          _banner = null;
          s.roundDone = false;
          s.roundMistakes = 0;
          s.roundHint = false;
          _hint = false;
          _roundIndex++;
        });
      });
    }));
  }

  void _finish() {
    final s = _stats;
    final earned = computeStars(mistakes: s.mistakes, hints: s.hints);
    AppStore.instance.levelCompleted(
      widget.levelId,
      CompletionInput(stars: earned, mistakes: s.mistakes, hints: s.hints, durationMs: DateTime.now().millisecondsSinceEpoch - s.startedAt),
      '${levelLabel(_level)} — $earned bintang',
    );
    setState(() {
      _stars = earned;
      _phase = _Phase.result;
    });
    SfxService.instance.play(Sfx.win);
    Haptics.success();
    for (var i = 1; i <= earned; i++) {
      _later(350 + i * 350 + 380, () => SfxService.instance.play(Sfx.star));
    }
    unawaited(say('${praiseFor(earned)} Kamu mendapat $earned bintang.', Tone.good));
  }

  // ------------------------------------------------------------------
  // Kontrol permainan
  // ------------------------------------------------------------------

  void _startGame() {
    SfxService.instance.play(Sfx.select);
    Haptics.tap();
    SpeechService.instance.stop();
    _token++;
    final fresh = widget.createRounds();
    setState(() {
      _rounds = fresh;
      _roundIndex = 0;
      _stats = _Stats();
      _pending = null;
      _paused = false;
      _hint = false;
      _banner = null;
      _playKey++;
      _phase = _Phase.play;
    });
    AppStore.instance.levelStarted(widget.levelId);
  }

  void _openPause() {
    SpeechService.instance.stop();
    SfxService.instance.play(Sfx.open);
    setState(() => _paused = true);
  }

  void _resume() {
    SfxService.instance.play(Sfx.tap);
    setState(() => _paused = false);
    final pending = _pending;
    _pending = null;
    if (pending != null) {
      pending();
    } else {
      unawaited(SpeechService.instance.speak(_instruction));
    }
  }

  void _replayInstruction() {
    SfxService.instance.play(Sfx.tap);
    final text = switch (_phase) {
      _Phase.start => widget.intro,
      _Phase.result => _bubbleText,
      _Phase.play => _instruction,
    };
    unawaited(say(text, _phase == _Phase.result ? Tone.good : Tone.info));
  }

  void _askHint() {
    if (_stats.roundDone) return;
    SfxService.instance.play(Sfx.select);
    _activateHint();
    unawaited(say('Ini bantuannya. Lihat yang bersinar kuning, ya!'));
  }

  void _exitToHub() {
    SpeechService.instance.stop();
    AppNav.goToHub(context, _unit.number);
  }

  void _goNext() {
    SpeechService.instance.stop();
    final next = _next;
    if (next != null) {
      AppNav.replaceWithLevel(context, next);
    } else {
      AppNav.goToHub(context, _unit.number);
    }
  }

  void _toggleVoice() {
    final s = AppStore.instance.settings;
    AppStore.instance.updateSettings(s.copyWith(voice: !s.voice));
  }

  void _toggleSfx() {
    final s = AppStore.instance.settings;
    AppStore.instance.updateSettings(s.copyWith(sfx: !s.sfx));
  }

  // ------------------------------------------------------------------
  // Tampilan
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    // Tinggi yang benar-benar terpakai (tanpa bilah status, poni, indikator
    // Home), mis. iPhone SE: 568 - 20 = 548 → tata letak ringkas.
    final short = MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical <= 560;
    final record = AppStore.instance.profile.levels[widget.levelId];
    final current = _phase == _Phase.play && _rounds.isNotEmpty ? _rounds[_roundIndex] : null;
    final next = _next;

    return PopScope(
      canPop: _phase != _Phase.play,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          SpeechService.instance.stop();
          return;
        }
        if (_paused) {
          _resume();
        } else {
          _openPause();
        }
      },
      child: GameThemeScope(
        theme: theme,
        child: Material(
          color: theme.background,
          child: DefaultTextStyle(
            style: TextStyle(fontFamily: gameFont, color: theme.ink, fontWeight: FontWeight.w600, fontSize: 16, height: 1.2),
            child: Stack(
              children: [
                Positioned.fill(child: IgnorePointer(child: ClipRect(child: widget.scenery))),
                SafeArea(
                  child: Column(
                    children: [
                      _Hud(
                        level: _level,
                        playing: _phase == _Phase.play,
                        rounds: _rounds.length,
                        roundIndex: _roundIndex,
                        roundCelebrating: _banner != null,
                        hint: _hint,
                        short: short,
                        onPause: _openPause,
                        onBack: () {
                          SpeechService.instance.stop();
                          Navigator.of(context).maybePop();
                        },
                        onHint: _askHint,
                        onListen: _replayInstruction,
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            if (current != null)
                              Positioned.fill(
                                child: _RoundHost(
                                  key: ValueKey('$_playKey-$_roundIndex'),
                                  round: current,
                                  core: this,
                                  hint: _hint,
                                ),
                              ),
                            if (_banner != null)
                              Positioned(
                                top: 12,
                                left: 0,
                                right: 0,
                                child: Center(child: _RoundBanner(key: ValueKey(_bannerKey), text: _banner!)),
                              ),
                          ],
                        ),
                      ),
                      if (_phase == _Phase.play)
                        Padding(
                          padding: EdgeInsets.fromLTRB(12, 4, 12, short ? 6 : 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _MascotAvatar(mascot: widget.mascot, cheer: _cheer, size: short ? 56 : 84),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: _SpeechBubble(
                                    key: ValueKey(_bubbleKey),
                                    text: _bubbleText,
                                    tone: _bubbleTone,
                                    short: short,
                                    onReplay: _replayInstruction,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (_phase == _Phase.start)
                  Positioned.fill(
                    child: _StartScreen(
                      level: _level,
                      intro: widget.intro,
                      cover: widget.cover,
                      bestStars: record?.bestStars ?? 0,
                      plays: record?.completions ?? 0,
                      mascot: widget.mascot,
                      onPlay: _startGame,
                      onListen: _replayInstruction,
                    ),
                  ),
                if (_phase == _Phase.result)
                  Positioned.fill(
                    child: _ResultScreen(
                      stars: _stars,
                      best: math.max(_stars, record?.bestStars ?? 0),
                      mascot: widget.mascot,
                      short: short,
                      nextLabel: next != null ? 'Lanjut ke Level ${next.number}' : 'Selesai Unit',
                      onNext: _goNext,
                      onReplay: _startGame,
                      onMenu: _exitToHub,
                    ),
                  ),
                if (_paused && _phase == _Phase.play)
                  Positioned.fill(
                    child: ListenableBuilder(
                      listenable: AppStore.instance,
                      builder: (context, _) => _PauseMenu(
                        voice: AppStore.instance.settings.voice,
                        sound: AppStore.instance.settings.sfx,
                        onResume: _resume,
                        onRestart: _startGame,
                        onExit: _exitToHub,
                        onToggleVoice: _toggleVoice,
                        onToggleSound: _toggleSfx,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// Komponen pendukung
// ======================================================================

class _RoundHost extends StatefulWidget {
  const _RoundHost({super.key, required this.round, required this.core, required this.hint});

  final RoundDef round;
  final GameCore core;
  final bool hint;

  @override
  State<_RoundHost> createState() => _RoundHostState();
}

class _RoundHostState extends State<_RoundHost> with SingleTickerProviderStateMixin implements RoundTimers {
  final List<Timer> _timers = [];
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 450))..forward();

  @override
  void after(int ms, VoidCallback fn) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      if (mounted) fn();
    });
    _timers.add(timer);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = RoundApi(widget.core, this, hint: widget.hint);
    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_enter.value);
        return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child));
      },
      child: widget.round.build(api),
    );
  }
}

/// Isi ronde yang tetap di tengah. Bila layar terlalu pendek (mis. iPhone
/// SE, jendela kecil iPad/Mac), isi dikecilkan sampai [minScale] agar semua
/// pilihan tetap terlihat tanpa menggulir; sisanya baru bisa digulir.
class RoundScroll extends StatelessWidget {
  const RoundScroll({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8), this.minScale = 0.7});

  final Widget child;
  final EdgeInsets padding;
  final double minScale;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final height = math.max(0.0, box.maxHeight - padding.vertical);
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height,
              minWidth: math.max(0, box.maxWidth - padding.horizontal),
            ),
            child: Center(child: FitToHeight(maxHeight: height, minScale: minScale, child: child)),
          ),
        );
      },
    );
  }
}

/// Mengecilkan [child] secukupnya (tidak lebih kecil dari [minScale]) agar
/// tingginya muat dalam [maxHeight]. Saat dikecilkan, anak ditata pada lebar
/// yang lebih besar lalu diskalakan, sehingga tetap memenuhi lebar yang ada
/// (isi `Wrap` pun bisa kembali berdampingan). Bila sudah muat, tata letaknya
/// sama persis seperti tanpa widget ini.
class FitToHeight extends SingleChildRenderObjectWidget {
  const FitToHeight({super.key, required this.maxHeight, this.minScale = 0.7, super.child});

  final double maxHeight;
  final double minScale;

  @override
  RenderFitToHeight createRenderObject(BuildContext context) => RenderFitToHeight(maxHeight: maxHeight, minScale: minScale);

  @override
  void updateRenderObject(BuildContext context, RenderFitToHeight renderObject) {
    renderObject
      ..maxHeight = maxHeight
      ..minScale = minScale;
  }
}

class RenderFitToHeight extends RenderProxyBox {
  RenderFitToHeight({required double maxHeight, required double minScale})
      : _maxHeight = maxHeight, // ignore: prefer_initializing_formals
        _minScale = minScale; // ignore: prefer_initializing_formals

  static const double _step = 0.05;

  double _maxHeight;
  set maxHeight(double value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  double _minScale;
  set minScale(double value) {
    if (value == _minScale) return;
    _minScale = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// Skala yang sedang dipakai (1 = ukuran asli).
  double get scale => _scale;

  /// Mencari skala terbesar (turun per 5%) yang membuat tinggi anak muat.
  (double, Size) _fit(BoxConstraints constraints, Size Function(BoxConstraints) measure) {
    final maxWidth = constraints.maxWidth;
    var scale = 1.0;
    while (true) {
      final size = measure(BoxConstraints(maxWidth: maxWidth.isFinite ? maxWidth / scale : double.infinity));
      final fits = !_maxHeight.isFinite || size.height * scale <= _maxHeight + 0.5;
      if (fits || scale - _step < _minScale - 1e-9) return (scale, size);
      scale = (scale - _step).clamp(_minScale, 1.0);
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final (scale, size) = _fit(constraints, child.getDryLayout);
    return constraints.constrain(size * scale);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      _scale = 1;
      size = constraints.smallest;
      return;
    }
    final (scale, childSize) = _fit(constraints, (c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    _scale = scale;
    size = constraints.constrain(childSize * scale);
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_scale == 1) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer as TransformLayer? : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _scale == 1 ? null : _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_scale != 1) transform.multiply(_transform);
  }
}

class _Hud extends StatelessWidget {
  const _Hud({
    required this.level,
    required this.playing,
    required this.rounds,
    required this.roundIndex,
    required this.roundCelebrating,
    required this.hint,
    required this.short,
    required this.onPause,
    required this.onBack,
    required this.onHint,
    required this.onListen,
  });

  final LevelDef level;
  final bool playing;
  final int rounds;
  final int roundIndex;
  final bool roundCelebrating;
  final bool hint;
  final bool short;
  final VoidCallback onPause;
  final VoidCallback onBack;
  final VoidCallback onHint;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final size = short ? 46.0 : 54.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          playing
              ? GIconButton(icon: Icons.pause_rounded, label: 'Jeda permainan', onPressed: onPause, size: size)
              : GIconButton(icon: Icons.chevron_left_rounded, label: 'Kembali ke menu unit', onPressed: onBack, size: size),
          const SizedBox(width: 8),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFFFF),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 4))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'UNIT ${level.unit} · LEVEL ${level.number}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: theme.ink.withValues(alpha: 0.6), height: 1.1),
                          ),
                          Text(level.game, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.15)),
                        ],
                      ),
                    ),
                    if (playing && rounds > 0) ...[
                      const SizedBox(width: 12),
                      Semantics(
                        label: 'Ronde ${roundIndex + 1} dari $rounds',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < rounds; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              _RoundDot(index: i, done: i < roundIndex || (i == roundIndex && roundCelebrating), current: i == roundIndex),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          playing
              ? GIconButton(
                  icon: hint ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded,
                  iconColor: hint ? const Color(0xFFC48600) : null,
                  background: hint ? const Color(0xFFFFF4C2) : Colors.white,
                  label: 'Minta bantuan',
                  onPressed: onHint,
                  size: size,
                )
              : ValueListenableBuilder<bool>(
                  valueListenable: SpeechService.instance.speaking,
                  builder: (context, speaking, _) => GIconButton(
                    icon: Icons.volume_up_rounded,
                    iconColor: speaking ? theme.accent : null,
                    label: 'Dengarkan lagi',
                    onPressed: onListen,
                    size: size,
                  ),
                ),
        ],
      ),
    );
  }
}

class _RoundDot extends StatelessWidget {
  const _RoundDot({required this.index, required this.done, required this.current});
  final int index;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return AnimatedScale(
      scale: current && !done ? 1.1 : 1,
      duration: const Duration(milliseconds: 200),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? GColors.gold : (current ? Colors.white : const Color(0xFFF1F5F9)),
          border: Border.all(color: done ? const Color(0xFFF5B50A) : (current ? theme.accent : const Color(0xFFCBD5E1)), width: 2),
        ),
        alignment: Alignment.center,
        child: done
            ? const Icon(Icons.star_rounded, size: 15, color: Colors.white)
            : Text('${index + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: theme.ink.withValues(alpha: 0.7), height: 1)),
      ),
    );
  }
}

class _RoundBanner extends StatefulWidget {
  const _RoundBanner({super.key, required this.text});
  final String text;

  @override
  State<_RoundBanner> createState() => _RoundBannerState();
}

class _RoundBannerState extends State<_RoundBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          double dy;
          double scale;
          double opacity;
          if (t < 0.15) {
            final k = t / 0.15;
            dy = -30 * (1 - k);
            scale = 0.8 + 0.25 * k;
            opacity = k;
          } else if (t < 0.25) {
            dy = 0;
            scale = 1.05 - 0.05 * ((t - 0.15) / 0.1);
            opacity = 1;
          } else if (t < 0.85) {
            dy = 0;
            scale = 1;
            opacity = 1;
          } else {
            final k = (t - 0.85) / 0.15;
            dy = -10 * k;
            scale = 1;
            opacity = 1 - k;
          }
          return Opacity(opacity: opacity.clamp(0, 1), child: Transform.translate(offset: Offset(0, dy), child: Transform.scale(scale: scale, child: child)));
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: GColors.gold,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [BoxShadow(color: GColors.goldDark, offset: Offset(0, 6))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Colors.white, size: 26),
                  const SizedBox(width: 8),
                  Text(widget.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: GColors.goldInk)),
                ],
              ),
            ),
            const StarBurst(),
          ],
        ),
      ),
    );
  }
}

class _MascotAvatar extends StatelessWidget {
  const _MascotAvatar({required this.mascot, required this.cheer, required this.size});
  final MascotName mascot;
  final int cheer;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Pulse(
          trigger: cheer,
          scale: 1.15,
          child: ValueListenableBuilder<bool>(
            valueListenable: SpeechService.instance.speaking,
            builder: (context, speaking, child) => speaking ? Talk(child: child!) : Bob(child: child!),
            child: MascotFace(mascot: mascot, size: size, border: 4),
          ),
        ),
        Positioned(
          bottom: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: theme.accent,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3)],
            ),
            child: Text(mascot.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
        ),
      ],
    );
  }
}

/// Wajah maskot dalam lingkaran (dipakai di dok, layar mulai, layar hasil).
class MascotFace extends StatelessWidget {
  const MascotFace({super.key, required this.mascot, required this.size, this.border = 3, this.borderColor = Colors.white});
  final MascotName mascot;
  final double size;
  final double border;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFF4D6),
        border: Border.all(color: borderColor, width: border),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 6))],
      ),
      child: ClipOval(child: Image.asset(mascot.asset, fit: BoxFit.cover, semanticLabel: mascot.label)),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({super.key, required this.text, required this.tone, required this.short, required this.onReplay});
  final String text;
  final Tone tone;
  final bool short;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final (Color border, Color bg) = switch (tone) {
      Tone.good => (GColors.green, const Color(0xFFF0FFF4)),
      Tone.gentle => (GColors.amber, const Color(0xFFFFFAF0)),
      Tone.info => (Colors.white, Colors.white),
    };
    return PopIn(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.fromLTRB(16, short ? 5 : 10, 10, short ? 5 : 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: border, width: 4),
            boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 6))],
          ),
          child: Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Expanded(
                  child: Text(text, style: TextStyle(fontSize: short ? 15 : 17, fontWeight: FontWeight.w700, height: 1.25)),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: SpeechService.instance.speaking,
                  builder: (context, speaking, _) => Pressable(
                    onTap: onReplay,
                    semanticLabel: 'Dengarkan lagi',
                    builder: (context, pressed) => AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      width: 48,
                      height: 48,
                      transform: Matrix4.translationValues(0, pressed ? 4 : 0, 0),
                      decoration: BoxDecoration(
                        color: theme.accent,
                        shape: BoxShape.circle,
                        boxShadow: [if (!pressed) BoxShadow(color: theme.accentDark, offset: const Offset(0, 4))],
                      ),
                      child: Talk(active: speaking, child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 26)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartScreen extends StatelessWidget {
  const _StartScreen({
    required this.level,
    required this.intro,
    required this.cover,
    required this.bestStars,
    required this.plays,
    required this.mascot,
    required this.onPlay,
    required this.onListen,
  });

  final LevelDef level;
  final String intro;
  final Widget cover;
  final int bestStars;
  final int plays;
  final MascotName mascot;
  final VoidCallback onPlay;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 640;
      final coverBox = ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: Color.lerp(Colors.white, theme.accent, 0.14)!,
          child: AspectRatio(aspectRatio: 4 / 3, child: cover),
        ),
      );
      final info = Column(
        crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: theme.accent, borderRadius: BorderRadius.circular(999)),
            child: Text('UNIT ${level.unit} · LEVEL ${level.number}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1, color: Colors.white)),
          ),
          const SizedBox(height: 8),
          Text(level.game, textAlign: wide ? TextAlign.left : TextAlign.center, style: TextStyle(fontSize: wide ? 36 : 30, fontWeight: FontWeight.w800, height: 1)),
          const SizedBox(height: 4),
          Text('${level.title} · ${level.place}',
              textAlign: wide ? TextAlign.left : TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.ink.withValues(alpha: 0.7))),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: SpeechService.instance.speaking,
                builder: (context, speaking, child) => Talk(active: speaking, child: child!),
                child: MascotFace(mascot: mascot, size: 56),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Pressable(
                  onTap: onListen,
                  semanticLabel: 'Dengarkan cerita: $intro',
                  builder: (context, pressed) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFF4F8FB), borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(intro, style: TextStyle(fontSize: wide ? 16 : 14, fontWeight: FontWeight.w600, height: 1.3))),
                        const SizedBox(width: 8),
                        Icon(Icons.volume_up_rounded, color: theme.accent, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: wide ? WrapAlignment.start : WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              GButton(
                label: plays > 0 ? 'MAIN LAGI' : 'MAINKAN',
                icon: Icons.play_arrow_rounded,
                style: GButtonStyle.gold,
                fontSize: 20,
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 11),
                onPressed: onPlay,
              ),
              if (plays > 0)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StarRow(value: bestStars, size: 28),
                    Text('BINTANG TERBAIK',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: theme.ink.withValues(alpha: 0.6))),
                  ],
                ),
            ],
          ),
        ],
      );
      final card = Container(
        constraints: const BoxConstraints(maxWidth: 768),
        padding: EdgeInsets.all(wide ? 28 : 20),
        decoration: BoxDecoration(
          color: const Color(0xF2FFFFFF),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: const [
            BoxShadow(color: Color(0x1A000000), offset: Offset(0, 10)),
            BoxShadow(color: Color(0x2E000000), offset: Offset(0, 24), blurRadius: 48),
          ],
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: math.min(300, (math.min(768, box.maxWidth) - 56) * 0.42), child: coverBox),
                  const SizedBox(width: 24),
                  Expanded(child: info),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [ConstrainedBox(constraints: const BoxConstraints(maxWidth: 300), child: coverBox), const SizedBox(height: 16), info],
              ),
      );
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 80, 16, 16 + MediaQuery.paddingOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 96 - MediaQuery.paddingOf(context).vertical)),
          child: Center(child: PopIn(child: card)),
        ),
      );
    });
  }
}

class _ResultScreen extends StatelessWidget {
  const _ResultScreen({
    required this.stars,
    required this.best,
    required this.mascot,
    required this.short,
    required this.nextLabel,
    required this.onNext,
    required this.onReplay,
    required this.onMenu,
  });

  final int stars;
  final int best;
  final MascotName mascot;
  final bool short;
  final String nextLabel;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final compact = MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical <= 520;
    return ColoredBox(
      color: const Color(0x730A1E32),
      child: Stack(
        children: [
          const Positioned.fill(child: Confetti()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, compact ? 12 : 56, 16, 16),
                child: PopIn(
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        constraints: const BoxConstraints(maxWidth: 448),
                        padding: EdgeInsets.all(compact ? 16 : 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10)),
                            BoxShadow(color: Color(0x4D000000), offset: Offset(0, 30), blurRadius: 60),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: compact ? 0 : 40),
                            Text('LEVEL SELESAI!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2, color: theme.accent)),
                            const SizedBox(height: 4),
                            Text(praiseFor(stars), textAlign: TextAlign.center, style: TextStyle(fontSize: compact ? 24 : 30, fontWeight: FontWeight.w800, height: 1.1)),
                            SizedBox(height: compact ? 8 : 20),
                            StarRow(value: stars, size: compact ? 48 : 64, animate: true),
                            SizedBox(height: compact ? 8 : 20),
                            if (best > stars)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text('Bintang terbaikmu: $best',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.ink.withValues(alpha: 0.6))),
                              ),
                            GButton(label: nextLabel, trailingIcon: Icons.chevron_right_rounded, expand: true, onPressed: onNext),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: GButton(label: 'Ulangi', icon: Icons.replay_rounded, style: GButtonStyle.white, fontSize: 16, onPressed: onReplay)),
                                const SizedBox(width: 12),
                                Expanded(child: GButton(label: 'Menu', icon: Icons.home_rounded, style: GButtonStyle.white, fontSize: 16, onPressed: onMenu)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (!compact)
                        Positioned(top: -48, child: Bob(child: MascotFace(mascot: mascot, size: 96, border: 4))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseMenu extends StatelessWidget {
  const _PauseMenu({
    required this.voice,
    required this.sound,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
    required this.onToggleVoice,
    required this.onToggleSound,
  });

  final bool voice;
  final bool sound;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;
  final VoidCallback onToggleVoice;
  final VoidCallback onToggleSound;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return ColoredBox(
      color: const Color(0x8C0A1E32),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: 'Menu jeda',
              child: PopIn(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 384),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 40, offset: Offset(0, 20))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Istirahat dulu', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Tekan Lanjutkan kalau sudah siap.',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.ink.withValues(alpha: 0.6))),
                      const SizedBox(height: 20),
                      GButton(label: 'Lanjutkan', icon: Icons.play_arrow_rounded, style: GButtonStyle.gold, expand: true, onPressed: onResume),
                      const SizedBox(height: 12),
                      GButton(label: 'Ulangi Level', icon: Icons.replay_rounded, style: GButtonStyle.white, expand: true, fontSize: 16, onPressed: onRestart),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GButton(
                              label: 'Narasi ${voice ? 'On' : 'Off'}',
                              icon: voice ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                              style: GButtonStyle.white,
                              fontSize: 15,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                              onPressed: onToggleVoice,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GButton(
                              label: 'Efek ${sound ? 'On' : 'Off'}',
                              icon: sound ? Icons.music_note_rounded : Icons.music_off_rounded,
                              style: GButtonStyle.white,
                              fontSize: 15,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                              onPressed: onToggleSound,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GButton(label: 'Keluar ke Menu', icon: Icons.logout_rounded, style: GButtonStyle.white, expand: true, fontSize: 16, onPressed: onExit),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
