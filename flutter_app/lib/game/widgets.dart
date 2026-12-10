import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

// ======================================================================
// Animasi berulang (bob, float, talk, swing, twinkle, spin, quake)
// ======================================================================

typedef LoopBuilder = Widget Function(BuildContext context, double t, Widget child);

/// Animasi berulang ringan; diam bila pengguna memilih kurangi animasi.
class Loop extends StatefulWidget {
  const Loop({super.key, required this.period, required this.builder, required this.child, this.phase = 0, this.reverse = false});

  final Duration period;
  final LoopBuilder builder;
  final Widget child;

  /// Pergeseran fase awal (0–1).
  final double phase;
  final bool reverse;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.period, value: widget.phase % 1);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
      _started = false;
    } else if (!_started) {
      _started = true;
      _c.repeat(reverse: widget.reverse);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => widget.builder(context, _c.value, child!),
    );
  }
}

double _wave(double t) => math.sin(t * 2 * math.pi);

class Bob extends StatelessWidget {
  const Bob({super.key, required this.child, this.amplitude = 8, this.period = const Duration(milliseconds: 2400), this.phase = 0});
  final Widget child;
  final double amplitude;
  final Duration period;
  final double phase;

  @override
  Widget build(BuildContext context) => Loop(
        period: period,
        phase: phase,
        builder: (_, t, child) => Transform.translate(offset: Offset(0, -amplitude * (0.5 - 0.5 * math.cos(t * 2 * math.pi))), child: child),
        child: child,
      );
}

class FloatAnim extends StatelessWidget {
  const FloatAnim({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Loop(
        period: const Duration(milliseconds: 3200),
        builder: (_, t, child) {
          final k = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
          return Transform.translate(
            offset: Offset(0, -10 * k),
            child: Transform.rotate(angle: (-2 + 4 * k) * math.pi / 180, child: child),
          );
        },
        child: child,
      );
}

class Talk extends StatelessWidget {
  const Talk({super.key, required this.child, this.active = true});
  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Loop(
      period: const Duration(milliseconds: 380),
      builder: (_, t, child) {
        final k = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
        return Transform.translate(offset: Offset(0, -3 * k), child: Transform.scale(scale: 1 + 0.04 * k, child: child));
      },
      child: child,
    );
  }
}

class Swing extends StatelessWidget {
  const Swing({super.key, required this.child, this.degrees = 9, this.alignment = Alignment.topCenter});
  final Widget child;
  final double degrees;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Loop(
        period: const Duration(milliseconds: 1100),
        builder: (_, t, child) =>
            Transform.rotate(angle: degrees * _wave(t) * math.pi / 180, alignment: alignment, child: child),
        child: child,
      );
}

class Twinkle extends StatelessWidget {
  const Twinkle({super.key, required this.child, this.phase = 0});
  final Widget child;
  final double phase;

  @override
  Widget build(BuildContext context) => Loop(
        period: const Duration(milliseconds: 2200),
        phase: phase,
        builder: (_, t, child) => Opacity(opacity: 0.25 + 0.75 * (0.5 - 0.5 * math.cos(t * 2 * math.pi)), child: child),
        child: child,
      );
}

class Spin extends StatelessWidget {
  const Spin({super.key, required this.child, this.period = const Duration(seconds: 14)});
  final Widget child;
  final Duration period;

  @override
  Widget build(BuildContext context) => Loop(
        period: period,
        builder: (_, t, child) => Transform.rotate(angle: t * 2 * math.pi, child: child),
        child: child,
      );
}

/// Getaran ruangan saat simulasi gempa.
class Quake extends StatelessWidget {
  const Quake({super.key, required this.child, this.active = true});
  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Loop(
      period: const Duration(milliseconds: 320),
      builder: (_, t, child) {
        const xs = [0.0, -4.0, 4.0, -3.0, 3.0, 0.0];
        const rs = [0.0, -0.6, 0.6, -0.4, 0.4, 0.0];
        final p = t * 5;
        final i = p.floor().clamp(0, 4);
        final f = p - i;
        final x = xs[i] + (xs[i + 1] - xs[i]) * f;
        final r = rs[i] + (rs[i + 1] - rs[i]) * f;
        return Transform.translate(offset: Offset(x, 0), child: Transform.rotate(angle: r * math.pi / 180, child: child));
      },
      child: child,
    );
  }
}

// ======================================================================
// Animasi sekali jalan
// ======================================================================

