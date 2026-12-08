import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart';

/// Ilustrasi vektor ringan untuk permainan. Semua gambar mengikuti ukuran
/// kotak induknya (gambar SVG sama dengan versi web).

/// Emoji yang diskalakan seperti gambar (ikon benda).
class Emo extends StatelessWidget {
  const Emo(this.emoji, {super.key, this.scale = 0.78});
  final String emoji;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final side = math.min(box.maxWidth.isFinite ? box.maxWidth : 64, box.maxHeight.isFinite ? box.maxHeight : 64);
      return Center(
        child: ExcludeSemantics(
          child: Text(emoji, textAlign: TextAlign.center, style: TextStyle(fontSize: side * scale, height: 1.15, fontFamily: null)),
        ),
      );
    });
  }
}

class Sprite extends StatelessWidget {
  const Sprite(this.asset, {super.key, this.fit = BoxFit.contain, this.semanticLabel, this.opacity = 1});
  final String asset;
  final BoxFit fit;
  final String? semanticLabel;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/images/game/$asset.webp', fit: fit, semanticLabel: semanticLabel, excludeFromSemantics: semanticLabel == null);
    return opacity >= 1 ? img : Opacity(opacity: opacity, child: img);
  }
}

class FishArt extends StatelessWidget {
  const FishArt({super.key, this.red = false, this.opacity = 1});
  final bool red;
  final double opacity;

  @override
  Widget build(BuildContext context) => Sprite(red ? 'fish-red' : 'fish-blue', opacity: opacity);
}

Widget _svg(String body, {String viewBox = '0 0 100 100', BoxFit fit = BoxFit.contain}) =>
    SvgPicture.string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$body</svg>', fit: fit, excludeFromSemantics: true);

String _hex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return '#${v.toRadixString(16).padLeft(6, '0')}';
}

/// Motif daun semanggi (4 daun berbentuk hati). [leaves] = jumlah daun tampil.
class Semanggi extends StatelessWidget {
  const Semanggi({super.key, this.leaves = 4, this.color = const Color(0xFF2F9E5B), this.dark = const Color(0xFF1D6B3C), this.highlight = false});
  final int leaves;
  final Color color;
  final Color dark;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    const heart = 'M0 -6 C -10 -22, -30 -14, -22 2 C -16 12, -4 18, 0 26 C 4 18, 16 12, 22 2 C 30 -14, 10 -22, 0 -6 Z';
    final b = StringBuffer();
    if (highlight) b.write('<circle r="56" fill="#fff4c2"/>');
    for (var i = 0; i < 4; i++) {
      final on = i < leaves;
      final deg = i * 90;
      b.write('<g transform="rotate($deg) translate(0 -26) rotate(180)" opacity="${on ? 1 : 0.18}">');
      b.write('<path d="$heart" fill="${on ? _hex(color) : '#9ca3af'}" stroke="${on ? _hex(dark) : '#6b7280'}" stroke-width="3"${on ? '' : ' stroke-dasharray="5 4"'}/>');
      if (on) b.write('<path d="M0 -2 L0 20" stroke="${_hex(dark)}" stroke-width="2.5" stroke-linecap="round" opacity=".6"/>');
      b.write('</g>');
    }
    b.write('<circle r="7" fill="#f5b50a" stroke="#c48600" stroke-width="2.5"/>');
    return _svg(b.toString(), viewBox: '-60 -60 120 120');
  }
}

class HouseArt extends StatelessWidget {
  const HouseArt({
    super.key,
    this.wall = const Color(0xFFF8E3C4),
    this.roof = const Color(0xFFC2410C),
    this.door = const Color(0xFF2563EB),
    this.label,
    this.flower = false,
  });
  final Color wall;
  final Color roof;
  final Color door;
  final String? label;
  final bool flower;

