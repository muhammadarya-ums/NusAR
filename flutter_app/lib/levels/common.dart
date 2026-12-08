import 'package:material_ui/material_ui.dart';

import '../game/theme.dart';

/// Bantuan kecil yang dipakai beberapa level.

/// Label pil bergaya kayu (mis. "Muat 5 ikan").
class WoodTag extends StatelessWidget {
  const WoodTag({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF7DEB0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF8A5A2B), width: 4),
          boxShadow: const [BoxShadow(color: Color(0xFF6F4520), offset: Offset(0, 5))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      );
}

/// Teks kecil bergaya label bawah kartu.
class SmallTag extends StatelessWidget {
  const SmallTag(this.text, {super.key, this.color = const Color(0xFFF7DEB0), this.ink = const Color(0xFF6F4520)});
  final String text;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink)),
      );
}

/// Lebar layar ≥ 640 (setara breakpoint `sm` di versi web).
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 640;

/// Teks berwarna aksen untuk menyorot kata penting di soal.
TextSpan accentSpan(String text, Color color) => TextSpan(text: text, style: TextStyle(color: color, fontWeight: FontWeight.w800));

const TextStyle titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFamily: gameFont);
