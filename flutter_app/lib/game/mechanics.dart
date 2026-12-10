import 'dart:collection';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/sfx.dart';
import 'round_api.dart';
import 'theme.dart';
import 'widgets.dart';

// ======================================================================
// Pilihan jawaban
// ======================================================================

typedef OptionBuilder<T> = Widget Function(BuildContext context, T option, OptionState state);

/// Kumpulan kartu pilihan: benar → centang hijau; belum tepat → goyang lembut
/// dan dihitung sebagai kesalahan; mode bantuan menyorot jawaban benar.
class ChoiceGrid<T> extends StatefulWidget {
  const ChoiceGrid({
    super.key,
    required this.api,
    required this.options,
    required this.keyOf,
    required this.isCorrect,
    required this.builder,
    required this.onCorrect,
    this.wrongText,
    this.labelOf,
    this.spacing = 12,
    this.cardPadding = const EdgeInsets.all(8),
    this.cardWidth,
    this.cardHeight,
    this.layout,
  });

  final RoundApi api;
  final List<T> options;
  final Object Function(T option) keyOf;
  final bool Function(T option) isCorrect;
  final OptionBuilder<T> builder;
  final void Function(T option) onCorrect;
  final String? Function(T option)? wrongText;
  final String Function(T option)? labelOf;
  final double spacing;
  final EdgeInsets cardPadding;
  final double? cardWidth;
  final double? cardHeight;

  /// Tata letak khusus; bawaan: Wrap rata tengah.
  final Widget Function(List<Widget> cards)? layout;

  @override
  State<ChoiceGrid<T>> createState() => _ChoiceGridState<T>();
}

class _ChoiceGridState<T> extends State<ChoiceGrid<T>> {
  Object? _wrong;
  Object? _solved;
  int _shake = 0;

  void _choose(T o) {
    if (_solved != null) return;
    final key = widget.keyOf(o);
    if (widget.isCorrect(o)) {
      setState(() {
        _solved = key;
        _wrong = null;
      });
      widget.onCorrect(o);
    } else {
      setState(() {
        _wrong = key;
        _shake++;
      });
      widget.api.mistake(widget.wrongText?.call(o));
      widget.api.after(750, () {
        if (_wrong == key) setState(() => _wrong = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      for (final o in widget.options)
        () {
          final key = widget.keyOf(o);
          final state = _solved == key
              ? OptionState.correct
              : _solved != null
                  ? OptionState.dim
                  : _wrong == key
                      ? OptionState.wrong
                      : OptionState.idle;
          return GCard(
            key: ValueKey(key),
            state: state,
            hint: widget.api.hint && _solved == null && widget.isCorrect(o),
            onTap: () => _choose(o),
            semanticLabel: widget.labelOf?.call(o),
            shakeTrigger: _shake,
            padding: widget.cardPadding,
            width: widget.cardWidth,
            height: widget.cardHeight,
            child: widget.builder(context, o, state),
          );
        }(),
    ];
    return widget.layout?.call(cards) ??
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: widget.spacing, runSpacing: widget.spacing, children: cards);
  }
}

/// Pilihan angka besar (76–92 px).
class NumberChoices extends StatelessWidget {
  const NumberChoices({super.key, required this.api, required this.choices, required this.answer, required this.onCorrect, this.wrongText});

  final RoundApi api;
  final List<int> choices;
  final int answer;
  final VoidCallback onCorrect;
  final String? Function(int n)? wrongText;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.sizeOf(context).shortestSide >= 600;
    final size = big ? 92.0 : 76.0;
    return ChoiceGrid<int>(
      api: api,
      options: choices,
      keyOf: (n) => n,
      isCorrect: (n) => n == answer,
      onCorrect: (_) => onCorrect(),
      wrongText: wrongText,
      labelOf: (n) => 'Angka $n',
      cardWidth: size,
      cardHeight: size,
      cardPadding: EdgeInsets.zero,
      builder: (context, n, _) => Center(
        child: Text('$n', style: TextStyle(fontSize: big ? 48 : 38, fontWeight: FontWeight.w800, height: 1)),
      ),
    );
  }
}

// ======================================================================
// Seret & lepas (dengan alternatif ketuk-pilih lalu ketuk tujuan)
// ======================================================================

/// Kembalikan true bila benda diterima zona; false → benda kembali.
typedef DropHandler = bool Function(String item, String zone);

class DndController extends ChangeNotifier {
  DndController(this.onDrop);

