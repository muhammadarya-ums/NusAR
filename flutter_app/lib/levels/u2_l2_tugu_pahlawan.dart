/// Unit 2 · Level 2 — "Sehari di Tugu Pahlawan" (Konsep Waktu)
/// Indikator: mengenali bagian hari & mencocokkan aktivitas dengan waktunya.
///
/// Ronde 1  Waktu Apa?      : tebak bagian hari dari langit di Tugu Pahlawan.
/// Ronde 2  Kegiatan Sehari : seret kartu kegiatan ke waktu yang cocok.
/// Ronde 3  Urutan Hari     : susun pagi → siang → sore → malam.
library;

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

const _parts = DayPart.values;
const Map<DayPart, IconData> _partIcon = {
  DayPart.pagi: Icons.wb_twilight_rounded,
  DayPart.siang: Icons.wb_sunny_rounded,
  DayPart.sore: Icons.wb_twilight_rounded,
  DayPart.malam: Icons.nightlight_round,
};
const Map<DayPart, String> _partClue = {
  DayPart.pagi: 'Matahari baru terbit dan ayam berkokok.',
  DayPart.siang: 'Matahari tinggi di atas kepala dan terasa panas.',
  DayPart.sore: 'Matahari mulai terbenam, langit berwarna jingga.',
  DayPart.malam: 'Langit gelap, ada bulan dan bintang.',
};
const Map<DayPart, String> _partEmoji = {DayPart.pagi: '🐓', DayPart.siang: '🌴', DayPart.sore: '🪁', DayPart.malam: '🦉'};

String _partName(DayPart p) => dayInfo[p]!.label.toLowerCase();

class Activity {
  const Activity(this.id, this.part, this.label, this.emoji);
  final String id;
  final DayPart part;
  final String label;
  final String emoji;
}

const _activities = [
  Activity('sarapan', DayPart.pagi, 'Sarapan', '🍳'),
  Activity('berangkat', DayPart.pagi, 'Berangkat sekolah', '🎒'),
  Activity('makan-siang', DayPart.siang, 'Makan siang', '🍛'),
  Activity('pulang', DayPart.siang, 'Pulang sekolah', '🏫'),
  Activity('layangan', DayPart.sore, 'Main layang-layang', '🪁'),
  Activity('mandi-sore', DayPart.sore, 'Mandi sore', '🛁'),
  Activity('tidur', DayPart.malam, 'Tidur nyenyak', '😴'),
  Activity('bintang', DayPart.malam, 'Melihat bintang', '🔭'),
];

class Unit2Level2 extends StatelessWidget {
  const Unit2Level2({super.key});

