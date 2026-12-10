import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';
import '../core/store.dart';
import '../game/widgets.dart' show Bob, Spin, Loop;
import '../services/speech.dart';
import '../ui/shell.dart';

/// Warna kartu level (`.number-card.blue` dst.).
class _CardTone {
  const _CardTone(this.border, this.text);
  final Color border;
  final Color text;
}

const _blue = _CardTone(Color(0xFF2787C4), Color(0xFF287ABE));
const _green = _CardTone(Color(0xFF72AD43), Color(0xFF69B638));
const _orange = _CardTone(Color(0xFFED9817), Color(0xFFE98608));
const _red = _CardTone(Color(0xFFDB5458), Color(0xFFD9484C));

const Map<int, List<_CardTone>> _tones = {
  1: [_blue, _orange, _green],
  2: [_blue, _orange, _green],
  3: [_orange, _blue, _red],
};

const _navy = Color(0xFF173B63);
const _leaf = Color(0xFF21864C);

/// Halaman pilih level per unit (`/stage1`, `/stage2`, `/stage3`).
class UnitHubPage extends StatefulWidget {
  const UnitHubPage({super.key, required this.unit});
  final int unit;

  @override
  State<UnitHubPage> createState() => _UnitHubPageState();
}

class _UnitHubPageState extends State<UnitHubPage> {
  int _active = 1;

  UnitDef get _unit => getUnit(widget.unit);

  @override
  void dispose() {
    SpeechService.instance.stop();
    super.dispose();
  }

  void _speak(LevelDef level) => SpeechService.instance.speak('Level ${level.number}. ${level.title}. Di ${level.place}.');

  void _open(LevelDef level) {
    setState(() => _active = level.number);
    SpeechService.instance.stop();
    Navigator.of(context).pushNamed(level.route);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 760;
    final unit = _unit;
    final tones = _tones[widget.unit]!;

    final cards = [
      for (final (i, level) in unit.levels.indexed)
        _LevelCard(
          level: level,
          tone: tones[i],
          wide: wide,
          selected: _active == level.number,
          onOpen: () => _open(level),
          onSpeak: () => _speak(level),
        ),
    ];

    final board = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LessonHeader(title: 'Unit ${unit.number}: ${unit.title}', subtitle: unit.subtitle, wide: wide),
        SizedBox(height: wide ? 18 : 14),
        if (wide)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1024),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final (i, c) in cards.indexed) ...[if (i > 0) const SizedBox(width: 20), Expanded(child: c)]],
                ),
              ),
            ),
          )
        else
          for (final (i, c) in cards.indexed) ...[if (i > 0) const SizedBox(height: 14), c],
        SizedBox(height: wide ? 24 : 18),
        _Footer(
          wide: wide,
          unit: widget.unit,
          active: _active,
          onPrev: _active > 1 ? () => setState(() => _active--) : null,
          onNext: _active < 3 ? () => setState(() => _active++) : null,
        ),
        if (!wide) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.unit == 3 ? Icons.warning_amber_rounded : Icons.waves_rounded,
                  size: 18, color: widget.unit == 3 ? const Color(0xFFF97316) : const Color(0xFF6A8580)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.unit == 3 ? 'Sentuh ikon suara pada kartu untuk mendengar jenis bencana' : 'Sentuh ikon suara pada kartu untuk mendengar instruksi',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF6A8580), fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFB),
      body: Stack(
        children: [
          if (wide) ...[
            Positioned(left: 0, top: 0, bottom: 0, width: math.min(width * 0.07, 90), child: const _BatikEdge(left: true)),
            Positioned(right: 0, top: 0, bottom: 0, width: math.min(width * 0.07, 90), child: const _BatikEdge(left: false)),
          ],
          SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: wide ? (width * 0.04).clamp(12, 72) + 35 : 8, vertical: wide ? 18 : 10),
              children: [
                Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240), child: board)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tepi batik bertitik hijau-kuning (tablet/desktop).