  @override
  Widget build(BuildContext context) {
    final b = StringBuffer()
      ..write('<rect x="16" y="44" width="68" height="50" rx="4" fill="${_hex(wall)}" stroke="#7c4a1e" stroke-width="3"/>')
      ..write('<path d="M8 48 L50 12 L92 48 Z" fill="${_hex(roof)}" stroke="#7c2d12" stroke-width="3" stroke-linejoin="round"/>')
      ..write('<rect x="40" y="62" width="20" height="32" rx="3" fill="${_hex(door)}" stroke="#1e293b" stroke-width="2.5"/>')
      ..write('<circle cx="55" cy="79" r="2" fill="#fde68a"/>')
      ..write('<rect x="22" y="55" width="13" height="13" rx="2" fill="#bfe6ff" stroke="#7c4a1e" stroke-width="2"/>')
      ..write('<rect x="65" y="55" width="13" height="13" rx="2" fill="#bfe6ff" stroke="#7c4a1e" stroke-width="2"/>');
    if (label != null) b.write('<circle cx="50" cy="36" r="9" fill="#fff" stroke="#7c2d12" stroke-width="2"/>');
    if (flower) {
      b.write('<circle cx="12" cy="88" r="6" fill="#ec4899"/><circle cx="12" cy="88" r="2.4" fill="#fde047"/>'
          '<circle cx="88" cy="88" r="6" fill="#ec4899"/><circle cx="88" cy="88" r="2.4" fill="#fde047"/>');
    }
    final art = _svg(b.toString());
    if (label == null) return art;
    // Nomor rumah sebagai teks Flutter (tajam & memakai font game).
    return LayoutBuilder(builder: (context, box) {
      final s = math.min(box.maxWidth, box.maxHeight);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: art),
          Positioned(
            left: (box.maxWidth - s) / 2 + s * 0.41,
            top: (box.maxHeight - s) / 2 + s * 0.27,
            width: s * 0.18,
            height: s * 0.18,
            child: FittedBox(
              child: Text(label!, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF7C2D12), height: 1)),
            ),
          ),
        ],
      );
    });
  }
}

class TreeArt extends StatelessWidget {
  const TreeArt({super.key});

  @override
  Widget build(BuildContext context) => _svg('<rect x="44" y="58" width="12" height="34" rx="3" fill="#8b5a2b"/>'
      '<circle cx="50" cy="40" r="28" fill="#3fa34d"/><circle cx="32" cy="52" r="16" fill="#4cb85a"/>'
      '<circle cx="68" cy="52" r="16" fill="#4cb85a"/><circle cx="42" cy="30" r="8" fill="#6fd17b" opacity=".8"/>');
}

/// Siluet Tugu Pahlawan Surabaya (monumen berbentuk paku terbalik).
class TuguArt extends StatelessWidget {
  const TuguArt({super.key, this.color = const Color(0xFFF3EFE6), this.stroke = const Color(0xFF5B6472)});
  final Color color;
  final Color stroke;

  @override
  Widget build(BuildContext context) {
    final s = _hex(stroke);
    final b = StringBuffer()
      ..write('<rect x="6" y="146" width="48" height="10" rx="2" fill="#cbd5e1" stroke="$s" stroke-width="2"/>')
      ..write('<rect x="14" y="136" width="32" height="12" rx="2" fill="#e2e8f0" stroke="$s" stroke-width="2"/>')
      ..write('<path d="M20 136 L24 30 Q30 18 36 30 L40 136 Z" fill="${_hex(color)}" stroke="$s" stroke-width="2.5" stroke-linejoin="round"/>');
    for (final y in [52, 72, 92, 112]) {
      final inset = (136 - y) * 4 / 106;
      b.write('<path d="M${20 + inset} $y L${40 - inset} $y" stroke="$s" stroke-width="1.5" opacity=".35"/>');
    }
    b.write('<path d="M24 30 Q30 8 36 30" fill="none" stroke="$s" stroke-width="2.5"/>');
    return _svg(b.toString(), viewBox: '0 0 60 160');
  }
}

