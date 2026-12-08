import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/haptics.dart';
import '../services/sfx.dart';
import '../services/speech.dart';
import 'catalog.dart';
import 'store_core.dart' as core;
import 'store_core.dart' show AppState, CompletionInput, Settings;

/// Tempat penyimpanan state (bisa diganti di pengujian).
abstract class StateStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class PrefsStorage implements StateStorage {
  SharedPreferencesWithCache? _prefs;

  Future<SharedPreferencesWithCache> _get() async => _prefs ??= await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {core.stateKey}),
      );

  @override
  Future<String?> read() async => (await _get()).getString(core.stateKey);

  @override
  Future<void> write(String value) async => (await _get()).setString(core.stateKey, value);
}

class MemoryStorage implements StateStorage {
  MemoryStorage([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
}

/// Store pusat aplikasi: satu sumber kebenaran untuk profil, progres level,
/// riwayat, dan pengaturan. Disimpan otomatis ke perangkat.
class AppStore extends ChangeNotifier {
  AppStore._();

  static final AppStore instance = AppStore._();

  AppState _state = AppState.initial();
  StateStorage _storage = MemoryStorage();
  Timer? _saveTimer;
  bool _loaded = false;

  AppState get state => _state;
  core.Profile get profile => _state.active;
  Settings get settings => _state.settings;
  bool get loaded => _loaded;

  Future<void> load(StateStorage storage) async {
    _storage = storage;
    try {
      final raw = await storage.read();
      _state = raw == null ? AppState.initial() : core.sanitizeState(jsonDecode(raw));
    } catch (_) {
      _state = AppState.initial();
    }
    _loaded = true;
    _applySettings();
    notifyListeners();
  }

  /// Hanya untuk pengujian.
  @visibleForTesting
  void resetForTest([AppState? state]) {
    _saveTimer?.cancel();
    _state = state ?? AppState.initial();
    _storage = MemoryStorage();
    _applySettings();
    notifyListeners();
  }

  void _set(AppState next) {
    if (identical(next, _state)) return;
    final settingsChanged = next.settings != _state.settings;
    _state = next;
    if (settingsChanged) _applySettings();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 250), flush);
  }

  /// Tulis segera (dipanggil juga saat aplikasi ke latar belakang).
  Future<void> flush() async {
    _saveTimer?.cancel();
    try {
      await _storage.write(jsonEncode(_state.toJson()));
    } catch (e) {
      debugPrint('Gagal menyimpan progres: $e');
    }
  }

  void _applySettings() {
    final s = _state.settings;
    SpeechService.instance.configure(enabled: s.voice, slow: s.slowSpeech);
    SfxService.instance.enabled = s.sfx;
    Haptics.enabled = s.haptics;
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  void login(String name) => _set(core.login(_state, name, _now));
  void logout() => _set(core.logout(_state));
  void addHistory(String label) => _set(core.addHistory(_state, label, _now));
  void levelStarted(String id) => _set(core.recordLevelStart(_state, id, _now));
  void levelCompleted(String id, CompletionInput result, String label) =>
      _set(core.recordLevelComplete(_state, id, result, label, _now));
  void markTocPages(List<int> pages) => _set(core.markTocPages(_state, pages));
  void updateSettings(Settings settings) => _set(core.updateSettings(_state, settings));
  void resetActiveProfile() => _set(core.resetActiveProfile(_state, _now));

  int completedInUnit(int unit) => core.completedCount(profile, getUnit(unit).levels.map((l) => l.id));
}
