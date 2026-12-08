import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'widgets.dart';

/// Latar dunia permainan (dekoratif, tidak interaktif). Digambar dengan
/// vektor agar ringan, tajam di semua resolusi, dan jalan offline.

LinearGradient _vertical(List<Color> colors, [List<double>? stops]) =>
    LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: stops);

class _Cloud {
  const _Cloud({required this.top, required this.phase, this.scale = 1, this.seconds = 60});
  final double top;
  final double phase;
  final double scale;
  final int seconds;
}

/// Clouds harus berada langsung di dalam Stack; pembungkus ini menyediakan
/// ukuran untuk animasi melayang.
class _CloudLayer extends StatelessWidget {
  const _CloudLayer(this.clouds);
  final List<_Cloud> clouds;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (final c in clouds)
            Loop(
              period: Duration(seconds: c.seconds),
              phase: c.phase,
              builder: (_, t, child) => Positioned(
                left: -0.12 * box.maxWidth + t * 1.24 * box.maxWidth,
                top: box.maxHeight * c.top,
                child: child,
              ),
              child: SvgPicture.string(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 140 60"><g fill="#fff" fill-opacity=".92">'
                '<ellipse cx="45" cy="38" rx="34" ry="18"/><ellipse cx="80" cy="28" rx="30" ry="22"/><ellipse cx="108" cy="40" rx="26" ry="15"/></g></svg>',
                width: 140 * c.scale,
                height: 60 * c.scale,
              ),
            ),
        ],
      );
    });
  }
}

/// Barisan gelombang yang bergeser pelan.
class _Waves extends StatelessWidget {
  const _Waves({required this.bottom, required this.color, this.slow = false});
  final double bottom;
  final Color color;
  final bool slow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: box.maxHeight * bottom,
            height: 46,
            child: Opacity(
              opacity: slow ? 0.7 : 1,
              child: Loop(
                period: Duration(seconds: slow ? 15 : 9),
                builder: (_, t, _) => CustomPaint(painter: _WavePainter(color, t)),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.color, this.t);
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const tile = 160.0;
    final start = (-(t * size.width) % tile) - tile;
    final path = Path()..moveTo(start, 20);
    var k = 0;
    for (var x = start; x < size.width + tile; x += 40, k++) {
      path.quadraticBezierTo(x + 20, k.isEven ? 6 : 34, x + 40, 20);
    }
    path
      ..lineTo(size.width + tile, size.height)
      ..lineTo(start, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t || old.color != color;
}

class _Sun extends StatelessWidget {
  const _Sun({required this.x, required this.y, this.size = 90});
  final double x;
  final double y;
  final double size;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return Stack(children: [
        Positioned(
          left: box.maxWidth * x,
          top: box.maxHeight * y,
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -size * 0.3,
                top: -size * 0.3,
                width: size * 1.6,
                height: size * 1.6,
                child: Spin(child: CustomPaint(painter: _RaysPainter())),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD640),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFFFFD640).withValues(alpha: 0.55), blurRadius: 40, spreadRadius: 10)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ]);
    });
  }
}

class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final paint = Paint()..color = const Color(0x59FFD640);
    for (var a = 0.0; a < 360; a += 24) {
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..arcTo(Rect.fromCircle(center: c, radius: r), (a - 90) * math.pi / 180, 10 * math.pi / 180, false)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _svgBand(String body, {required String viewBox, BoxFit fit = BoxFit.fill}) =>
    SvgPicture.string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox" preserveAspectRatio="none">$body</svg>', fit: fit);

/// Pantai Kenjeran dengan siluet Jembatan Suramadu di kejauhan.
class SeaScenery extends StatelessWidget {
  const SeaScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: _vertical(const [Color(0xFF7FD0FF), Color(0xFFC6ECFF), Color(0xFF9FDCF0), Color(0xFF3FB5D8)], const [0, 0.52, 0.52, 1]),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _Sun(x: 0.82, y: 0.09),
            const _CloudLayer([_Cloud(top: 0.08, phase: 0.17), _Cloud(top: 0.2, phase: 0.48, scale: 0.7, seconds: 80)]),
            Positioned(
              left: 0,
              right: 0,
              top: h * 0.52 - 46,
              height: 48,
              child: Opacity(
                opacity: 0.75,
                child: _svgBand(
                  '<g fill="#7fa3b8"><rect x="0" y="34" width="800" height="5"/>'
                  '<path d="M300 34 L330 4 L360 34 Z M440 34 L470 4 L500 34 Z"/>'
                  '<path d="M330 4 L300 34 M330 4 L270 34 M330 4 L360 34 M330 4 L390 34 M470 4 L440 34 M470 4 L410 34 M470 4 L500 34 M470 4 L530 34" stroke="#7fa3b8" stroke-width="1.5" fill="none"/>'
                  '<rect x="326" y="2" width="8" height="32"/><rect x="466" y="2" width="8" height="32"/></g>',
                  viewBox: '0 0 800 48',
                ),
              ),
            ),
            const _Waves(bottom: 0.40, color: Color(0xFF7FD0EA), slow: true),
            const _Waves(bottom: 0.24, color: Color(0xFF4FC0E0)),
            const _Waves(bottom: 0.08, color: Color(0xFF2AA6CF), slow: true),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: h * 0.09,
              child: DecoratedBox(decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFF7DEB0), Color(0xFFEAC58A)]))),
            ),
          ],
        ),
      );
    });
  }
}