class _BatikEdge extends StatelessWidget {
  const _BatikEdge({required this.left});
  final bool left;

  @override
  Widget build(BuildContext context) {
    final radius = left
        ? const BorderRadius.horizontal(right: Radius.elliptical(45, 400))
        : const BorderRadius.horizontal(left: Radius.elliptical(45, 400));
    return IgnorePointer(
      child: Opacity(
        opacity: 0.82,
        child: ClipRRect(
          borderRadius: radius,
          child: CustomPaint(painter: _DotsPainter(left: left)),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter({required this.left});
  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE8F5C8));
    final green = Paint()..color = const Color(0xFF7DB348);
    final yellow = Paint()..color = const Color(0xFFF3C72E);
    for (var y = 0.0; y < size.height; y += 14) {
      for (var x = 0.0; x < size.width; x += 14) {
        canvas.drawCircle(Offset(x, y), 1.5, green);
        canvas.drawCircle(Offset(x + 7, y + 7), 1.5, yellow);
      }
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final (dx, color) in [(1.0, const Color(0xFF387C47)), (4.0, const Color(0xFF387C47))]) {
      line.color = color.withValues(alpha: 0.8);
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), line);
    }
    for (final dx in [1.0, 4.0]) {
      line.color = const Color(0xFFD2A719).withValues(alpha: 0.8);
      canvas.drawLine(Offset(size.width - dx, 0), Offset(size.width - dx, size.height), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LessonHeader extends StatelessWidget {
  const _LessonHeader({required this.title, required this.subtitle, required this.wide});
  final String title;
  final String subtitle;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final iconSize = wide ? 48.0 : 38.0;
    Widget sense(IconData icon, String label) => Semantics(
          label: label,
          child: Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE1B829), width: 3)),
            child: Icon(icon, size: wide ? 27 : 21, color: _leaf),
          ),
        );
    return Container(
      constraints: BoxConstraints(minHeight: wide ? 82 : 76),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(38), border: Border.all(color: _navy, width: 3)),
      child: CustomPaint(
        painter: _DashedRRectPainter(inset: wide ? 6 : 4),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 10, vertical: 9),
          child: Row(
            children: [
              sense(Icons.visibility_outlined, 'Lihat'),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    Text(title, textAlign: TextAlign.center, style: TextStyle(color: _leaf, fontSize: wide ? 26 : 17, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Semantics(
                      header: true,
                      child: Text(subtitle,
                          textAlign: TextAlign.center, style: TextStyle(color: _navy, fontSize: wide ? 28 : 18, fontWeight: FontWeight.w700, height: 1.1)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              sense(Icons.hearing_outlined, 'Dengar'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Garis putus-putus hijau di dalam bingkai header (`outline: dashed`).
class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.inset});
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(math.max(0, 35 - inset))));
    final paint = Paint()
      ..color = const Color(0xFF70A84D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.inset != inset;
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.tone, required this.wide, required this.selected, required this.onOpen, required this.onSpeak});
  final LevelDef level;
  final _CardTone tone;
  final bool wide;
  final bool selected;
  final VoidCallback onOpen;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final number = Text(
      '${level.number}',
      style: TextStyle(
        fontSize: wide ? 90 : 70,
        fontWeight: FontWeight.w900,
        color: tone.text,
        height: 0.95,
        shadows: const [Shadow(color: Colors.white, offset: Offset(2, 3))],
      ),
    );
    final title = Text(level.title,
        textAlign: wide ? TextAlign.center : TextAlign.start, style: TextStyle(fontSize: wide ? 24 : 20, fontWeight: FontWeight.w900, color: tone.text, height: 1.15));
    final desc = Opacity(
      opacity: 0.85,
      child: Text(level.place, textAlign: wide ? TextAlign.center : TextAlign.start, style: TextStyle(fontSize: wide ? 16 : 14, fontWeight: FontWeight.w700, color: tone.text)),
    );
    final audio = _AudioButton(color: tone.text, size: wide ? 62 : 54, label: 'Putar instruksi Level ${level.number}', onTap: onSpeak);
    final art = _Illustration(level: level, height: wide ? 120 : 92);

    final content = wide
        ? Column(
            children: [
              number,
              const SizedBox(height: 4),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: title),
              const SizedBox(height: 8),
              desc,
              const SizedBox(height: 12),
              const Spacer(),
              art,
              const SizedBox(height: 16),
              audio,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 64, child: Center(child: number)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Padding(padding: const EdgeInsets.only(right: 76), child: title),
                    const SizedBox(height: 6),
                    desc,
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [Expanded(child: art), const SizedBox(width: 8), audio],
                    ),
                  ],
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      label: 'Level ${level.number}: ${level.title}, ${level.place}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpen,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.translationValues(0, selected ? -5 : 0, 0),
            constraints: BoxConstraints(minHeight: wide ? 420 : 200),
            padding: EdgeInsets.fromLTRB(wide ? 10 : 12, 12, wide ? 10 : 12, wide ? 18 : 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: tone.border, width: 3),
              boxShadow: [BoxShadow(color: const Color(0xFFDFE8DF), offset: Offset(0, selected ? 10 : 5))],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                content,
                Positioned(right: 0, top: 0, child: _LevelStars(id: level.id)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioButton extends StatelessWidget {
  const _AudioButton({required this.color, required this.size, required this.label, required this.onTap});
  final Color color;
  final double size;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
        semanticLabel: label,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color.lerp(color, Colors.black, 0.13)!, offset: const Offset(0, 4))],
          ),
          child: Icon(Icons.volume_up_rounded, size: size * 0.5, color: Colors.white),
        ),
      );
}