  DropHandler onDrop;
  String? _selected;
  String? _over;
  final LinkedHashMap<String, GlobalKey> _zones = LinkedHashMap();

  String? get selected => _selected;
  String? get over => _over;

  void select(String? id) {
    if (_selected == id) return;
    _selected = id;
    notifyListeners();
  }

  void setOver(String? id) {
    if (_over == id) return;
    _over = id;
    notifyListeners();
  }

  bool drop(String item, String zone) => onDrop(item, zone);

  void _register(String id, GlobalKey key) => _zones[id] = key;

  void _unregister(String id, GlobalKey key) {
    if (_zones[id] == key) _zones.remove(id);
  }

  String? zoneAt(Offset global) {
    String? hit;
    for (final e in _zones.entries) {
      final box = e.value.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        // Pakai transformasi penuh agar tetap tepat bila area diperkecil
        // (FittedBox di layar sempit).
        final rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
        if (rect.contains(global)) hit = e.key;
      }
    }
    return hit;
  }
}

class DragItem extends StatefulWidget {
  const DragItem({
    super.key,
    required this.controller,
    required this.id,
    required this.child,
    this.onTap,
    this.hint = false,
    this.label,
    this.disabled = false,
    this.radius = 16,
  });

  final DndController controller;
  final String id;
  final Widget child;

  /// Bila diisi, ketukan langsung menjalankan aksi ini (bukan memilih).
  final VoidCallback? onTap;
  final bool hint;
  final String? label;
  final bool disabled;
  final double radius;

  @override
  State<DragItem> createState() => _DragItemState();
}

class _DragItemState extends State<DragItem> {
  OverlayEntry? _entry;
  Offset _origin = Offset.zero;
  Size _size = Size.zero;
  Offset _delta = Offset.zero;
  Offset _pointer = Offset.zero;
  int _bounce = 0;

  bool get _dragging => _entry != null;

  void _start(DragStartDetails d) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final rect = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
    // Bayangan seret digambar seukuran aslinya, berpusat di posisi benda.
    _size = box.size;
    _origin = rect.center - _size.center(Offset.zero);
    _delta = Offset.zero;
    _pointer = d.globalPosition;
    widget.controller.select(null);
    final style = DefaultTextStyle.of(context).style;
    final theme = GameThemeScope.of(context);
    final overlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (_) => Positioned(
        left: _origin.dx + _delta.dx,
        top: _origin.dy + _delta.dy,
        width: _size.width,
        height: _size.height,
        child: IgnorePointer(
          child: GameThemeScope(
            theme: theme,
            child: DefaultTextStyle(
              style: style,
              child: Transform.scale(
                scale: 1.1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.radius),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 14))],
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
    setState(() {});
  }

  void _update(DragUpdateDetails d) {
    if (!_dragging) return;
    _delta += d.delta;
    _pointer = d.globalPosition;
    _entry!.markNeedsBuild();
    widget.controller.setOver(widget.controller.zoneAt(_pointer));
  }