/// Lapak Pasar Ikan Kenjeran: tenda bergaris & meja kayu.
class MarketScenery extends StatelessWidget {
  const MarketScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFFFD9A0), Color(0xFFFFE9C9)], const [0, 0.6])),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(left: 0, right: 0, top: 0, height: 76, child: CustomPaint(painter: _AwningPainter())),
            for (final x in const [0.18, 0.5, 0.82])
              Positioned(
                left: w * x - 20,
                top: 60,
                child: Swing(
                  child: Column(
                    children: [
                      Container(width: 2, height: 32, color: const Color(0xFF5B3B20)),
                      Container(
                        width: 40,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD640),
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(999)),
                          boxShadow: [BoxShadow(color: const Color(0xFFFFD640).withValues(alpha: 0.35), blurRadius: 20, spreadRadius: 8, offset: const Offset(0, 8))],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(left: 0, right: 0, bottom: 0, height: h * 0.16, child: CustomPaint(painter: _PlanksPainter(const Color(0xFFB9783F), const Color(0xFFA9692F), const Color(0xFF8A5427), 60))),
          ],
        ),
      );
    });
  }
}

class _AwningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFF05A3C);
    final white = Paint()..color = const Color(0xFFFFF7EC);
    final shadow = Paint()
      ..color = const Color(0x26000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRect(Rect.fromLTWH(0, 6, size.width, 56), shadow);
    for (var x = 0.0; x < size.width; x += 80) {
      for (final (dx, paint) in [(0.0, red), (40.0, white)]) {
        canvas.drawRect(Rect.fromLTWH(x + dx, 0, 40, 50), paint);
        final scallop = Path()
          ..moveTo(x + dx, 50)
          ..quadraticBezierTo(x + dx + 20, 74, x + dx + 40, 50)
          ..close();
        canvas.drawPath(scallop, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlanksPainter extends CustomPainter {
  _PlanksPainter(this.a, this.b, this.edge, this.width);
  final Color a;
  final Color b;
  final Color edge;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final gap = Paint()..color = b;
    for (var x = width; x < size.width; x += width + 4) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, size.height), gap);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 8), Paint()..color = edge);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sanggar batik: dinding hangat bermotif semanggi samar.
class BatikScenery extends StatelessWidget {
  const BatikScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final cols = (box.maxWidth / 90).ceil() + 1;
      final rows = (box.maxHeight / 90).ceil() + 1;
      return ColoredBox(
        color: const Color(0xFFF6E7CF),
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (var r = 0; r < rows; r++)
              for (var c = 0; c < cols; c++)
                Positioned(
                  left: c * 90.0 + 22,
                  top: r * 90.0 + 22,
                  width: 46,
                  height: 46,
                  child: const Opacity(
                    opacity: 0.45,
                    child: Semanggi(color: Color(0x00000000), dark: Color(0xFFC79A5A)),
                  ),
                ),
            const Positioned(left: 0, right: 0, top: 0, height: 12, child: ColoredBox(color: Color(0xFF8A5A2B))),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: box.maxHeight * 0.14,
              child: CustomPaint(painter: _PlanksPainter(const Color(0xFF9A6A3A), const Color(0xFF8A5A2B), const Color(0xFF6F4520), 70)),
            ),
          ],
        ),
      );
    });
  }
}

