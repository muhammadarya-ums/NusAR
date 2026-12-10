import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Efek suara game. Nada dibuat dari resep yang sama dengan versi web
/// (lihat tool/gen_sfx.py): lembut dan tenang, tanpa efek menakutkan.
enum Sfx { tap, select, pop, correct, tryAgain, star, win, step, bump, whoosh, splash, stamp, drop, open }

class SfxService {
  SfxService._();

  static final SfxService instance = SfxService._();

  @visibleForTesting
  static bool useEngine = true;

  bool enabled = true;

  /// Beberapa pemutar per suara, dipakai bergiliran agar bunyi yang sama bisa
  /// tumpang-tindih (mis. ketukan cepat). Jumlahnya tetap: tidak ada pemutar
  /// baru yang dibuat saat bermain.
  final Map<Sfx, List<AudioPlayer>> _players = {};
  final Map<Sfx, int> _next = {};
  Future<void>? _loading;

  static String _file(Sfx s) => switch (s) {
        Sfx.tryAgain => 'try_again',
        _ => s.name,
      };

  /// Muat semua suara. SFX tidak meminta audio focus sehingga tidak
  /// memotong narasi TTS.
  Future<void> preload() {
    return _loading ??= () async {
      if (!useEngine) return;
      try {
        await AudioPlayer.global.setAudioContext(AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
            usageType: AndroidUsageType.game,
            contentType: AndroidContentType.sonification,
          ),
          // iOS: sama dengan narasi (SpeechService) agar keduanya tidak
          // saling mengganti pengaturan sesi audio. macOS mengabaikannya.
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ));
        for (final s in Sfx.values) {
          final count = s == Sfx.tap || s == Sfx.step || s == Sfx.pop ? 3 : 2;
          final list = <AudioPlayer>[];
          for (var i = 0; i < count; i++) {
            final player = AudioPlayer()
              // Posisi putar tidak dipakai. Tanpa ini, mode lowLatency (yang
              // tidak pernah melapor "selesai") membuat plugin meminta frame
              // baru terus-menerus → aplikasi tidak pernah idle, boros baterai.
              ..positionUpdater = null;
            // Mode latensi rendah hanya ada di Android (iOS/macOS: no-op).
            await player.setPlayerMode(PlayerMode.lowLatency);
            await player.setReleaseMode(ReleaseMode.stop);
            await player.setVolume(0.9);
            await player.setSource(AssetSource('sfx/${_file(s)}.wav'));
            list.add(player);
          }
          _players[s] = list;
        }
      } catch (e) {
        debugPrint('SFX tidak bisa dimuat: $e');
      }
    }();
  }

  void play(Sfx name) {
    if (!enabled || !useEngine) return;
    final list = _players[name];
    if (list == null || list.isEmpty) {
      unawaited(preload());
      return;
    }
    final i = (_next[name] ?? 0) % list.length;
    _next[name] = i + 1;
    final player = list[i];
    unawaited(() async {
      try {
        await player.stop();
        await player.resume();
      } catch (_) {
        // Bunyi gagal diputar tidak boleh mengganggu permainan.
      }
    }());
  }
}
