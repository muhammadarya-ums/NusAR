/// Unit 2 · Level 3 — "Kisah Hari Pahlawan" (Mengurutkan Peristiwa)
/// Indikator: menyusun 3–4 kartu peristiwa berurutan & menceritakan ulang.
///
/// Ronde 1  Pagi Cak       : urutkan 3 kegiatan pagi (pemanasan).
/// Ronde 2  10 November    : urutkan 4 peristiwa perjuangan Surabaya.
/// Ronde 3  Ceritakan Lagi : ketuk kartu 1→4 untuk bercerita, lalu jawab "setelah itu apa?".
library;

import 'package:flutter_svg/flutter_svg.dart';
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

/// Hotel Yamato: bendera Belanda yang bagian birunya dirobek.
class _TornFlag extends StatelessWidget {
  const _TornFlag();

  @override
  Widget build(BuildContext context) {
    final windows = [
      for (final x in const [18, 38, 58, 74]) '<rect x="$x" y="68" width="9" height="11" rx="1.5" fill="#93c5fd" stroke="#8a6d4a" stroke-width="1.5"/>',
    ].join();
    return Stack(
      fit: StackFit.expand,
      children: [
        SvgPicture.string(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
          '<rect x="8" y="58" width="84" height="38" rx="3" fill="#eadbc2" stroke="#8a6d4a" stroke-width="2.5"/>'
          '<path d="M4 60 L50 46 L96 60 Z" fill="#b45309" stroke="#7c2d12" stroke-width="2"/>$windows'
          '<rect x="47" y="6" width="3.5" height="44" rx="1.5" fill="#57534e"/>'
          '<path d="M62 36 L92 31 L94 38 L90 37 L88 41 L84 38 L80 42 L76 39 L72 43 L68 40 L64 43 Z" fill="#1d4ed8" transform="rotate(14 78 38)"/></svg>',
          excludeFromSemantics: true,
        ),
        Swing(
          degrees: 4,
          alignment: const Alignment(0.01, -0.8),
          child: SvgPicture.string(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
            '<rect x="50.5" y="8" width="36" height="10" fill="#e11d2a"/>'
            '<rect x="50.5" y="18" width="36" height="10" fill="#fff" stroke="#e5e7eb" stroke-width=".8"/></svg>',
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}

class _Speech extends StatelessWidget {
  const _Speech();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      const Emo('🎙️'),
      Positioned(
        right: 0,
        top: 0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(color: const Color(0xFFE11D2A), borderRadius: BorderRadius.circular(999)),
          child: const Text(
            'MERDEKA!',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ),
      ),
    ],
  );
}

class _Battle extends StatelessWidget {
  const _Battle();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Stack(
      children: [
        Positioned.fill(
          child: Padding(padding: EdgeInsets.all(box.maxWidth * 0.04), child: const MerahPutih()),
        ),
        Positioned(right: 0, bottom: 0, width: box.maxWidth * 0.48, height: box.maxHeight * 0.48, child: const Emo('✊')),
      ],
    ),
  );
}

class _History {
  const _History(this.id, this.label, this.story, this.art);
  final String id;
  final String label;
  final String story;
  final Widget art;
}

const _history = [
  _History('yamato', 'Bendera dirobek', 'Arek-arek Suroboyo merobek warna biru bendera Belanda di Hotel Yamato, sehingga menjadi Merah Putih.', _TornFlag()),
  _History('tomo', 'Bung Tomo berpidato', 'Bung Tomo berpidato lewat radio dan membakar semangat arek-arek Suroboyo.', _Speech()),
  _History('perang', '10 November berjuang', 'Pada tanggal sepuluh November, rakyat Surabaya berjuang dengan gagah berani.', _Battle()),
  _History(
    'tugu',
    'Tugu Pahlawan dibangun',
    'Tugu Pahlawan dibangun untuk mengenang jasa para pahlawan.',
    Center(child: FractionallySizedBox(widthFactor: 0.42, child: TuguArt())),
  ),
];

const _routine = [('bangun', 'Bangun tidur', '⏰'), ('mandi', 'Mandi', '🚿'), ('berangkat', 'Berangkat sekolah', '🎒')];

class Unit2Level3 extends StatelessWidget {
  const Unit2Level3({super.key});

  static List<RoundDef> createRounds() {
    final askAfter = randInt(0, _history.length - 2);
    return [
      RoundDef(
        id: 'routine',
        title: 'Pagi Cak',
        build: (api) => RoutineRound(api: api),
      ),
      RoundDef(
        id: 'history',
        title: '10 November',
        build: (api) => HistoryRound(api: api),
      ),
      RoundDef(
        id: 'retell',
        title: 'Ceritakan Lagi',
        build: (api) => RetellRound(api: api, askAfter: askAfter),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return const GameShell(
      levelId: 'u2-l3',
      mascot: MascotName.cak,
      theme: GameThemes.hero,
      scenery: HeroScenery(),
      cover: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: FractionallySizedBox(heightFactor: 0.8, child: MerahPutih())),
            SizedBox(width: 8),
            SizedBox(width: 64, child: TuguArt()),
          ],
        ),
      ),
      intro: 'Surabaya disebut Kota Pahlawan. Setiap tanggal sepuluh November kita memperingati Hari Pahlawan. Ayo susun kisahnya dengan urut!',
      createRounds: createRounds,
    );
  }
}