/// Kampung Peneleh: deretan rumah lama & pepohonan.
class KampungScenery extends StatelessWidget {
  const KampungScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _vertical(const [Color(0xFF8FD3FF), Color(0xFFD9F1FF)], const [0, 0.7])),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _Sun(x: 0.08, y: 0.07, size: 70),
            const _CloudLayer([_Cloud(top: 0.1, phase: 0.33), _Cloud(top: 0.22, phase: 0.55, scale: 0.6, seconds: 90)]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: box.maxHeight * 0.34,
              child: SvgPicture.string(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 200" preserveAspectRatio="xMidYMax slice"><g fill="#a7c7dd">'
                '<path d="M0 120 L40 90 L80 120 V200 H0 Z M90 110 H170 V200 H90 Z M100 110 L130 80 L160 110 Z M190 100 L240 60 L290 100 V200 H190 Z M310 115 H400 V200 H310 Z M300 115 L355 78 L410 115 Z M430 95 L480 55 L530 95 V200 H430 Z M550 112 H640 V200 H550 Z M540 112 L595 76 L650 112 Z M670 100 L720 64 L770 100 V200 H670 Z"/>'
                '</g><rect y="170" width="800" height="30" fill="#8fd16a"/></svg>',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Lapangan Tugu Pahlawan saat pagi cerah, dengan umbul-umbul merah putih.
class HeroScenery extends StatelessWidget {
  const HeroScenery({super.key});

  @override
  Widget build(BuildContext context) {
    final flags = StringBuffer('<path d="M0 6 Q200 40 400 6 T800 6" fill="none" stroke="#9ca3af" stroke-width="2"/>');
    for (var i = 0; i < 16; i++) {
      final x = 25 + i * 50;
      final t = x / 400;
      final y = ((6 + 17 * math.sin(math.pi * (t % 1))) * 10).round() / 10;
      flags.write('<path d="M${x - 12} $y L${x + 12} $y L$x ${y + 22} Z" fill="${i.isOdd ? '#fff' : '#e11d2a'}" stroke="#e5e7eb" stroke-width="1"/>');
    }
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight;
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFFFD7A8), Color(0xFFFFECCC), Color(0xFFFDF3E3)], const [0, 0.45, 1])),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _CloudLayer([_Cloud(top: 0.12, phase: 0.25, scale: 0.8)]),
            Positioned(
              bottom: h * 0.12,
              right: box.maxWidth * 0.06,
              height: h * 0.55,
              width: h * 0.55 * 60 / 160,
              child: const Opacity(opacity: 0.15, child: TuguArt()),
            ),
            Positioned(left: 0, right: 0, top: 0, height: 64, child: _svgBand(flags.toString(), viewBox: '0 0 800 60')),
            Positioned(left: 0, right: 0, bottom: 0, height: h * 0.12, child: const ColoredBox(color: Color(0xFFCFE8B0))),
          ],
        ),
      );
    });
  }
}

/// Pesisir Kenjeran dengan bukit (Unit 3 — nuansa tenang).
class CoastScenery extends StatelessWidget {
  const CoastScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFBFE3F2), Color(0xFFE8F4EA)], const [0, 0.7])),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _CloudLayer([_Cloud(top: 0.09, phase: 0.26, scale: 0.9, seconds: 95)]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: box.maxHeight * 0.36,
              child: _svgBand(
                '<path d="M0 200 V120 Q160 40 330 110 T800 70 V200 Z" fill="#a8d5a2"/><path d="M0 200 V160 Q200 120 400 160 T800 150 V200 Z" fill="#8cc788"/>',
                viewBox: '0 0 800 200',
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Langit mendung + gerimis ringan untuk banjir rob.
class RainScenery extends StatelessWidget {
  const RainScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFA9BFD0), Color(0xFFD9ECF7)], const [0, 0.7])),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _CloudLayer([_Cloud(top: 0.06, phase: 0.04, seconds: 120), _Cloud(top: 0.14, phase: 0.43, scale: 0.8, seconds: 140)]),
          Opacity(
            opacity: 0.3,
            child: Loop(
              period: const Duration(seconds: 3),
              builder: (_, t, _) => CustomPaint(painter: _RainPainter(t)),
              child: const SizedBox.shrink(),
            ),
          ),
          const _Waves(bottom: 0, color: Color(0xFF7FB7D9), slow: true),
        ],
      ),
    );
  }
}

class _RainPainter extends CustomPainter {
  _RainPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xE6FFFFFF)
      ..strokeWidth = 1;
    final dx = math.tan(15 * math.pi / 180) * size.height;
    final shift = -t * size.width % 23;
    for (var x = -dx + shift; x < size.width + dx; x += 23) {
      canvas.drawLine(Offset(x + dx, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => old.t != t;
}

/// Ruang dalam rumah (dapur/kamar).
class HomeScenery extends StatelessWidget {
  const HomeScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return DecoratedBox(
        decoration: BoxDecoration(gradient: _vertical(const [Color(0xFFF7EFE2), Color(0xFFEFE4D2)])),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: 0.4, child: CustomPaint(painter: _StripesPainter())),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: box.maxHeight * 0.14,
              child: CustomPaint(painter: _PlanksPainter(const Color(0xFFD7C3A3), const Color(0xFFCBB592), const Color(0xFFD7C3A3), 56)),
            ),
          ],
        ),
      );
    });
  }
}

class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x40AA8C64);
    for (var x = 46.0; x < size.width; x += 48) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 2, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
