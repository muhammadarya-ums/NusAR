import 'package:material_ui/material_ui.dart';

import 'tw.dart';

/// Teks paragraf dengan penanda sederhana: `**tebal**` dan `__miring__`.
class Md extends StatelessWidget {
  const Md(this.text, {super.key, this.style, this.align = TextAlign.justify});
  final String text;
  final TextStyle? style;
  final TextAlign align;

  static final RegExp _token = RegExp(r'(\*\*.+?\*\*|__.+?__)');

  static List<TextSpan> spans(String text) {
    final out = <TextSpan>[];
    var last = 0;
    for (final m in _token.allMatches(text)) {
      if (m.start > last) out.add(TextSpan(text: text.substring(last, m.start)));
      final t = m.group(0)!;
      if (t.startsWith('**')) {
        out.add(TextSpan(text: t.substring(2, t.length - 2), style: const TextStyle(fontWeight: FontWeight.w700)));
      } else {
        out.add(TextSpan(text: t.substring(2, t.length - 2), style: const TextStyle(fontStyle: FontStyle.italic)));
      }
      last = m.end;
    }
    if (last < text.length) out.add(TextSpan(text: text.substring(last)));
    return out;
  }

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: spans(text)),
        textAlign: align,
        style: style ?? const TextStyle(fontSize: 17, height: 1.65, color: Tw.gray700),
      );
}

/// Daftar bernomor (`list-decimal`).
class NumberedList extends StatelessWidget {
  const NumberedList(this.items, {super.key, this.style, this.gap = 10, this.bullet = false});
  final List<String> items;
  final TextStyle? style;
  final double gap;
  final bool bullet;

  @override
  Widget build(BuildContext context) {
    final s = style ?? const TextStyle(fontSize: 17, height: 1.6, color: Tw.gray700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 28, child: Text(bullet ? '•' : '${i + 1}.', style: s)),
                Expanded(child: Text.rich(TextSpan(children: Md.spans(item)), style: s)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Sel tabel dokumen.
class DocCell {
  const DocCell(this.text, {this.sub, this.bold = false, this.center = false, this.color, this.background, this.big = false});
  final String text;
  final String? sub;
  final bool bold;
  final bool center;
  final Color? color;
  final Color? background;
  final bool big;
}

/// Tabel berbingkai abu-abu (`border-collapse border-gray-300`). Bila layar
/// terlalu sempit, tabel bisa digeser ke samping seperti `overflow-x-auto`.
class DocTable extends StatelessWidget {
  const DocTable({super.key, this.header, required this.rows, this.widths, this.minWidth = 0, this.headerColor = Brand.navy, this.stripe = true, this.rowColors, this.fontSize = 15});
  final List<DocCell>? header;
  final List<List<DocCell>> rows;
  final Map<int, TableColumnWidth>? widths;
  final double minWidth;
  final Color headerColor;
  final bool stripe;
  final List<Color?>? rowColors;
  final double fontSize;

  Widget _cell(DocCell c, {required bool head}) {
    final style = TextStyle(
      fontSize: c.big ? 20 : fontSize,
      height: 1.4,
      fontWeight: head || c.bold ? (c.big ? FontWeight.w900 : FontWeight.w700) : FontWeight.w400,
      color: head ? Colors.white : (c.color ?? Tw.gray700),
    );
    return Container(
      color: c.background,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: c.center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text.rich(TextSpan(children: Md.spans(c.text)), textAlign: c.center ? TextAlign.center : TextAlign.start, style: style),
          if (c.sub != null)
            Text(c.sub!, textAlign: c.center ? TextAlign.center : TextAlign.start, style: const TextStyle(fontSize: 12, color: Tw.gray500, height: 1.3)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final table = Table(
      border: TableBorder.all(color: Tw.gray300),
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      children: [
        if (header != null) TableRow(decoration: BoxDecoration(color: headerColor), children: [for (final c in header!) _cell(c, head: true)]),
        for (final (i, row) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(color: rowColors?[i] ?? (stripe && i.isOdd ? Tw.gray50 : Colors.white)),
            children: [for (final c in row) _cell(c, head: false)],
          ),
      ],
    );
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= minWidth) return table;
      return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: minWidth, child: table));
    });
  }
}