/// Penanda bintang terbaik bila level pernah diselesaikan.
class _LevelStars extends StatelessWidget {
  const _LevelStars({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final record = AppStore.instance.profile.levels[id];
          if (record == null || record.completions == 0) return const SizedBox.shrink();
          return Semantics(
            label: 'Sudah selesai, ${record.bestStars} bintang',
            child: ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xF2FFFFFF),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var n = 1; n <= 3; n++)
                      Icon(Icons.star_rounded, size: 18, color: n <= record.bestStars ? const Color(0xFFFFD640) : const Color(0xFFE2E8F0)),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.level, required this.height});
  final LevelDef level;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = height / 120;
    Widget pair(Widget a, Widget b) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [a, SizedBox(width: 16 * s), b]);
    Widget icon(IconData i, double size, Color c) =>
        Icon(i, size: size * s, color: c, shadows: const [Shadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))]);
    final Widget child = switch (level.id) {
      'u1-l1' => Image.asset('assets/images/game/boat.webp', fit: BoxFit.contain, excludeFromSemantics: true),
      'u1-l2' => Image.asset('assets/images/game/market.webp', fit: BoxFit.contain, excludeFromSemantics: true),
      'u1-l3' => Image.asset('assets/images/game/batik.webp', fit: BoxFit.contain, excludeFromSemantics: true),
      'u2-l1' => pair(_Bounce(child: icon(Icons.location_on_rounded, 65, const Color(0xFF3B82F6))), icon(Icons.explore_outlined, 60, const Color(0xFF60A5FA))),
      'u2-l2' => pair(
          Spin(period: const Duration(seconds: 10), child: icon(Icons.wb_sunny_outlined, 70, const Color(0xFFF97316))),
          icon(Icons.dark_mode_outlined, 60, const Color(0xFF4F46E5)),
        ),
      'u2-l3' => pair(icon(Icons.flag_outlined, 70, const Color(0xFFEF4444)), icon(Icons.format_list_numbered_rounded, 65, const Color(0xFF16A34A))),
      'u3-l1' => pair(icon(Icons.monitor_heart_outlined, 70, const Color(0xFFF97316)), icon(Icons.waves_rounded, 65, const Color(0xFF3B82F6))),
      'u3-l2' => pair(_Fade(child: icon(Icons.waves_rounded, 70, const Color(0xFF60A5FA))), icon(Icons.map_outlined, 60, const Color(0xFF16A34A))),
      _ => pair(icon(Icons.local_fire_department_outlined, 75, const Color(0xFFEF4444)), icon(Icons.gpp_maybe_outlined, 60, const Color(0xFFFB923C))),
    };
    return SizedBox(height: height, child: Center(child: child));
  }
}