/// Muncul membesar (0 → 1.15 → 1).
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero, this.duration = const Duration(milliseconds: 450)});
  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static double _curve(double t) {
    if (t < 0.7) return 1.15 * Curves.easeOut.transform((t / 0.7).clamp(0.0, 1.0));
    return 1.15 - 0.15 * Curves.easeInOut.transform(((t - 0.7) / 0.3).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: (_c.value / 0.5).clamp(0.0, 1.0),
        child: Transform.scale(scale: _curve(_c.value), child: child),
      ),
    );
  }
}

/// Bergoyang sekali setiap nilai [trigger] berubah (umpan balik "belum tepat").
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final Object? trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger && widget.trigger != null && !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        if (!_c.isAnimating) return child!;
        const xs = [0.0, -7.0, 6.0, -4.0, 3.0, 0.0];
        const rs = [0.0, -2.0, 2.0, -1.0, 0.0, 0.0];
        final p = _c.value * 5;
        final i = p.floor().clamp(0, 4);
        final f = p - i;
        return Transform.translate(
          offset: Offset(xs[i] + (xs[i + 1] - xs[i]) * f, 0),
          child: Transform.rotate(angle: (rs[i] + (rs[i + 1] - rs[i]) * f) * math.pi / 180, child: child),
        );
      },
    );
  }
}

/// Membesar sesaat setiap [trigger] berubah (sorakan maskot, jawaban benar).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.trigger, required this.child, this.scale = 1.12});
  final Object? trigger;
  final Widget child;
  final double scale;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));

  @override
  void didUpdateWidget(Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger && !reduceMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          final k = t < 0.4 ? t / 0.4 : 1 - (t - 0.4) / 0.6;
          return Transform.scale(scale: 1 + (widget.scale - 1) * k, child: child);
        },
      );
}

// ======================================================================
// Bantuan: cahaya emas berdenyut
// ======================================================================

class HintGlow extends StatelessWidget {
  const HintGlow({super.key, required this.active, required this.child, this.radius = 24, this.ring = true});
  final bool active;
  final Widget child;
  final double radius;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Loop(
      period: const Duration(milliseconds: 1200),
      builder: (_, t, child) {
        final k = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: [
                    BoxShadow(color: GColors.gold.withValues(alpha: 0.95 - 0.3 * k), spreadRadius: 4 + 3 * k),
                    BoxShadow(color: GColors.gold.withValues(alpha: 0.65 - 0.25 * k), blurRadius: 18 + 16 * k, spreadRadius: 6 + 8 * k),
                  ],
                ),
              ),
            ),
            child,
            if (ring)
              Positioned(
                left: -10,
                top: -10,
                right: -10,
                bottom: -10,
                child: IgnorePointer(
                  child: Transform.scale(
                    scale: 1 + 0.12 * k,
                    child: Opacity(
                      opacity: 0.9 - 0.45 * k,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius + 10),
                          border: Border.all(color: GColors.gold, width: 5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

// ======================================================================
// Tombol & kartu
// ======================================================================

/// Efek tekan khas tombol game 3D (turun beberapa piksel saat ditekan).
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.builder, this.onTap, this.enabled = true, this.semanticLabel, this.selected});
  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap;
  final bool enabled;
  final String? semanticLabel;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return Semantics(
      button: true,
      enabled: active,
      label: widget.semanticLabel,
      selected: widget.selected,
      excludeSemantics: widget.semanticLabel != null,
      child: MouseRegion(
        cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: active ? (_) => _set(true) : null,
          onTapUp: active ? (_) => _set(false) : null,
          onTapCancel: active ? () => _set(false) : null,
          onTap: active ? widget.onTap : null,
          child: widget.builder(context, _down && active),
        ),
      ),
    );
  }
}

enum GButtonStyle { accent, gold, white }