/// Bendera berkibar: tiang statis + kain yang bergoyang pelan.
class _WavingFlag extends StatelessWidget {
  const _WavingFlag({required this.pole, required this.cloth, required this.origin, this.waving = true});
  final String pole;
  final String cloth;
  final Alignment origin;
  final bool waving;

  @override
  Widget build(BuildContext context) {
    final clothArt = _svg(cloth);
    return Stack(
      fit: StackFit.expand,
      children: [
        _svg(pole),
        if (waving)
          Loop(
            period: const Duration(milliseconds: 1200),
            builder: (_, t, child) {
              final k = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
              return Transform(
                alignment: origin,
                transform: Matrix4.skewY(-4 * k * math.pi / 180)..multiply(Matrix4.diagonal3Values(1 - 0.06 * k, 1, 1)),
                child: child,
              );
            },
            child: clothArt,
          )
        else
          clothArt,
      ],
    );
  }
}

class MerahPutih extends StatelessWidget {
  const MerahPutih({super.key, this.waving = true});
  final bool waving;

  @override
  Widget build(BuildContext context) => _WavingFlag(
        waving: waving,
        origin: const Alignment(-0.62, -0.72),
        pole: '<rect x="14" y="8" width="5" height="88" rx="2" fill="#78716c"/><circle cx="16.5" cy="8" r="4" fill="#f5b50a"/>',
        cloth: '<path d="M19 12 Q45 4 70 12 T92 12 L92 34 Q70 26 45 34 T19 34 Z" fill="#e11d2a"/>'
            '<path d="M19 34 Q45 26 70 34 T92 34 L92 56 Q70 48 45 56 T19 56 Z" fill="#fff" stroke="#e5e7eb" stroke-width="1"/>',
      );
}

/// Bendera hijau titik kumpul (aman).
class AssemblyFlag extends StatelessWidget {
  const AssemblyFlag({super.key});

  @override
  Widget build(BuildContext context) => const _WavingFlag(
        origin: Alignment(-0.28, -0.72),
        pole: '<ellipse cx="34" cy="92" rx="22" ry="6" fill="#000" fill-opacity=".18"/><rect x="30" y="10" width="6" height="82" rx="3" fill="#475569"/>',
        cloth: '<path d="M36 12 L88 24 L36 44 Z" fill="#22c55e" stroke="#15803d" stroke-width="3" stroke-linejoin="round"/>'
            '<circle cx="52" cy="27" r="5" fill="#fff"/>',
      );
}

class EnvelopeArt extends StatelessWidget {
  const EnvelopeArt({super.key});

  @override
  Widget build(BuildContext context) => _svg('<rect x="10" y="24" width="80" height="54" rx="6" fill="#fff" stroke="#f59e0b" stroke-width="4"/>'
      '<path d="M12 28 L50 56 L88 28" fill="none" stroke="#f59e0b" stroke-width="4" stroke-linejoin="round"/>'
      '<circle cx="74" cy="66" r="7" fill="#ef4444"/>');
}

/// Token pemain: wajah maskot dalam lingkaran.
class MascotToken extends StatelessWidget {
  const MascotToken({super.key, this.who = MascotName.cak, this.ring = Colors.white, this.badge});
  final MascotName who;
  final Color ring;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFFF4D6),
            border: Border.all(color: ring, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: ClipOval(child: Sprite(who.name, fit: BoxFit.cover)),
        ),
        if (badge != null)
          Positioned(
            right: -4,
            bottom: -4,
            child: LayoutBuilder(builder: (context, _) => SizedBox.square(dimension: 22, child: badge)),
          ),
      ],
    );
  }
}

// ======================================================================
// Bagian hari & panel langit
// ======================================================================

enum DayPart { pagi, siang, sore, malam }

