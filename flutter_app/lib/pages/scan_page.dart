import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/nav.dart';
import '../core/scan_logic.dart';
import '../game/widgets.dart' show Loop;
import '../services/haptics.dart';
import '../services/sfx.dart';
import '../ui/tw.dart';

enum ScanVariant { basic, heritage, animals, machines }

enum _FrameShape { rounded, softSquare, circle, bracket }

/// Gaya visual tiap varian pemindai (warna & teks dari halaman web).
class _ScanStyle {
  const _ScanStyle({
    required this.background,
    required this.tint,
    required this.dim,
    required this.chipBg,
    required this.chipFg,
    required this.chipBorder,
    required this.title,
    required this.accent,
    required this.frame,
    required this.prompt,
    required this.promptBg,
    required this.promptFg,
    required this.promptBorder,
    required this.foundLabel,
    required this.foundLabelColor,
    required this.cardBg,
    required this.cardBorder,
    required this.cardFg,
    required this.resetLabel,
    required this.resetBg,
    required this.openLabel,
    required this.openBg,
    required this.errorTitle,
    required this.errorText,
    required this.errorIconBg,
    required this.errorIcon,
    required this.backLabel,
    required this.backBg,
    required this.backFg,
    this.squareCorners = false,
    this.mono = false,
    this.scanPeriod = const Duration(seconds: 3),
    this.scanLine = 4,
    this.letterSpacing = 0.6,
    this.filter,
  });

  final Color background;
  final Color tint;
  final Color dim;
  final Color chipBg;
  final Color chipFg;
  final Color? chipBorder;
  final String title;
  final Color accent;
  final _FrameShape frame;
  final String prompt;
  final Color promptBg;
  final Color promptFg;
  final Color? promptBorder;
  final String foundLabel;
  final Color foundLabelColor;
  final Color cardBg;
  final Color cardBorder;
  final Color cardFg;
  final String resetLabel;
  final Color resetBg;
  final String openLabel;
  final Color openBg;
  final String errorTitle;
  final Color errorText;
  final Color errorIconBg;
  final Color errorIcon;
  final String backLabel;
  final Color backBg;
  final Color backFg;
  final bool squareCorners;
  final bool mono;
  final Duration scanPeriod;
  final double scanLine;
  final double letterSpacing;
  final ColorFilter? filter;
}

const _sepia = ColorFilter.matrix([
  0.9, 0.15, 0.04, 0, 0, //
  0.07, 0.94, 0.03, 0, 0,
  0.05, 0.1, 0.83, 0, 0,
  0, 0, 0, 1, 0,
]);

const _saturate = ColorFilter.matrix([
  1.16, -0.14, -0.02, 0, 0, //
  -0.04, 1.06, -0.02, 0, 0,
  -0.04, -0.14, 1.18, 0, 0,
  0, 0, 0, 1, 0,
]);

const _cool = ColorFilter.matrix([
  1.05, 0.12, 0.02, 0, -20, //
  0.05, 1.13, 0.02, 0, -20,
  0.05, 0.12, 1.03, 0, -20,
  0, 0, 0, 1, 0,
]);