  static List<RoundDef> createRounds() {
    final asks = shuffled(_parts).take(2).toList();
    final cards = shuffled([for (final p in _parts) pickOne(_activities.where((a) => a.part == p).toList())]);
    return [
      RoundDef(
        id: 'guess',
        title: 'Waktu Apa?',
        build: (api) => GuessRound(api: api, asks: asks),
      ),
      RoundDef(
        id: 'match',
        title: 'Kegiatan Sehari',
        build: (api) => MatchRound(api: api, cards: cards),
      ),
      RoundDef(
        id: 'order',
        title: 'Urutan Hari',
        build: (api) => DayOrderRound(api: api),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      levelId: 'u2-l2',
      mascot: MascotName.ning,
      theme: GameThemes.time,
      scenery: const HeroScenery(),
      cover: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final row in const [
              [DayPart.pagi, DayPart.siang],
              [DayPart.sore, DayPart.malam],
            ]) ...[
              if (row.first == DayPart.sore) const SizedBox(height: 4),
              Expanded(
                child: Row(
                  children: [
                    for (final p in row) ...[
                      if (p != row.first) const SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SkyPanel(part: p),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      intro: 'Ini Tugu Pahlawan, kebanggaan Surabaya! Langitnya berubah dari pagi sampai malam. Ayo kenali waktu dan kegiatan kita sehari-hari.',
      createRounds: createRounds,
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 1 — Waktu Apa?
// ---------------------------------------------------------------------------

class GuessRound extends StatefulWidget {
  const GuessRound({super.key, required this.api, required this.asks});
  final RoundApi api;
  final List<DayPart> asks;

  @override
  State<GuessRound> createState() => _GuessRoundState();
}

class _GuessRoundState extends State<GuessRound> with MountMixin {
  int _step = 0;

  @override
  void onMount() => widget.api.instruct('Lihat langit di Tugu Pahlawan. Sekarang waktu apa?');

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    final part = widget.asks[_step];
    final wide = isWide(context);
    final panelW = (MediaQuery.sizeOf(context).width * 0.86).clamp(0, 380).toDouble();
    final panel = PopIn(
      key: ValueKey(_step),
      child: Container(
        width: panelW,
        height: panelW * 3 / 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(27),
          child: SkyPanel(
            part: part,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Positioned(
                    left: box.maxWidth * 0.08,
                    bottom: box.maxHeight * 0.06,
                    width: box.maxWidth * 0.22,
                    height: box.maxHeight * 0.22,
                    child: Emo(_partEmoji[part]!),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final grid = ChoiceGrid<DayPart>(
      key: ValueKey('c$_step'),
      api: api,
      options: _parts,
      keyOf: (p) => p,
      isCorrect: (p) => p == part,
      labelOf: (p) => dayInfo[p]!.label,
      cardWidth: wide ? 140 : 128,
      cardHeight: wide ? 96 : 84,
      wrongText: (_) => 'Coba lihat lagi. ${_partClue[part]}',
      layout: (cards) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [cards[0], const SizedBox(width: 12), cards[1]]),
          const SizedBox(height: 12),
          Row(mainAxisSize: MainAxisSize.min, children: [cards[2], const SizedBox(width: 12), cards[3]]),
        ],
      ),
      builder: (context, p, _) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_partIcon[p], size: 36, color: p == DayPart.malam ? const Color(0xFF4338CA) : const Color(0xFFF59E0B)),
            const SizedBox(height: 2),
            Text(dayInfo[p]!.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.1)),
          ],
        ),
      ),
      onCorrect: (p) {
        final sentence = 'Betul, ini waktu ${_partName(p)}! ${_partClue[p]}';
        if (_step < widget.asks.length - 1) {
          api
              .good(sentence)
              .then(
                (_) => api.after(300, () {
                  setState(() => _step++);
                  api.instruct('Sekarang waktu apa?');
                }),
              );
        } else {
          api.complete(sentence);
        }
      },
    );
    return RoundScroll(
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        children: [
          panel,
          SizedBox(width: wide ? 24 : 0, height: wide ? 0 : 12),
          grid,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 2 — Kegiatan Sehari (cocokkan)
// ---------------------------------------------------------------------------

class MatchRound extends StatefulWidget {
  const MatchRound({super.key, required this.api, required this.cards});
  final RoundApi api;
  final List<Activity> cards;

  @override
  State<MatchRound> createState() => _MatchRoundState();
}

class _MatchRoundState extends State<MatchRound> with MountMixin {
  int _index = 0;
  final Map<DayPart, List<Activity>> _placed = {for (final p in _parts) p: []};
  int _bump = 0;
  late final DndController _dnd = DndController(_drop);

  RoundApi get api => widget.api;
  Activity? get _card => _index < widget.cards.length ? widget.cards[_index] : null;

  @override
  void onMount() => api.instruct('Kapan Cak ${widget.cards[0].label.toLowerCase()}? Seret kartunya ke waktu yang cocok.');

  @override
  void dispose() {
    _dnd.dispose();
    super.dispose();
  }

  bool _drop(String itemId, String zone) {
    final card = _card;
    if (card == null || card.id != itemId) return false;
    final part = DayPart.values.byName(zone);
    if (part != card.part) {
      setState(() => _bump++);
      api.mistake('Hmm, ${card.label.toLowerCase()} biasanya bukan waktu ${_partName(part)}. Coba lagi!');
      return false;
    }
    setState(() {
      _placed[part]!.add(card);
      _index++;
    });
    api.sfx(Sfx.pop);
    if (_index >= widget.cards.length) {
      api.complete('Hebat! Semua kegiatan sudah di waktu yang tepat.');
    } else {
      final next = widget.cards[_index];
      api.good('Betul, ${card.label.toLowerCase()} waktu ${_partName(part)}.').then((finished) {
        if (finished && mounted) api.instruct('Kapan Cak ${next.label.toLowerCase()}?');
      });
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final card = _card;
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768),
            child: Row(
              children: [
                for (final p in _parts) ...[
                  if (p != _parts.first) SizedBox(width: wide ? 12 : 8),
                  Expanded(
                    child: DropZone(
                      controller: _dnd,
                      id: p.name,
                      label: dayInfo[p]!.label,
                      hint: api.hint && card?.part == p,
                      child: Container(
                        height: wide ? 150 : 118,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 6))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: SkyPanel(
                            part: p,
                            showTugu: false,
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 6,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(color: const Color(0xE6FFFFFF), borderRadius: BorderRadius.circular(999)),
                                      child: Text(dayInfo[p]!.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 4,
                                  right: 4,
                                  bottom: 4,
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 2,
                                    runSpacing: 2,
                                    children: [
                                      for (final a in _placed[p]!)
                                        PopIn(
                                          key: ValueKey(a.id),
                                          child: Container(
                                            width: 36,
                                            height: 36,
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(color: const Color(0xE6FFFFFF), borderRadius: BorderRadius.circular(12)),
                                            child: Emo(a.emoji),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 150),
            child: card == null
                ? const SizedBox(height: 150)
                : Shake(
                    trigger: _bump == 0 ? null : _bump,
                    child: PopIn(
                      key: ValueKey(card.id),
                      child: DragItem(
                        key: ValueKey('${card.id}-$_bump'),
                        controller: _dnd,
                        id: card.id,
                        label: card.label,
                        radius: 24,
                        child: Container(
                          width: 150,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [BoxShadow(color: GColors.cardShadow, offset: Offset(0, 6))],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: 80, height: 80, child: Emo(card.emoji)),
                              Text(
                                card.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          const Opacity(
            opacity: 0.6,
            child: Text(
              'Seret kartu, atau ketuk kartu lalu ketuk waktunya.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ronde 3 — Urutan Hari
// ---------------------------------------------------------------------------

class DayOrderRound extends StatefulWidget {
  const DayOrderRound({super.key, required this.api});
  final RoundApi api;

  @override
  State<DayOrderRound> createState() => _DayOrderRoundState();
}

class _DayOrderRoundState extends State<DayOrderRound> with MountMixin {
  late final List<SeqCard> _cards = shuffled([
    for (final (i, p) in _parts.indexed)
      SeqCard(
        id: p.name,
        order: i,
        label: dayInfo[p]!.label,
        art: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SkyPanel(part: p, showTugu: false),
        ),
      ),
  ]);

  @override
  void onMount() => widget.api.instruct('Susun waktu dalam sehari. Mulai dari yang paling awal!');

  @override
  Widget build(BuildContext context) {
    return RoundScroll(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Center(
        child: SequenceBoard(api: widget.api, cards: _cards, onSolved: () => widget.api.complete('Betul! Pagi, siang, sore, lalu malam.')),
      ),
    );
  }
}
