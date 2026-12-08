import 'package:flutter/widgets.dart';

import '../services/sfx.dart';

enum Tone { info, good, gentle }

/// Fungsi yang disediakan GameShell (stabil selama satu permainan).
abstract class GameCore {
  Future<bool> say(String text, [Tone tone = Tone.info]);
  Future<bool> instruct(String text);
  Future<bool> good([String? text]);
  void mistake([String? text]);
  void complete([String? text]);
  void playSfx(Sfx name);
  void tap();
}

/// Penjadwal yang otomatis batal saat ronde ditutup.
abstract class RoundTimers {
  void after(int ms, VoidCallback fn);
}

/// API yang diberikan GameShell ke setiap ronde permainan.
class RoundApi {
  const RoundApi(this._core, this._timers, {required this.hint});

  final GameCore _core;
  final RoundTimers _timers;

  /// true bila mode bantuan aktif (tampilkan petunjuk jawaban benar).
  final bool hint;

  /// Tampilkan teks di balon maskot dan ucapkan. Selesai saat ucapan selesai/disela.
  Future<bool> say(String text, [Tone tone = Tone.info]) => _core.say(text, tone);

  /// Seperti [say], sekaligus menjadi instruksi yang bisa diputar ulang.
  Future<bool> instruct(String text) => _core.instruct(text);

  /// Umpan balik positif (bunyi benar + getar + maskot bersorak).
  Future<bool> good([String? text]) => _core.good(text);

  /// Jawaban belum tepat: umpan balik lembut; bantuan muncul setelah 2x.
  void mistake([String? text]) => _core.mistake(text);

  /// Ronde selesai → perayaan lalu ronde berikutnya / hasil akhir.
  void complete([String? text]) => _core.complete(text);

  void sfx(Sfx name) => _core.playSfx(name);

  /// Bunyi ketuk + getar ringan.
  void tap() => _core.tap();

  /// Jalankan [fn] setelah jeda; batal otomatis bila ronde ditutup.
  void after(int ms, VoidCallback fn) => _timers.after(ms, fn);
}

/// Satu ronde permainan.
class RoundDef {
  const RoundDef({required this.id, required this.title, required this.build});

  final String id;
  final String title;
  final Widget Function(RoundApi api) build;
}

/// Jalankan [fn] sekali setelah frame pertama (pengganti `useMount` di web).
mixin MountMixin<T extends StatefulWidget> on State<T> {
  void onMount();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) onMount();
    });
  }
}