const Map<ScanVariant, _ScanStyle> _styles = {
  ScanVariant.basic: _ScanStyle(
    background: Colors.black,
    tint: Color(0x66000000),
    dim: Color(0x66000000),
    chipBg: Color(0x80000000),
    chipFg: Colors.white,
    chipBorder: null,
    title: 'AR SCANNER',
    accent: Tw.blue400,
    frame: _FrameShape.rounded,
    prompt: 'Arahkan kamera ke Barcode / QR Code',
    promptBg: Color(0x80000000),
    promptFg: Colors.white,
    promptBorder: null,
    foundLabel: 'TEKS / LINK TERDETEKSI',
    foundLabelColor: Tw.gray400,
    cardBg: Color(0xCC000000),
    cardBorder: Color(0x33FFFFFF),
    cardFg: Colors.white,
    resetLabel: 'Scan Lagi',
    resetBg: Tw.gray700,
    openLabel: 'Buka Link',
    openBg: Tw.blue600,
    errorTitle: 'Akses Terhalang',
    errorText: Tw.gray300,
    errorIconBg: Color(0x33EF4444),
    errorIcon: Tw.red500,
    backLabel: 'Kembali ke Beranda',
    backBg: Colors.white,
    backFg: Colors.black,
    letterSpacing: 0.4,
  ),
  ScanVariant.heritage: _ScanStyle(
    background: Color(0xFF1C1917),
    tint: Color(0x4D451A03),
    dim: Color(0x991C1917),
    chipBg: Color(0x8078350F),
    chipFg: Tw.amber50,
    chipBorder: Color(0x4DF59E0B),
    title: 'HERITAGE AR',
    accent: Tw.amber400,
    frame: _FrameShape.softSquare,
    prompt: 'Arahkan ke gambar bangunan bersejarah',
    promptBg: Color(0xB3451A03),
    promptFg: Tw.amber50,
    promptBorder: Color(0x33F59E0B),
    foundLabel: 'LANDMARK DITEMUKAN',
    foundLabelColor: Tw.amber300,
    cardBg: Color(0xE6292524),
    cardBorder: Color(0x4DF59E0B),
    cardFg: Tw.amber50,
    resetLabel: 'Scan Lagi',
    resetBg: Tw.stone700,
    openLabel: 'Buka AR',
    openBg: Tw.amber600,
    errorTitle: 'Akses Terhalang',
    errorText: Tw.stone300,
    errorIconBg: Color(0x4D7F1D1D),
    errorIcon: Tw.red400,
    backLabel: 'Kembali ke Beranda',
    backBg: Tw.amber500,
    backFg: Tw.stone900,
    letterSpacing: 1.4,
    filter: _sepia,
  ),
  ScanVariant.animals: _ScanStyle(
    background: Tw.emerald950,
    tint: Color(0x4D064E3B),
    dim: Color(0xB3022C22),
    chipBg: Color(0x80064E3B),
    chipFg: Tw.emerald50,
    chipBorder: Color(0x4D10B981),
    title: 'ANIMAL AR',
    accent: Tw.emerald400,
    frame: _FrameShape.circle,
    prompt: 'Arahkan ke gambar hewan',
    promptBg: Color(0xB3064E3B),
    promptFg: Tw.emerald50,
    promptBorder: Color(0x3310B981),
    foundLabel: 'HEWAN TERDETEKSI',
    foundLabelColor: Tw.emerald300,
    cardBg: Color(0xE6022C22),
    cardBorder: Color(0x4D10B981),
    cardFg: Tw.emerald50,
    resetLabel: 'Scan Lagi',
    resetBg: Tw.teal800,
    openLabel: 'Buka AR',
    openBg: Tw.emerald600,
    errorTitle: 'Akses Terhalang',
    errorText: Tw.teal100,
    errorIconBg: Color(0x4D7F1D1D),
    errorIcon: Tw.red400,
    backLabel: 'Kembali ke Beranda',
    backBg: Tw.emerald500,
    backFg: Tw.emerald950,
    scanLine: 8,
    letterSpacing: 1.4,
    filter: _saturate,
  ),
  ScanVariant.machines: _ScanStyle(
    background: Color(0xFF082F49),
    tint: Color(0x66082F49),
    dim: Color(0xB3082F49),
    chipBg: Color(0xCC083344),
    chipFg: Tw.cyan400,
    chipBorder: Color(0x8006B6D4),
    title: 'MACHINE_SCAN',
    accent: Tw.cyan400,
    frame: _FrameShape.bracket,
    prompt: '[ SCAN GAMBAR MESIN ]',
    promptBg: Color(0xCC082F49),
    promptFg: Tw.cyan400,
    promptBorder: Color(0x4D06B6D4),
    foundLabel: 'DATA_TERDETEKSI',
    foundLabelColor: Tw.cyan400,
    cardBg: Color(0xE6082F49),
    cardBorder: Color(0x8006B6D4),
    cardFg: Tw.cyan50,
    resetLabel: 'RESET',
    resetBg: Tw.slate800,
    openLabel: 'EXECUTE',
    openBg: Tw.cyan600,
    errorTitle: 'SYSTEM_ERROR',
    errorText: Color(0xB3CFFAFE),
    errorIconBg: Color(0x80450A0A),
    errorIcon: Tw.red500,
    backLabel: 'KEMBALI',
    backBg: Tw.cyan500,
    backFg: Color(0xFF082F49),
    squareCorners: true,
    mono: true,
    scanPeriod: Duration(seconds: 2),
    scanLine: 2,
    letterSpacing: 2.8,
    filter: _cool,
  ),
};