  void _end({bool cancelled = false}) {
    if (!_dragging) return;
    _entry!.remove();
    _entry = null;
    final c = widget.controller;
    final zone = cancelled ? null : c.zoneAt(_pointer);
    c.setOver(null);
    final ok = zone != null && c.drop(widget.id, zone);
    if (mounted) setState(() => _bounce += ok ? 0 : 1);
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final selected = widget.controller.selected == widget.id;
        Widget body = AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: selected ? (Matrix4.translationValues(0, -6, 0)..scaleByDouble(1.06, 1.06, 1, 1)) : Matrix4.identity(),
          transformAlignment: Alignment.center,
          foregroundDecoration: selected
              ? BoxDecoration(borderRadius: BorderRadius.circular(widget.radius), border: Border.all(color: GColors.gold, width: 5))
              : null,
          child: child,
        );
        body = Opacity(opacity: _dragging ? 0.25 : (widget.disabled ? 0.5 : 1), child: body);
        body = Pulse(trigger: _bounce, scale: 1.08, child: body);
        return Semantics(
          button: true,
          selected: selected,
          label: widget.label,
          child: MouseRegion(
            cursor: widget.disabled ? MouseCursor.defer : SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.disabled
                  ? null
                  : () {
                      if (widget.onTap != null) {
                        widget.onTap!();
                      } else {
                        widget.controller.select(selected ? null : widget.id);
                      }
                    },
              onPanStart: widget.disabled ? null : _start,
              onPanUpdate: widget.disabled ? null : _update,
              onPanEnd: widget.disabled ? null : (_) => _end(),
              onPanCancel: widget.disabled ? null : () => _end(cancelled: true),
              child: HintGlow(active: widget.hint && !_dragging, radius: widget.radius, child: body),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class DropZone extends StatefulWidget {
  const DropZone({super.key, required this.controller, required this.id, required this.child, this.hint = false, this.label, this.radius = 24});

  final DndController controller;
  final String id;
  final Widget child;
  final bool hint;
  final String? label;
  final double radius;

  @override
  State<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<DropZone> {
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.controller._register(widget.id, _key);
  }

  @override
  void didUpdateWidget(DropZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id || oldWidget.controller != widget.controller) {
      oldWidget.controller._unregister(oldWidget.id, _key);
      widget.controller._register(widget.id, _key);
    }
  }

  @override
  void dispose() {
    widget.controller._unregister(widget.id, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final c = widget.controller;
        final over = c.over == widget.id;
        final armed = c.selected != null;
        return Semantics(
          button: armed,
          label: widget.label,
          child: MouseRegion(
            cursor: armed ? SystemMouseCursors.click : MouseCursor.defer,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final item = c.selected;
                if (item != null) {
                  c.select(null);
                  c.drop(item, widget.id);
                }
              },
              child: HintGlow(
                active: widget.hint,
                ring: false,
                radius: widget.radius,
                child: Container(
                  key: _key,
                  foregroundDecoration: over || armed
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.radius),
                          border: Border.all(color: GColors.gold.withValues(alpha: over ? 1 : 0.85), width: over ? 5 : 4),
                        )
                      : null,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

// ======================================================================
// Menyusun kartu berurutan
// ======================================================================

class SeqCard {
  const SeqCard({required this.id, required this.order, required this.label, required this.art});

  final String id;

  /// Posisi benar, mulai 0.
  final int order;
  final String label;
  final Widget art;
}

const List<String> ordinals = ['Pertama', 'Kedua', 'Ketiga', 'Keempat', 'Kelima'];

class SequenceBoard extends StatefulWidget {
  const SequenceBoard({super.key, required this.api, required this.cards, required this.onSolved, this.wrongText});

  final RoundApi api;

  /// Urutan tampil di bawah (sudah diacak oleh pemanggil).
  final List<SeqCard> cards;
  final VoidCallback onSolved;
  final String? wrongText;

  @override
  State<SequenceBoard> createState() => _SequenceBoardState();
}

class _SequenceBoardState extends State<SequenceBoard> {
  late List<String?> _placed = List.filled(widget.cards.length, null);
  String? _bump;
  int _bumpCount = 0;
  late final DndController _dnd = DndController((item, zone) => _place(item, int.parse(zone.substring(5))));

  int get _nextSlot => _placed.indexOf(null);

  SeqCard? _card(String? id) {
    for (final c in widget.cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool _place(String cardId, int slot) {
    final card = _card(cardId);
    if (card == null || _placed[slot] != null || _placed.contains(cardId)) return false;
    final api = widget.api;
    if (card.order != slot) {
      setState(() {
        _bump = cardId;
        _bumpCount++;
      });
      api.after(600, () => setState(() => _bump = null));
      api.mistake(widget.wrongText ??
          (slot == _nextSlot ? 'Hmm, apa yang terjadi ${ordinals[slot].toLowerCase()}?' : 'Isi kotak nomor kecil dulu, ya.'));
      return false;
    }
    final next = [..._placed];
    next[slot] = cardId;
    setState(() => _placed = next);
    api.sfx(Sfx.pop);
    if (next.every((e) => e != null)) {
      widget.onSolved();
    } else {
      api.say('${ordinals[slot]}: ${card.label}.', Tone.good);
    }
    return true;
  }

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final size = MediaQuery.sizeOf(context);
    final short = size.height <= 560;
    final wide = size.width >= 640;
    final slotW = wide ? 150.0 : 104.0;
    final artSize = short ? 48.0 : (wide ? 80.0 : 64.0);
    final api = widget.api;
    final nextSlot = _nextSlot;
    final hintCard = api.hint ? widget.cards.where((c) => c.order == nextSlot).map((c) => c.id).firstOrNull : null;
    final pool = widget.cards.where((c) => !_placed.contains(c.id)).toList();

    Widget cardFace(SeqCard c) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: artSize, height: artSize, child: c.art),
            const SizedBox(height: 4),
            Text(c.label, textAlign: TextAlign.center, style: TextStyle(fontSize: wide ? 14 : 12, fontWeight: FontWeight.w800, height: 1.1)),
          ],
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: wide ? 8 : 6,
          runSpacing: 8,
          children: [
            for (var slot = 0; slot < _placed.length; slot++) ...[
              DropZone(
                controller: _dnd,
                id: 'slot-$slot',
                label: 'Kotak ${ordinals[slot]}',
                hint: api.hint && slot == nextSlot,
                child: Container(
                  width: slotW,
                  constraints: BoxConstraints(minHeight: short ? 96 : 132),
                  padding: EdgeInsets.all(short ? 4 : 8),
                  decoration: BoxDecoration(
                    color: _placed[slot] != null ? GColors.greenBg : const Color(0x8CFFFFFF),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _placed[slot] != null ? GColors.green : const Color(0xE6FFFFFF), width: 4),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _placed[slot] != null ? GColors.green : theme.accent),
                        child: Text('${slot + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, height: 1)),
                      ),
                      const SizedBox(height: 4),
                      if (_card(_placed[slot]) case final c?)
                        PopIn(child: cardFace(c))
                      else
                        Text(ordinals[slot], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.ink.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ),
              if (wide && slot < _placed.length - 1)
                Icon(Icons.arrow_forward_rounded, size: 24, color: theme.ink.withValues(alpha: 0.5)),
            ],
          ],
        ),
        SizedBox(height: short ? 10 : 24),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: short ? 0 : 150),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final c in pool)
                DragItem(
                  key: ValueKey(c.id),
                  controller: _dnd,
                  id: c.id,
                  label: c.label,
                  hint: hintCard == c.id,
                  radius: 24,
                  onTap: () {
                    api.tap();
                    final slot = _nextSlot;
                    if (slot >= 0) _place(c.id, slot);
                  },
                  child: Shake(
                    trigger: _bump == c.id ? _bumpCount : null,
                    child: GCard(width: wide ? 150 : 112, padding: const EdgeInsets.all(8), child: cardFace(c)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ======================================================================
// Peta petak (labirin) dengan tombol arah
// ======================================================================

enum Dir { up, down, left, right }

class Pos {
  const Pos(this.r, this.c);
  final int r;
  final int c;

  Pos operator +(Pos o) => Pos(r + o.r, c + o.c);

  @override
  bool operator ==(Object other) => other is Pos && other.r == r && other.c == c;

  @override
  int get hashCode => Object.hash(r, c);

  @override
  String toString() => '($r,$c)';
}

const Map<Dir, Pos> dirDelta = {Dir.up: Pos(-1, 0), Dir.down: Pos(1, 0), Dir.left: Pos(0, -1), Dir.right: Pos(0, 1)};
const Map<Dir, String> dirWord = {Dir.up: 'atas', Dir.down: 'bawah', Dir.left: 'kiri', Dir.right: 'kanan'};
const Map<Dir, IconData> dirIcon = {
  Dir.up: Icons.arrow_upward_rounded,
  Dir.down: Icons.arrow_downward_rounded,
  Dir.left: Icons.arrow_back_rounded,
  Dir.right: Icons.arrow_forward_rounded,
};

sealed class CellCheck {
  const CellCheck();
}

class CellOk extends CellCheck {
  const CellOk();
}

class CellWall extends CellCheck {
  const CellWall();
}

class CellDanger extends CellCheck {
  const CellDanger(this.message);
  final String message;
}

/// BFS jalur terpendek; daftar posisi setelah [from] hingga [to].
List<Pos> shortestPath(int rows, int cols, Pos from, Pos to, bool Function(Pos p) walkable) {
  int key(Pos p) => p.r * cols + p.c;
  final prev = <int, int>{};
  final queue = Queue<Pos>()..add(from);
  final seen = <int>{key(from)};
  while (queue.isNotEmpty) {
    final cur = queue.removeFirst();
    if (cur == to) break;
    for (final d in dirDelta.values) {
      final n = cur + d;
      if (n.r < 0 || n.c < 0 || n.r >= rows || n.c >= cols || seen.contains(key(n)) || !walkable(n)) continue;
      seen.add(key(n));
      prev[key(n)] = key(cur);
      queue.add(n);
    }
  }
  if (!seen.contains(key(to))) return [];
  final path = <Pos>[];
  var k = key(to);
  while (k != key(from)) {
    path.insert(0, Pos(k ~/ cols, k % cols));
    k = prev[k]!;
  }
  return path;
}

Dir dirBetween(Pos a, Pos b) {
  if (b.r < a.r) return Dir.up;
  if (b.r > a.r) return Dir.down;
  return b.c < a.c ? Dir.left : Dir.right;
}

class GridMaze extends StatefulWidget {
  const GridMaze({
    super.key,
    required this.api,
    required this.rows,
    required this.cols,
    required this.start,
    required this.goal,
    required this.check,
    required this.cellBuilder,
    required this.player,
    required this.goalNode,
    required this.onArrive,
    this.route,
    this.showGuide = false,
    this.onRouteStep,
    this.wrongDirText,
  });

  final RoundApi api;
  final int rows;
  final int cols;
  final Pos start;
  final Pos goal;
  final CellCheck Function(Pos p) check;
  final Widget Function(Pos p) cellBuilder;
  final Widget player;
  final Widget goalNode;
  final VoidCallback onArrive;

  /// Mode "ikuti instruksi": urutan arah yang harus ditekan.
  final List<Dir>? route;

  /// Tampilkan panah arah berikutnya tanpa menunggu bantuan.
  final bool showGuide;

  /// Dipanggil saat sekelompok arah baru dimulai (untuk diucapkan).
  final void Function(Dir dir, int steps)? onRouteStep;
  final String Function(Dir expected)? wrongDirText;

  @override
  State<GridMaze> createState() => _GridMazeState();
}

class _GridMazeState extends State<GridMaze> {
  late Pos _pos = widget.start;
  int _routeIdx = 0;
  int _shake = 0;
  bool _done = false;
  int _announced = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  void _announce() {
    final route = widget.route;
    if (!mounted || route == null || widget.onRouteStep == null || _done || _routeIdx >= route.length) return;
    if (_routeIdx != 0 && route[_routeIdx] == route[_routeIdx - 1]) return;
    if (_announced == _routeIdx) return;
    _announced = _routeIdx;
    var steps = 0;
    while (_routeIdx + steps < route.length && route[_routeIdx + steps] == route[_routeIdx]) {
      steps++;
    }
    widget.onRouteStep!(route[_routeIdx], steps);
  }

  bool _walkable(Pos p) => widget.check(p) is CellOk;

  List<Pos> get _hintPath =>
      widget.api.hint && widget.route == null && !_done ? shortestPath(widget.rows, widget.cols, _pos, widget.goal, _walkable) : const [];

  Dir? get _expected {
    final route = widget.route;
    if (route != null) return _routeIdx < route.length ? route[_routeIdx] : null;
    final path = _hintPath;
    return path.isEmpty ? null : dirBetween(_pos, path.first);
  }

  void _move(Dir dir) {
    if (_done) return;
    final api = widget.api;
    final route = widget.route;
    if (route != null) {
      final want = route[_routeIdx];
      if (dir != want) {
        setState(() => _shake++);
        api.mistake(widget.wrongDirText?.call(want) ?? 'Coba dengarkan lagi. Ayo ke ${dirWord[want]}.');
        return;
      }
    }
    final n = _pos + dirDelta[dir]!;
    final outside = n.r < 0 || n.c < 0 || n.r >= widget.rows || n.c >= widget.cols;
    final res = outside ? const CellWall() : widget.check(n);
    switch (res) {
      case CellDanger(:final message):
        setState(() => _shake++);
        api.mistake(message);
        return;
      case CellWall():
        setState(() => _shake++);
        api.sfx(Sfx.bump);
        return;
      case CellOk():
        break;
    }
    api.sfx(Sfx.step);
    setState(() {
      _pos = n;
      if (route != null) _routeIdx++;
    });
    if (n == widget.goal) {
      setState(() => _done = true);
      widget.onArrive();
    } else {
      _announce();
    }
  }

  void _tapCell(Pos p) {
    if ((p.r - _pos.r).abs() + (p.c - _pos.c).abs() != 1) return;
    _move(dirBetween(_pos, p));
  }

  @override
  Widget build(BuildContext context) {
    final hintPath = _hintPath;
    final expected = _expected;
    final guide = !_done && expected != null && (widget.showGuide || widget.api.hint) ? expected : null;
    return LayoutBuilder(builder: (context, box) {
      final side = box.maxWidth > box.maxHeight * 1.15;
      final padW = side ? 230.0 : 0.0;
      // D-pad 3×64 + 2×8 = 208, ditambah jarak 16 ke papan.
      final padH = side ? 0.0 : 226.0;
      final cell = math.max(
        28.0,
        math.min(math.min((box.maxWidth - padW - 8) / widget.cols, (box.maxHeight - padH - 8) / widget.rows), 96.0).floorToDouble(),
      );
      final board = Shake(
        trigger: _shake == 0 ? null : _shake,
        child: Container(
          width: cell * widget.cols + 8,
          height: cell * widget.rows + 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                for (var r = 0; r < widget.rows; r++)
                  for (var c = 0; c < widget.cols; c++)
                    Positioned(
                      left: c * cell,
                      top: r * cell,
                      width: cell,
                      height: cell,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _tapCell(Pos(r, c)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              widget.cellBuilder(Pos(r, c)),
                              if (hintPath.contains(Pos(r, c)))
                                Padding(
                                  padding: EdgeInsets.all(cell * 0.3),
                                  child: Twinkle(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: GColors.gold,
                                        shape: BoxShape.circle,
                                        boxShadow: [BoxShadow(color: GColors.gold, blurRadius: 12)],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                Positioned(
                  left: widget.goal.c * cell,
                  top: widget.goal.r * cell,
                  width: cell,
                  height: cell,
                  child: IgnorePointer(child: Bob(child: Padding(padding: EdgeInsets.all(cell * 0.05), child: widget.goalNode))),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: const Cubic(.3, .8, .4, 1.2),
                  left: _pos.c * cell,
                  top: _pos.r * cell,
                  width: cell,
                  height: cell,
                  child: IgnorePointer(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: Padding(padding: EdgeInsets.all(cell * 0.04), child: widget.player)),
                        if (guide != null)
                          Positioned(
                            left: dirDelta[guide]!.c * cell * 0.85,
                            top: dirDelta[guide]!.r * cell * 0.85,
                            width: cell,
                            height: cell,
                            child: _GuideArrow(dir: guide, size: cell),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final pad = DPad(onMove: _move, highlight: guide);
      // Di layar sangat kecil (sel minimum 28px) semuanya diperkecil agar
      // tidak terpotong.
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: side
              ? Row(mainAxisSize: MainAxisSize.min, children: [board, const SizedBox(width: 16), pad])
              : Column(mainAxisSize: MainAxisSize.min, children: [board, const SizedBox(height: 16), pad]),
        ),
      );
    });
  }
}

class _GuideArrow extends StatelessWidget {
  const _GuideArrow({required this.dir, required this.size});
  final Dir dir;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Loop(
        period: const Duration(milliseconds: 1000),
        builder: (_, t, child) => Transform.scale(scale: 1 + 0.12 * math.sin(t * math.pi), child: child),
        child: Container(
          width: size * 0.8,
          height: size * 0.8,
          decoration: const BoxDecoration(
            color: GColors.gold,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: GColors.gold, blurRadius: 18)],
          ),
          child: Icon(dirIcon[dir], size: size * 0.56, color: GColors.goldInk),
        ),
      ),
    );
  }
}

class DPad extends StatelessWidget {
  const DPad({super.key, required this.onMove, this.highlight});
  final void Function(Dir dir) onMove;
  final Dir? highlight;

  @override
  Widget build(BuildContext context) {
    Widget btn(Dir dir) => GButton(
          label: '',
          icon: dirIcon[dir],
          fontSize: 30,
          minHeight: 64,
          padding: EdgeInsets.zero,
          style: highlight == dir ? GButtonStyle.gold : GButtonStyle.accent,
          glow: highlight == dir,
          onPressed: () => onMove(dir),
        );
    Widget cell(Dir? dir) => SizedBox(
          width: 64,
          height: 64,
          child: dir == null ? null : Semantics(label: 'Ke ${dirWord[dir]}', button: true, excludeSemantics: true, child: btn(dir)),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [cell(null), const SizedBox(width: 8), cell(Dir.up), const SizedBox(width: 8), cell(null)]),
        const SizedBox(height: 8),
        Row(mainAxisSize: MainAxisSize.min, children: [cell(Dir.left), const SizedBox(width: 8), cell(null), const SizedBox(width: 8), cell(Dir.right)]),
        const SizedBox(height: 8),
        Row(mainAxisSize: MainAxisSize.min, children: [cell(null), const SizedBox(width: 8), cell(Dir.down), const SizedBox(width: 8), cell(null)]),
      ],
    );
  }
}

// ======================================================================
// Mencari titik bahaya
// ======================================================================

class Hotspot {
  const Hotspot({
    required this.id,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.hazard,
    required this.label,
    required this.say,
    required this.art,
  });

  final String id;

  /// Posisi & ukuran dalam persen terhadap adegan.
  final double x;
  final double y;
  final double w;
  final double h;
  final bool hazard;
  final String label;

  /// Kalimat yang diucapkan saat diketuk.
  final String say;
  final Widget art;
}

class HazardScene extends StatefulWidget {
  const HazardScene({
    super.key,
    required this.api,
    required this.spots,
    required this.required,
    required this.background,
    required this.onDone,
    this.aspect = 16 / 10,
    this.onFound,
  });

  final RoundApi api;
  final List<Hotspot> spots;
  final int required;
  final Widget background;
  final double aspect;
  final VoidCallback onDone;
  final void Function(int found)? onFound;

  @override
  State<HazardScene> createState() => _HazardSceneState();
}

class _HazardSceneState extends State<HazardScene> {
  final List<String> _found = [];
  String? _wobble;
  int _wobbleCount = 0;

  bool get _done => _found.length >= widget.required;

  void _tap(Hotspot s) {
    if (_done || _found.contains(s.id)) return;
    final api = widget.api;
    if (s.hazard) {
      setState(() => _found.add(s.id));
      widget.onFound?.call(_found.length);
      if (_found.length >= widget.required) {
        widget.onDone();
      } else {
        api.good(s.say);
      }
    } else {
      setState(() {
        _wobble = s.id;
        _wobbleCount++;
      });
      api.after(600, () => setState(() => _wobble = null));
      api.mistake(s.say);
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    String? hintId;
    if (api.hint && !_done) {
      for (final s in widget.spots) {
        if (s.hazard && !_found.contains(s.id)) {
          hintId = s.id;
          break;
        }
      }
    }
    return LayoutBuilder(builder: (context, box) {
      final width = math.max(0.0, math.min(box.maxWidth - 16, (box.maxHeight - 64) * widget.aspect));
      final height = width / widget.aspect;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GPill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_rounded, color: GColors.red, size: 20),
                const SizedBox(width: 8),
                Text('Ditemukan ${_found.length} / ${widget.required}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (width > 0)
            Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(child: widget.background),
                    for (final s in widget.spots)
                      () {
                        final inner = Size(width - 8, height - 8);
                        final w = math.max(48.0, inner.width * s.w / 100);
                        final h = math.max(48.0, inner.height * s.h / 100);
                        final found = _found.contains(s.id);
                        return Positioned(
                          left: inner.width * s.x / 100,
                          top: inner.height * s.y / 100,
                          width: w,
                          height: h,
                          child: HintGlow(
                            active: hintId == s.id,
                            radius: 16,
                            child: Shake(
                              trigger: _wobble == s.id ? _wobbleCount : null,
                              child: Pressable(
                                onTap: () => _tap(s),
                                semanticLabel: s.label,
                                builder: (context, pressed) => AnimatedScale(
                                  scale: pressed ? 0.95 : 1,
                                  duration: const Duration(milliseconds: 100),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned.fill(child: s.art),
                                      if (found)
                                        Positioned.fill(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(color: GColors.red, width: 4),
                                            ),
                                          ),
                                        ),
                                      if (found)
                                        Positioned(
                                          right: -4,
                                          top: -4,
                                          child: PopIn(
                                            child: Container(
                                              width: 34,
                                              height: 34,
                                              decoration: BoxDecoration(
                                                color: GColors.red,
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.white, width: 3),
                                              ),
                                              child: const Icon(Icons.warning_rounded, size: 18, color: Colors.white),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}