class GButton extends StatelessWidget {
  const GButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.style = GButtonStyle.accent,
    this.fontSize = 18,
    this.expand = false,
    this.glow = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
    this.minHeight = 52,
  });

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final GButtonStyle style;
  final double fontSize;
  final bool expand;
  final bool glow;
  final EdgeInsets padding;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final enabled = onPressed != null;
    final (Color fg, Color shadow, Gradient? gradient, Color? bg) = switch (style) {
      GButtonStyle.accent => (Colors.white, theme.accentDark, null, theme.accent),
      GButtonStyle.gold => (
          GColors.goldInk,
          GColors.goldDark,
          const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFD75E), Color(0xFFF5B50A)]),
          null
        ),
      GButtonStyle.white => (theme.ink, const Color(0xFFC9D6DE), null, Colors.white),
    };
    final button = Pressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) {
        final content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, color: fg, size: fontSize + 6), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: gameFont, fontWeight: FontWeight.w800, fontSize: fontSize, color: fg, height: 1.1),
              ),
            ),
            if (trailingIcon != null) ...[const SizedBox(width: 6), Icon(trailingIcon, color: fg, size: fontSize + 8)],
          ],
        );
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          transform: Matrix4.translationValues(0, pressed ? 5 : 0, 0),
          constraints: BoxConstraints(minHeight: minHeight, minWidth: minHeight),
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            gradient: gradient,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(color: shadow, offset: Offset(0, pressed ? 1 : 6)),
              if (!pressed) const BoxShadow(color: Color(0x2E000000), offset: Offset(0, 10), blurRadius: 18),
            ],
          ),
          child: Center(widthFactor: expand ? null : 1, child: content),
        );
      },
    );
    final body = enabled ? button : Opacity(opacity: 0.55, child: ColorFiltered(colorFilter: _greyscale, child: button));
    return HintGlow(active: glow && enabled, radius: 999, ring: false, child: body);
  }
}

const ColorFilter _greyscale = ColorFilter.matrix(<double>[
  0.6, 0.35, 0.05, 0, 0, //
  0.2, 0.75, 0.05, 0, 0, //
  0.2, 0.35, 0.45, 0, 0, //
  0, 0, 0, 1, 0,
]);

class GIconButton extends StatelessWidget {
  const GIconButton({super.key, required this.icon, required this.onPressed, required this.label, this.background = Colors.white, this.iconColor, this.size = 54});
  final IconData icon;
  final VoidCallback onPressed;
  final String label;
  final Color background;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: size,
        height: size,
        transform: Matrix4.translationValues(0, pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: const Color(0x24000000), offset: Offset(0, pressed ? 1 : 5)),
            if (!pressed) const BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8), blurRadius: 16),
          ],
        ),
        child: Icon(icon, size: size * 0.48, color: iconColor ?? theme.ink),
      ),
    );
  }
}

enum OptionState { idle, correct, wrong, dim }

/// Kartu pilihan bergaya game (putih, bayangan tebal, status benar/belum tepat).
class GCard extends StatelessWidget {
  const GCard({
    super.key,
    required this.child,
    this.state = OptionState.idle,
    this.hint = false,
    this.onTap,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(8),
    this.semanticLabel,
    this.shakeTrigger,
    this.radius = 24,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final OptionState state;
  final bool hint;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final EdgeInsets padding;
  final String? semanticLabel;
  final Object? shakeTrigger;
  final double radius;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final border = switch (state) {
      OptionState.correct => GColors.green,
      OptionState.wrong => GColors.amber,
      _ => borderColor ?? const Color(0xE6FFFFFF),
    };
    final bg = switch (state) {
      OptionState.correct => GColors.greenBg,
      OptionState.wrong => GColors.amberBg,
      _ => color ?? Colors.white,
    };
    Widget card = Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: height,
        padding: padding,
        transform: Matrix4.translationValues(0, pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border, width: 4),
          boxShadow: [
            BoxShadow(color: GColors.cardShadow, offset: Offset(0, pressed ? 2 : 7)),
            if (!pressed) const BoxShadow(color: Color(0x2417324D), offset: Offset(0, 14), blurRadius: 26),
          ],
        ),
        child: child,
      ),
    );
    card = Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        if (state == OptionState.correct)
          const Positioned(right: -8, top: -8, child: PopIn(child: CheckBadge())),
      ],
    );
    card = Shake(trigger: state == OptionState.wrong ? shakeTrigger : null, child: card);
    if (state == OptionState.correct) card = Pulse(trigger: state, child: card);
    if (state == OptionState.dim) card = Opacity(opacity: 0.45, child: card);
    return HintGlow(active: hint, radius: radius, child: card);
  }
}

class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: GColors.green,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Icon(Icons.check_rounded, color: Colors.white, size: size * 0.7),
      );
}

/// Label pil putih (judul soal, penghitung, dll).
class GPill extends StatelessWidget {
  const GPill({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 7), this.color = const Color(0xE6FFFFFF)});
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18), child: child),
      );
}