/// Pemindai QR/marker (`/scan`, `/scan-heritage`, `/scan-animals`, `/scan-machines`).
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, this.variant = ScanVariant.basic});
  final ScanVariant variant;

  /// Dimatikan di pengujian (tidak ada kamera/plugin di lingkungan tes).
  static bool useCamera = true;

  @override
  State<ScanPage> createState() => ScanPageState();
}

class ScanPageState extends State<ScanPage> {
  MobileScannerController? _controller;
  String? _result;

  _ScanStyle get _s => _styles[widget.variant]!;

  @override
  void initState() {
    super.initState();
    if (ScanPage.useCamera) {
      _controller = MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        detectionTimeoutMs: 250,
        facing: CameraFacing.back,
      );
    }
  }

  @override
  void dispose() {
    final c = _controller;
    _controller = null;
    if (c != null) unawaited(c.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_result != null) return;
    for (final code in capture.barcodes) {
      final text = code.rawValue?.trim() ?? '';
      if (text.isNotEmpty) {
        handleResult(text);
        return;
      }
    }
  }

  /// Hasil pindaian: tampilkan, beri umpan balik, dan buka rute internal.
  @visibleForTesting
  void handleResult(String text) {
    if (!mounted || _result != null) return;
    setState(() => _result = text);
    Haptics.success();
    SfxService.instance.play(Sfx.correct);
    if (isInternalRoute(text)) {
      unawaited(Navigator.of(context).pushNamed(text));
    }
  }

  void _reset() => setState(() => _result = null);

  Future<void> _openLink(String text) async {
    final uri = Uri.tryParse(text);
    var ok = false;
    if (uri != null) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        ok = false;
      }
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tautan tidak bisa dibuka di perangkat ini.')));
    }
  }

  void _home() => AppNav.openTab(context, Routes.home);

  String _errorMessage(MobileScannerException error) => switch (error.errorCode) {
        MobileScannerErrorCode.permissionDenied => switch (defaultTargetPlatform) {
            TargetPlatform.iOS => 'Izin kamera ditolak. Buka Pengaturan → NusAR, lalu aktifkan Kamera.',
            TargetPlatform.macOS => 'Izin kamera ditolak. Buka Pengaturan Sistem → Privasi & Keamanan → Kamera, lalu aktifkan NusAR.',
            _ => 'Izin kamera ditolak. Silakan izinkan akses kamera di pengaturan.',
          },
        MobileScannerErrorCode.unsupported => 'Kamera tidak ditemukan pada perangkat ini.',
        _ => 'Terjadi kesalahan saat mengakses kamera.',
      };

  TextStyle _text({double size = 14, FontWeight weight = FontWeight.w700, Color? color, double? spacing}) => TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        fontFamily: _s.mono ? 'monospace' : null,
        // iOS/macOS tidak mengenal nama "monospace".
        fontFamilyFallback: _s.mono ? const ['Menlo', 'Courier New'] : null,
      );

  BorderRadius _r(double r) => _s.squareCorners ? BorderRadius.zero : BorderRadius.circular(r);

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: _s.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller == null)
            _overlay()
          else
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: controller,
              builder: (context, state, _) {
                final error = state.error;
                final camera = MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => ColoredBox(color: _s.background),
                  placeholderBuilder: (context) => ColoredBox(color: _s.background),
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_s.filter == null) camera else ColorFiltered(colorFilter: _s.filter!, child: camera),
                    if (error != null)
                      _ErrorView(style: _s, message: _errorMessage(error), text: _text, radius: _r, onBack: _home)
                    else if (state.isInitialized)
                      _overlay(),
                  ],
                );
              },
            ),
          Positioned(top: 0, left: 0, right: 0, child: _header()),
        ],
      ),
    );
  }

  Widget _header() => SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Kembali',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _home,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _s.chipBg,
                        borderRadius: _s.squareCorners ? BorderRadius.zero : null,
                        shape: _s.squareCorners ? BoxShape.rectangle : BoxShape.circle,
                        border: _s.squareCorners && _s.chipBorder != null ? Border.all(color: _s.chipBorder!) : null,
                      ),
                      child: Icon(Icons.close_rounded, size: 28, color: _s.squareCorners ? Tw.cyan50 : _s.chipFg),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: _s.chipBg,
                      borderRadius: _r(999),
                      border: _s.chipBorder == null ? null : Border.all(color: _s.chipBorder!),
                    ),
                    child: Text(_s.title, style: _text(weight: FontWeight.w900, color: _s.chipFg, spacing: _s.letterSpacing)),
                  ),
                ),
              ),
              const SizedBox(width: 52),
            ],
          ),
        ),
      );

  Widget _overlay() {
    final found = _result != null;
    return LayoutBuilder(builder: (context, box) {
      final size = box.maxWidth >= 768 ? 400.0 : 280.0;
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: ColoredBox(color: _s.tint)),
          IgnorePointer(
            child: CustomPaint(
              painter: _DimPainter(size: size, color: _s.dim, shape: _s.frame),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: SizedBox(
                width: size,
                height: size,
                child: _Frame(style: _s, size: size, found: found),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: found ? _resultCard(_result!) : _prompt(),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _prompt() => Loop(
        period: const Duration(seconds: 2),
        builder: (context, t, child) => Opacity(opacity: t < 0.5 ? 1 - t : t, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: _s.promptBg,
            borderRadius: _r(999),
            border: _s.promptBorder == null ? null : Border.all(color: _s.promptBorder!),
          ),
          child: Text(_s.prompt, textAlign: TextAlign.center, style: _text(size: _s.mono ? 14 : 16, color: _s.promptFg, spacing: _s.mono ? 2.4 : null)),
        ),
      );

  Widget _resultCard(String text) {
    final link = isWebLink(text);
    Widget button(String label, IconData icon, Color bg, VoidCallback onTap) => Expanded(
          child: Semantics(
            button: true,
            label: label,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: _r(12),
                    border: _s.squareCorners && bg == Tw.slate800 ? Border.all(color: Tw.slate600) : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 16, color: Colors.white),
                      const SizedBox(width: 8),
                      Flexible(child: Text(label, style: _text(size: 13, color: Colors.white, spacing: _s.mono ? 1.2 : null))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _s.cardBg,
          borderRadius: _r(16),
          border: Border.all(color: _s.cardBorder),
          boxShadow: [BoxShadow(color: _s.mono ? const Color(0x3322D3EE) : const Color(0x66000000), blurRadius: 24)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_s.foundLabel, style: _text(size: 12, color: _s.foundLabelColor, spacing: _s.mono ? 2.4 : 1.2)),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: _text(color: _s.cardFg)),
            const SizedBox(height: 14),
            Row(
              children: [
                button(_s.resetLabel, Icons.refresh_rounded, _s.resetBg, _reset),
                if (link) ...[const SizedBox(width: 8), button(_s.openLabel, Icons.open_in_new_rounded, _s.openBg, () => _openLink(text))],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Menggelapkan area di luar bingkai pindai (`shadow-[0_0_0_9999px_...]`).
class _DimPainter extends CustomPainter {
  _DimPainter({required this.size, required this.color, required this.shape});
  final double size;
  final Color color;
  final _FrameShape shape;

  @override
  void paint(Canvas canvas, Size area) {
    final rect = Rect.fromCenter(center: area.center(Offset.zero), width: size, height: size);
    final hole = Path();
    switch (shape) {
      case _FrameShape.circle:
        hole.addOval(rect);
      case _FrameShape.bracket:
        hole.addRect(rect);
      case _FrameShape.rounded:
        hole.addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)));
      case _FrameShape.softSquare:
        hole.addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)));
    }
    final outer = Path()..addRect(Offset.zero & area);
    canvas.drawPath(Path.combine(PathOperation.difference, outer, hole), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.size != size || old.color != color || old.shape != shape;
}

class _Frame extends StatelessWidget {
  const _Frame({required this.style, required this.size, required this.found});
  final _ScanStyle style;
  final double size;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final accent = style.accent;
    final radius = switch (style.frame) {
      _FrameShape.circle => BorderRadius.circular(size),
      _FrameShape.bracket => BorderRadius.zero,
      _FrameShape.rounded => BorderRadius.circular(16),
      _FrameShape.softSquare => BorderRadius.circular(12),
    };
    final foundBorder = switch (style.frame) {
      _FrameShape.rounded => Border.all(color: Tw.green500, width: 4),
      _FrameShape.softSquare => Border.all(color: Tw.amber500, width: 4),
      _FrameShape.circle => Border.all(color: Tw.emerald500, width: 4),
      _FrameShape.bracket => Border.all(color: Tw.cyan400),
    };

    final marks = <Widget>[];
    if (style.frame == _FrameShape.circle) {
      final bar = BoxDecoration(color: accent.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(99));
      marks.addAll([
        Positioned(top: 8, left: size / 2 - 32, child: Container(width: 64, height: 8, decoration: bar)),
        Positioned(bottom: 8, left: size / 2 - 32, child: Container(width: 64, height: 8, decoration: bar)),
        Positioned(left: 8, top: size / 2 - 32, child: Container(width: 8, height: 64, decoration: bar)),
        Positioned(right: 8, top: size / 2 - 32, child: Container(width: 8, height: 64, decoration: bar)),
      ]);
    } else {
      final bracket = style.frame == _FrameShape.bracket;
      final len = bracket ? 32.0 : 48.0;
      final w = bracket ? 2.0 : 4.0;
      final r = Radius.circular(bracket ? 0 : (style.frame == _FrameShape.rounded ? 16 : 12));
      final side = BorderSide(color: accent, width: w);
      Widget corner({required bool top, required bool left}) => Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            child: Container(
              width: len,
              height: len,
              decoration: BoxDecoration(
                border: Border(top: top ? side : BorderSide.none, bottom: top ? BorderSide.none : side, left: left ? side : BorderSide.none, right: left ? BorderSide.none : side),
                borderRadius: BorderRadius.only(
                  topLeft: top && left ? r : Radius.zero,
                  topRight: top && !left ? r : Radius.zero,
                  bottomLeft: !top && left ? r : Radius.zero,
                  bottomRight: !top && !left ? r : Radius.zero,
                ),
              ),
            ),
          );
      marks.addAll([corner(top: true, left: true), corner(top: true, left: false), corner(top: false, left: true), corner(top: false, left: false)]);
      if (bracket) {
        marks.add(Center(child: Container(width: 8, height: 8, decoration: BoxDecoration(color: accent.withValues(alpha: 0.5), shape: BoxShape.circle))));
      }
    }

    final line = Loop(
      period: style.scanPeriod,
      builder: (context, t, child) {
        final y = style.frame == _FrameShape.bracket ? t : (t < 0.5 ? t * 2 : (1 - t) * 2);
        final fade = style.frame == _FrameShape.bracket ? 1.0 : (t < 0.1 || t > 0.9 ? ((t < 0.1 ? t : 1 - t) / 0.1) : 1.0);
        return Positioned(
          top: y * (size - style.scanLine),
          left: 0,
          right: 0,
          child: Opacity(opacity: fade.clamp(0.0, 1.0), child: child),
        );
      },
      child: Container(
        height: style.scanLine,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.8),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.6), blurRadius: 12, spreadRadius: 2)],
        ),
      ),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: found ? foundBorder : null,
        color: found && style.frame == _FrameShape.bracket ? const Color(0x1A06B6D4) : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(children: [...marks, if (!found) line]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.style, required this.message, required this.text, required this.radius, required this.onBack});
  final _ScanStyle style;
  final String message;
  final TextStyle Function({double size, FontWeight weight, Color? color, double? spacing}) text;
  final BorderRadius Function(double) radius;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: style.background,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: style.errorIconBg,
                      shape: style.squareCorners ? BoxShape.rectangle : BoxShape.circle,
                      border: style.squareCorners ? Border.all(color: const Color(0x4DEF4444)) : null,
                    ),
                    child: Icon(Icons.videocam_off_outlined, size: 64, color: style.errorIcon),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline_rounded, color: style.errorIcon),
                      const SizedBox(width: 8),
                      Flexible(child: Text(style.errorTitle, style: text(size: 24, weight: FontWeight.w900, color: Colors.white, spacing: style.mono ? 2.4 : null))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center, style: text(size: 16, weight: FontWeight.w500, color: style.errorText).copyWith(height: 1.6)),
                  const SizedBox(height: 32),
                  Semantics(
                    button: true,
                    label: style.backLabel,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: onBack,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          decoration: BoxDecoration(color: style.backBg, borderRadius: radius(999)),
                          child: Text(style.backLabel, style: text(size: 16, weight: FontWeight.w900, color: style.backFg, spacing: style.mono ? 2.4 : null)),
                        ),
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