class _SequenceRound extends StatefulWidget {
  const _SequenceRound({required this.api, required this.cards, required this.intro, required this.done});
  final RoundApi api;
  final List<SeqCard> cards;
  final String intro;
  final String done;

  @override
  State<_SequenceRound> createState() => _SequenceRoundState();
}

class _SequenceRoundState extends State<_SequenceRound> with MountMixin {
  late final List<SeqCard> _cards = shuffled(widget.cards);

  @override
  void onMount() => widget.api.instruct(widget.intro);

  @override
  Widget build(BuildContext context) => RoundScroll(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Center(
      child: SequenceBoard(api: widget.api, cards: _cards, onSolved: () => widget.api.complete(widget.done)),
    ),
  );
}

class RoutineRound extends StatelessWidget {
  const RoutineRound({super.key, required this.api});
  final RoundApi api;

  @override
  Widget build(BuildContext context) => _SequenceRound(
    api: api,
    cards: [for (final (i, r) in _routine.indexed) SeqCard(id: r.$1, order: i, label: r.$2, art: Emo(r.$3))],
    intro: 'Ayo pemanasan! Susun kegiatan pagi Cak. Apa yang Cak lakukan pertama kali?',
    done: 'Betul! Bangun tidur, mandi, lalu berangkat sekolah.',
  );
}

class HistoryRound extends StatelessWidget {
  const HistoryRound({super.key, required this.api});
  final RoundApi api;

  @override
  Widget build(BuildContext context) => _SequenceRound(
    api: api,
    cards: [for (final (i, h) in _history.indexed) SeqCard(id: h.id, order: i, label: h.label, art: h.art)],
    intro: 'Sekarang kisah Hari Pahlawan di Surabaya. Susun kartunya dari peristiwa yang terjadi paling awal!',
    done: 'Hebat! Kamu sudah menyusun kisah Hari Pahlawan dengan urut.',
  );
}

// ---------------------------------------------------------------------------
// Ronde 3 — Ceritakan Lagi
// ---------------------------------------------------------------------------

class RetellRound extends StatefulWidget {
  const RetellRound({super.key, required this.api, required this.askAfter});
  final RoundApi api;
  final int askAfter;

  @override
  State<RetellRound> createState() => _RetellRoundState();
}

class _RetellRoundState extends State<RetellRound> with MountMixin {
  int _told = 0;
  bool _asking = false;
  late final List<_History> _options = shuffled([
    for (final (i, h) in _history.indexed)
      if (i != widget.askAfter) h,
  ]);

  RoundApi get api => widget.api;
  String get _question => 'Apa yang terjadi SETELAH ${_history[widget.askAfter].label.toLowerCase()}?';

  @override
  void onMount() => api.instruct('Ayo ceritakan lagi! Ketuk kartu nomor satu sampai empat, berurutan.');

  void _ask() {
    if (_asking || !mounted) return;
    setState(() => _asking = true);
    api.instruct(_question);
  }

  Future<void> _tell(int i) async {
    if (_asking) return;
    // Semua kartu sudah diceritakan (mis. narasi terakhir disela ketukan lain):
    // langsung lanjut ke pertanyaan agar ronde tidak macet.
    if (_told == _history.length) {
      _ask();
      return;
    }
    if (i < _told) {
      api.say(_history[i].story);
      return;
    }
    if (i > _told) {
      api.say('Mulai dari kartu nomor ${_told + 1} dulu, ya.', Tone.gentle);
      return;
    }
    api.sfx(Sfx.pop);
    setState(() => _told = i + 1);
    await api.say(_history[i].story, Tone.good);
    if (i == _history.length - 1) _ask();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final wide = isWide(context);
    if (!_asking) {
      return RoundScroll(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: wide ? 12 : 8,
          runSpacing: wide ? 12 : 8,
          children: [
            for (final (i, h) in _history.indexed)
              GCard(
                width: wide ? 170 : 150,
                state: i < _told ? OptionState.correct : OptionState.idle,
                hint: api.hint && i == _told,
                semanticLabel: '${i + 1}. ${h.label}',
                onTap: () => _tell(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: i < _told ? const Color(0xFF34C26B) : theme.accent, shape: BoxShape.circle),
                      child: i < _told
                          ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
                          : Text(
                              '${i + 1}',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: SizedBox(width: 80, height: 80, child: h.art),
                    ),
                    Text(
                      h.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, height: 1.15),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    final answer = _history[widget.askAfter + 1];
    return RoundScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GPill(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              _question,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 16),
          ChoiceGrid<_History>(
            api: api,
            options: _options,
            keyOf: (h) => h.id,
            isCorrect: (h) => h.id == answer.id,
            labelOf: (h) => h.label,
            cardWidth: 150,
            builder: (context, h, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 80, height: 80, child: h.art),
                const SizedBox(height: 4),
                Text(
                  h.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, height: 1.15),
                ),
              ],
            ),
            onCorrect: (h) => api.complete('Betul! Setelah ${_history[widget.askAfter].label.toLowerCase()}, ${h.label.toLowerCase()}.'),
          ),
        ],
      ),
    );
  }
}