// ======================================================================
// Bintang, konfeti, percikan
// ======================================================================

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.value, this.size = 36, this.animate = false});
  final int value;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var n = 1; n <= 3; n++)
          Padding(
            padding: EdgeInsets.only(left: n == 1 ? 0 : 6, bottom: n == 2 ? 8 : 0),
            child: _star(n <= value, animate && n <= value ? Duration(milliseconds: 350 + n * 350) : null),
          ),
      ],
    );
  }

  Widget _star(bool on, Duration? delay) {
    final star = Icon(Icons.star_rounded, size: size, color: on ? GColors.gold : const Color(0xFFE2E8F0),
        shadows: [Shadow(color: on ? const Color(0xFFE8A400) : const Color(0xFFCBD5E1), offset: const Offset(0, 2))]);
    if (delay == null) return star;
    return _StarIn(delay: delay, child: star);
  }
}

class _StarIn extends StatefulWidget {
  const _StarIn({required this.delay, required this.child});
  final Duration delay;
  final Widget child;

  @override
  State<_StarIn> createState() => _StarInState();
}

class _StarInState extends State<_StarIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          final scale = t < 0.7 ? 1.25 * Curves.easeOut.transform((t / 0.7).clamp(0.0, 1.0)) : 1.25 - 0.25 * ((t - 0.7) / 0.3);
          final rot = t < 0.7 ? -60 + 70 * (t / 0.7) : 10 - 10 * ((t - 0.7) / 0.3);
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.rotate(angle: rot * math.pi / 180, child: Transform.scale(scale: scale, child: child)),
          );
        },
      );
}

const List<Color> _confettiColors = [
  Color(0xFFFFD640), Color(0xFF18A7A2), Color(0xFFF2643A), Color(0xFF3B91CA), Color(0xFF7FBE5B), Color(0xFFE95FA4), Colors.white,
];

/// Hujan konfeti ringan untuk layar hasil.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.count = 42});
  final int count;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiPiece {
  _ConfettiPiece(math.Random r, int i)
      : left = r.nextDouble(),
        color = _confettiColors[i % _confettiColors.length],
        dx = (r.nextDouble() - 0.5) * 0.3,
        rot = (r.nextDouble() - 0.5) * 6 * math.pi,
        dur = 2.4 + r.nextDouble() * 1.8,
        delay = r.nextDouble() * 0.8,
        round = r.nextDouble() > 0.6;
  final double left;
  final Color color;
  final double dx;
  final double rot;
  final double dur;
  final double delay;
  final bool round;
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 5000));
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    _pieces = List.generate(widget.count, (i) => _ConfettiPiece(r, i));
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final secs = _c.value * 5;
            return Stack(
              children: [
                for (final p in _pieces)
                  if (secs >= p.delay && secs <= p.delay + p.dur)
                    () {
                      final t = Curves.easeOut.transform(((secs - p.delay) / p.dur).clamp(0.0, 1.0));
                      return Positioned(
                        left: (p.left + p.dx * t) * box.maxWidth,
                        top: -20 + t * (box.maxHeight * 1.05 + 20),
                        child: Transform.rotate(
                          angle: p.rot * t,
                          child: Container(
                            width: 12,
                            height: 18,
                            decoration: BoxDecoration(color: p.color, borderRadius: BorderRadius.circular(p.round ? 999 : 3)),
                          ),
                        ),
                      );
                    }(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Percikan bintang dari tengah induk.
class StarBurst extends StatefulWidget {
  const StarBurst({super.key, this.count = 10});
  final int count;

  @override
  State<StarBurst> createState() => _StarBurstState();
}

class _StarBurstState extends State<StarBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final List<(double, double, double)> _pieces;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    _pieces = List.generate(widget.count, (i) {
      final angle = i / widget.count * math.pi * 2 + r.nextDouble() * 0.4;
      final dist = 80 + r.nextDouble() * 70;
      return (math.cos(angle) * dist, math.sin(angle) * dist, 16 + r.nextDouble() * 14);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              for (final (dx, dy, size) in _pieces)
                Transform.translate(
                  offset: Offset(dx * t, dy * t),
                  child: Opacity(
                    opacity: 1 - _c.value,
                    child: Transform.scale(
                      scale: 0.3 + 0.7 * t,
                      child: Icon(Icons.star_rounded, size: size, color: GColors.gold),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
