import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../core/scoring.dart';

/// Narasi suara (Text-to-Speech Bahasa Indonesia).
///
/// - `speak` tidak pernah melempar error dan selalu selesai: bila TTS mati,
///   tidak tersedia, atau macet, ia menunggu perkiraan durasi ucapan agar alur
///   permainan tetap berjalan dengan tempo yang sama.
/// - Ucapan baru menyela ucapan sebelumnya; hasil `false` berarti disela.
class SpeechService {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  /// Bisa diganti di pengujian agar tidak memanggil plugin.
  @visibleForTesting
  static bool useEngine = true;

  final ValueNotifier<bool> speaking = ValueNotifier(false);

  bool _enabled = true;
  bool _slow = false;
  FlutterTts? _tts;
  Future<bool>? _ready;
  bool _hasIndonesian = false;
  int _generation = 0;
  Completer<void>? _current;

  bool get hasIndonesianVoice => _hasIndonesian;

  /// Mesin TTS sudah siap dipakai.
  bool get engineReady => _tts != null;

  static final RegExp _emoji = RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]', unicode: true);

  void configure({required bool enabled, required bool slow}) {
    _enabled = enabled;
    _slow = slow;
    if (!enabled) stop();
  }

  double get _webRate => _slow ? 0.72 : 0.9;

  Future<bool> _init() {
    return _ready ??= () async {
      if (!useEngine) return false;
      try {
        final tts = FlutterTts();
        await tts.awaitSpeakCompletion(true);
        // iPhone/iPad: narasi adalah bagian inti pelajaran, jadi tetap
        // terdengar walau tombol senyap aktif, dan bercampur dengan efek
        // suara (pengaturan yang sama dipakai SfxService). No-op selain iOS.
        await tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [IosTextToSpeechAudioCategoryOptions.mixWithOthers],
        );
        final available = await tts.isLanguageAvailable('id-ID');
        _hasIndonesian = available == true;
        await tts.setLanguage(_hasIndonesian ? 'id-ID' : 'id');
        if (_hasIndonesian && _isApple) await _preferBestAppleVoice(tts);
        await tts.setPitch(1.05);
        await tts.setVolume(1.0);
        tts.setCompletionHandler(_finishCurrent);
        tts.setCancelHandler(_finishCurrent);
        tts.setErrorHandler((_) => _finishCurrent());
        _tts = tts;
        return true;
      } catch (_) {
        return false;
      }
    }();
  }

  /// Siapkan mesin TTS lebih awal (dipanggil saat aplikasi mulai).
  Future<void> warmUp() => _init();

  static bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

  /// iOS/macOS punya suara Indonesia bawaan (kualitas "default") dan bisa
  /// mengunduh versi "enhanced"/"premium" yang jauh lebih jernih. Pakai yang
  /// terbaik yang sudah terpasang. (Android tidak: suaranya bisa butuh
  /// internet, jadi dibiarkan memakai pilihan mesin TTS.)
  Future<void> _preferBestAppleVoice(FlutterTts tts) async {
    try {
      final voices = await tts.getVoices;
      if (voices is! List) return;
      Map<String, String>? best;
      var bestRank = 0;
      for (final v in voices) {
        if (v is! Map) continue;
        if (!'${v['locale']}'.toLowerCase().startsWith('id')) continue;
        final rank = switch ('${v['quality']}') {
          'premium' => 2,
          'enhanced' => 1,
          _ => 0,
        };
        if (rank > bestRank) {
          bestRank = rank;
          best = {'name': '${v['name']}', 'locale': '${v['locale']}', 'identifier': '${v['identifier'] ?? ''}'};
        }
      }
      if (best != null) await tts.setVoice(best);
    } catch (_) {
      // Tetap memakai suara Indonesia bawaan.
    }
  }

  void _finishCurrent() {
    final c = _current;
    if (c != null && !c.isCompleted) c.complete();
  }

  Future<bool> speak(String text) async {
    final gen = ++_generation;
    _finishCurrent();
    final clean = text.replaceAll(_emoji, '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return true;

    final estimate = estimateSpeechMs(clean, _webRate);
    final done = Completer<void>();
    _current = done;
    _setSpeaking(true);

    Future<void> work() async {
      if (!_enabled || !await _init() || _tts == null) {
        await Future<void>.delayed(Duration(milliseconds: estimate));
        return;
      }
      if (gen != _generation) return;
      try {
        // Android, iOS & macOS: 0.5 = kecepatan normal; skala disamakan
        // dengan versi web.
        await _tts!.setSpeechRate(_webRate * 0.5);
        await _tts!.speak(clean);
      } catch (_) {
        await Future<void>.delayed(Duration(milliseconds: estimate));
      }
    }

    unawaited(work().then((_) {
      if (!done.isCompleted) done.complete();
    }));
    await Future.any<void>([done.future, Future<void>.delayed(Duration(milliseconds: estimate * 2 + 2500))]);
    final finished = gen == _generation;
    if (finished) {
      _current = null;
      _setSpeaking(false);
    }
    return finished;
  }

  bool _speakingTarget = false;
  bool _speakingScheduled = false;

  /// Ubah status bicara dengan aman: bila dipanggil saat pohon widget sedang
  /// dibangun/dilepas (mis. dari `dispose`), tunda ke akhir frame agar tidak
  /// memicu `setState` saat framework terkunci.
  void _setSpeaking(bool value) {
    _speakingTarget = value;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase != SchedulerPhase.persistentCallbacks && phase != SchedulerPhase.midFrameMicrotasks) {
      speaking.value = value;
      return;
    }
    if (_speakingScheduled) return;
    _speakingScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _speakingScheduled = false;
      speaking.value = _speakingTarget;
    });
  }

  void stop() {
    _generation++;
    _finishCurrent();
    _current = null;
    _setSpeaking(false);
    final tts = _tts;
    if (tts != null) unawaited(tts.stop().catchError((_) => null));
  }
}