class DayInfo {
  const DayInfo({required this.label, required this.sky, required this.ground, required this.sunX, required this.sunY, required this.night, required this.sun});
  final String label;
  final List<Color> sky;
  final Color ground;
  final double sunX;
  final double sunY;
  final bool night;
  final Color sun;
}

const Map<DayPart, DayInfo> dayInfo = {
  DayPart.pagi: DayInfo(label: 'Pagi', sky: [Color(0xFFFFD7A8), Color(0xFFBFE6FF)], ground: Color(0xFF8FD16A), sunX: 18, sunY: 62, night: false, sun: Color(0xFFFFB347)),
  DayPart.siang: DayInfo(label: 'Siang', sky: [Color(0xFF3FA9F5), Color(0xFF9FDCFF)], ground: Color(0xFF7CC95A), sunX: 50, sunY: 14, night: false, sun: Color(0xFFFFE14D)),
  DayPart.sore: DayInfo(label: 'Sore', sky: [Color(0xFFFF9A5A), Color(0xFFFFD28A)], ground: Color(0xFFA6B85A), sunX: 82, sunY: 60, night: false, sun: Color(0xFFFF7A3D)),
  DayPart.malam: DayInfo(label: 'Malam', sky: [Color(0xFF0F1D4A), Color(0xFF2B3F80)], ground: Color(0xFF2F4A3A), sunX: 72, sunY: 18, night: true, sun: Color(0xFFF6F1C7)),
};

class SkyPanel extends StatelessWidget {
  const SkyPanel({super.key, required this.part, this.showTugu = true, this.child});
  final DayPart part;
  final bool showTugu;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final info = dayInfo[part]!;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final sun = w * 0.22;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: info.sky,
            stops: part == DayPart.siang || part == DayPart.malam ? const [0, 1] : const [0, 0.7],
          ),
        ),
        child: ClipRect(
          child: Stack(
            children: [
              if (info.night)
                for (var i = 0; i < 8; i++)
                  Positioned(
                    left: w * const [12, 28, 44, 60, 80, 90, 36, 70][i] / 100,
                    top: h * (8 + (i * 17) % 40) / 100,
                    child: Twinkle(
                      phase: i * 0.14,
                      child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    ),
                  ),
              Positioned(
                left: w * info.sunX / 100 - sun / 2,
                top: h * info.sunY / 100,
                width: sun,
                height: sun,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: info.sun,
                          shape: BoxShape.circle,
                          boxShadow: [
                            info.night
                                ? const BoxShadow(color: Color(0x80F6F1C7), blurRadius: 18, spreadRadius: 4)
                                : BoxShadow(color: info.sun.withValues(alpha: 0.53), blurRadius: 30, spreadRadius: 10),
                          ],
                        ),
                      ),
                    ),
                    if (info.night)
                      Positioned(
                        right: -sun * 0.12,
                        top: -sun * 0.08,
                        width: sun * 0.8,
                        height: sun * 0.8,
                        child: const DecoratedBox(decoration: BoxDecoration(color: Color(0xFF1D2D63), shape: BoxShape.circle)),
                      ),
                  ],
                ),
              ),
              if (showTugu)
                Positioned(
                  bottom: h * 0.14,
                  left: w / 2 - h * 0.62 * 60 / 160 / 2,
                  height: h * 0.62,
                  width: h * 0.62 * 60 / 160,
                  child: info.night
                      ? const ColorFiltered(
                          colorFilter: ColorFilter.matrix(<double>[0.55, 0, 0, 0, 0, 0, 0.55, 0, 0, 0, 0, 0, 0.55, 0, 0, 0, 0, 0, 1, 0]),
                          child: TuguArt(),
                        )
                      : const TuguArt(),
                ),
              Positioned(left: 0, right: 0, bottom: 0, height: h * 0.18, child: ColoredBox(color: info.ground)),
              ?child,
            ],
          ),
        ),
      );
    });
  }
}