class _Bounce extends StatelessWidget {
  const _Bounce({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Bob(amplitude: 10, period: const Duration(milliseconds: 1000), child: child);
}

class _Fade extends StatelessWidget {
  const _Fade({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Loop(
        period: const Duration(seconds: 2),
        builder: (_, t, child) => Opacity(opacity: 0.5 + 0.5 * (1 - math.sin(t * math.pi)).abs(), child: child),
        child: child,
      );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.wide, required this.unit, required this.active, required this.onPrev, required this.onNext});
  final bool wide;
  final int unit;
  final int active;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final mascots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: wide ? 140 : 128,
          height: wide ? 100 : 96,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const RadialGradient(colors: [Colors.black, Colors.black, Colors.transparent], stops: [0, 0.65, 1]).createShader(rect),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset('assets/images/ui/cak-dan-ning.webp', fit: BoxFit.cover, alignment: Alignment.topCenter, semanticLabel: 'Cak dan Ning Surabaya'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cak & Ning', style: TextStyle(fontSize: wide ? 20 : 18, fontWeight: FontWeight.w700, color: _leaf, height: 1.2)),
              Opacity(opacity: 0.8, child: Text('Belajar Bersama', style: TextStyle(fontSize: wide ? 16 : 14, color: _leaf))),
            ],
          ),
        ),
      ],
    );

    final progress = ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final completed = AppStore.instance.completedInUnit(unit);
        return Semantics(
          label: 'Progres belajar: $completed dari 3 level dipelajari',
          child: ExcludeSemantics(
            child: Column(
              children: [
                const Text('Progres Belajar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF5A9846))),
                const SizedBox(height: 6),
                Container(
                  height: 26,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: const Color(0xFF6CA850), width: 2)),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 300),
                      widthFactor: (completed / 3).clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF73BB42), borderRadius: BorderRadius.circular(999))),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text('$completed dari 3 Level dipelajari', style: const TextStyle(color: Color(0xFF6E8081), fontSize: 13)),
              ],
            ),
          ),
        );
      },
    );

    Widget button(String label, IconData icon, Color color, VoidCallback? onTap, {bool trailing = false}) => Tap(
          semanticLabel: label,
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minWidth: wide ? 155 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(17)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!trailing) Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 6),
                Flexible(child: Text(label, style: TextStyle(color: Colors.white, fontSize: wide ? 20 : 16, fontWeight: FontWeight.w900))),
                const SizedBox(width: 6),
                if (trailing) Icon(icon, color: Colors.white, size: 28),
              ],
            ),
          ),
        );

    final prev = button('Sebelumnya', Icons.chevron_left_rounded, const Color(0xFF69AE43), onPrev);
    final next = button('Selanjutnya', Icons.chevron_right_rounded, const Color(0xFFF2C30E), onNext, trailing: true);

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: mascots),
          const SizedBox(height: 14),
          progress,
          const SizedBox(height: 14),
          Row(children: [Expanded(child: prev), const SizedBox(width: 12), Expanded(child: next)]),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: Align(alignment: Alignment.centerLeft, child: mascots)),
        const SizedBox(width: 22),
        Expanded(child: progress),
        const SizedBox(width: 22),
        Expanded(
          flex: 2,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Flexible(child: prev), const SizedBox(width: 12), Flexible(child: next)]),
        ),
      ],
    );
  }
}
