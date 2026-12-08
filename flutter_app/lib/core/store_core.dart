/// Inti state aplikasi NusAR: tipe data + fungsi murni (tanpa Flutter).
/// Semua perubahan state immutable sehingga mudah diuji dan aman disimpan.
/// Format JSON sama dengan versi web (`nusar_state_v2`).
library;

import 'dart:math';

import 'catalog.dart';

const String stateKey = 'nusar_state_v2';
const String guestKey = '__tamu__';
const int historyLimit = 200;

class LevelRecord {
  const LevelRecord({
    this.attempts = 0,
    this.completions = 0,
    this.bestStars = 0,
    this.lastStars = 0,
    this.totalMistakes = 0,
    this.totalHints = 0,
    this.lastMistakes = 0,
    this.lastHints = 0,
    this.bestTimeMs,
    this.lastPlayedAt,
    this.firstCompletedAt,
  });

  final int attempts;
  final int completions;
  final int bestStars;
  final int lastStars;
  final int totalMistakes;
  final int totalHints;
  final int lastMistakes;
  final int lastHints;
  final int? bestTimeMs;
  final int? lastPlayedAt;
  final int? firstCompletedAt;

  LevelRecord copyWith({
    int? attempts,
    int? completions,
    int? bestStars,
    int? lastStars,
    int? totalMistakes,
    int? totalHints,
    int? lastMistakes,
    int? lastHints,
    int? bestTimeMs,
    int? lastPlayedAt,
    int? firstCompletedAt,
  }) {
    return LevelRecord(
      attempts: attempts ?? this.attempts,
      completions: completions ?? this.completions,
      bestStars: bestStars ?? this.bestStars,
      lastStars: lastStars ?? this.lastStars,
      totalMistakes: totalMistakes ?? this.totalMistakes,
      totalHints: totalHints ?? this.totalHints,
      lastMistakes: lastMistakes ?? this.lastMistakes,
      lastHints: lastHints ?? this.lastHints,
      bestTimeMs: bestTimeMs ?? this.bestTimeMs,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      firstCompletedAt: firstCompletedAt ?? this.firstCompletedAt,
    );
  }

  Map<String, Object?> toJson() => {
        'attempts': attempts,
        'completions': completions,
        'bestStars': bestStars,
        'lastStars': lastStars,
        'totalMistakes': totalMistakes,
        'totalHints': totalHints,
        'lastMistakes': lastMistakes,
        'lastHints': lastHints,
        'bestTimeMs': bestTimeMs,
        'lastPlayedAt': lastPlayedAt,
        'firstCompletedAt': firstCompletedAt,
      };

  factory LevelRecord.fromJson(Object? raw) {
    final r = raw is Map ? raw : const {};
    return LevelRecord(
      attempts: _int(r['attempts']),
      completions: _int(r['completions']),
      bestStars: _int(r['bestStars']),
      lastStars: _int(r['lastStars']),
      totalMistakes: _int(r['totalMistakes']),
      totalHints: _int(r['totalHints']),
      lastMistakes: _int(r['lastMistakes']),
      lastHints: _int(r['lastHints']),
      bestTimeMs: _intOrNull(r['bestTimeMs']),
      lastPlayedAt: _intOrNull(r['lastPlayedAt']),
      firstCompletedAt: _intOrNull(r['firstCompletedAt']),
    );
  }
}

class HistoryEntry {
  const HistoryEntry({required this.id, required this.label, required this.at});

  final String id;
  final String label;

  /// Epoch ms.
  final int? at;

  Map<String, Object?> toJson() => {'id': id, 'label': label, 'at': at};
}

class Profile {
  const Profile({
    required this.name,
    this.levels = const {},
    this.history = const [],
    this.tocPages = const [],
    this.createdAt = 0,
  });

  final String name;
  final Map<String, LevelRecord> levels;
  final List<HistoryEntry> history;
  final List<int> tocPages;
  final int createdAt;

  bool get hasData => history.isNotEmpty || tocPages.isNotEmpty || levels.isNotEmpty;

  Profile copyWith({
    String? name,
    Map<String, LevelRecord>? levels,
    List<HistoryEntry>? history,
    List<int>? tocPages,
    int? createdAt,
  }) {
    return Profile(
      name: name ?? this.name,
      levels: levels ?? this.levels,
      history: history ?? this.history,
      tocPages: tocPages ?? this.tocPages,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'levels': {for (final e in levels.entries) e.key: e.value.toJson()},
        'history': [for (final h in history) h.toJson()],
        'tocPages': tocPages,
        'createdAt': createdAt,
      };
}

class Settings {
  const Settings({this.voice = true, this.sfx = true, this.haptics = true, this.slowSpeech = false});

  final bool voice;
  final bool sfx;
  final bool haptics;
  final bool slowSpeech;

  Settings copyWith({bool? voice, bool? sfx, bool? haptics, bool? slowSpeech}) => Settings(
        voice: voice ?? this.voice,
        sfx: sfx ?? this.sfx,
        haptics: haptics ?? this.haptics,
        slowSpeech: slowSpeech ?? this.slowSpeech,
      );

  Map<String, Object?> toJson() => {'voice': voice, 'sfx': sfx, 'haptics': haptics, 'slowSpeech': slowSpeech};

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.voice == voice &&
      other.sfx == sfx &&
      other.haptics == haptics &&
      other.slowSpeech == slowSpeech;

  @override
  int get hashCode => Object.hash(voice, sfx, haptics, slowSpeech);
}

class AppState {
  const AppState({required this.activeProfile, required this.profiles, required this.settings});

  final String? activeProfile;
  final Map<String, Profile> profiles;
  final Settings settings;

  factory AppState.initial() => const AppState(
        activeProfile: null,
        profiles: {guestKey: Profile(name: 'Tamu')},
        settings: Settings(),
      );

  String get activeKey => activeProfile ?? guestKey;

  Profile get active => profiles[activeKey] ?? Profile(name: activeProfile ?? 'Tamu');

  bool get isLoggedIn => activeProfile != null;

  AppState copyWith({String? Function()? activeProfile, Map<String, Profile>? profiles, Settings? settings}) {
    return AppState(
      activeProfile: activeProfile != null ? activeProfile() : this.activeProfile,
      profiles: profiles ?? this.profiles,
      settings: settings ?? this.settings,
    );
  }

  Map<String, Object?> toJson() => {
        'version': 2,
        'activeProfile': activeProfile,
        'profiles': {for (final e in profiles.entries) e.key: e.value.toJson()},
        'settings': settings.toJson(),
      };
}

class CompletionInput {
  const CompletionInput({required this.stars, required this.mistakes, required this.hints, required this.durationMs});

  final int stars;
  final int mistakes;
  final int hints;
  final int durationMs;
}

// ---------------------------------------------------------------------------
// Operasi state (murni)
// ---------------------------------------------------------------------------

String normalizeName(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

String profileKey(String name) => normalizeName(name).toLowerCase();

AppState _withProfile(AppState state, String key, Profile Function(Profile p) update) {
  final current = state.profiles[key] ?? Profile(name: key == guestKey ? 'Tamu' : key);
  return state.copyWith(profiles: {...state.profiles, key: update(current)});
}

/// Masuk dengan nama panggilan. Profil per nama disimpan terpisah sehingga satu
/// tablet sekolah bisa dipakai bergantian. Profil baru mengambil alih progres
/// yang dibuat sebagai tamu agar tidak hilang.
AppState login(AppState state, String rawName, int now) {
  final name = normalizeName(rawName);
  if (name.isEmpty) return state;
  final key = profileKey(name);
  final existing = state.profiles[key];
  final guest = state.profiles[guestKey];
  final profiles = {...state.profiles};
  if (existing != null) {
    profiles[key] = existing.copyWith(name: name);
  } else if (guest != null && guest.hasData) {
    profiles[key] = guest.copyWith(name: name, createdAt: now);
    profiles[guestKey] = Profile(name: 'Tamu', createdAt: now);
  } else {
    profiles[key] = Profile(name: name, createdAt: now);
  }
  return state.copyWith(activeProfile: () => key, profiles: profiles);
}

/// Keluar: data profil tetap tersimpan di perangkat.
AppState logout(AppState state) => state.copyWith(activeProfile: () => null);

final Random _idRandom = Random();

List<HistoryEntry> _pushHistory(List<HistoryEntry> history, String label, int now) {
  final entry = HistoryEntry(id: '$now-${_idRandom.nextInt(1 << 30).toRadixString(36)}', label: label, at: now);
  return [entry, ...history].take(historyLimit).toList();
}

AppState addHistory(AppState state, String label, int now) =>
    _withProfile(state, state.activeKey, (p) => p.copyWith(history: _pushHistory(p.history, label, now)));

AppState recordLevelStart(AppState state, String id, int now) {
  return _withProfile(state, state.activeKey, (p) {
    final rec = p.levels[id] ?? const LevelRecord();
    return p.copyWith(levels: {...p.levels, id: rec.copyWith(attempts: rec.attempts + 1, lastPlayedAt: now)});
  });
}

AppState recordLevelComplete(AppState state, String id, CompletionInput result, String historyLabel, int now) {
  return _withProfile(state, state.activeKey, (p) {
    final rec = p.levels[id] ?? const LevelRecord(attempts: 1);
    final next = LevelRecord(
      attempts: rec.attempts,
      completions: rec.completions + 1,
      bestStars: max(rec.bestStars, result.stars),
      lastStars: result.stars,
      totalMistakes: rec.totalMistakes + result.mistakes,
      totalHints: rec.totalHints + result.hints,
      lastMistakes: result.mistakes,
      lastHints: result.hints,
      bestTimeMs: rec.bestTimeMs == null ? result.durationMs : min(rec.bestTimeMs!, result.durationMs),
      lastPlayedAt: now,
      firstCompletedAt: rec.firstCompletedAt ?? now,
    );
    return p.copyWith(levels: {...p.levels, id: next}, history: _pushHistory(p.history, historyLabel, now));
  });
}

AppState markTocPages(AppState state, List<int> pages) {
  return _withProfile(state, state.activeKey, (p) {
    final merged = {...p.tocPages, ...pages}.toList()..sort();
    return merged.length == p.tocPages.length ? p : p.copyWith(tocPages: merged);
  });
}

AppState updateSettings(AppState state, Settings settings) => state.copyWith(settings: settings);

AppState resetActiveProfile(AppState state, int now) {
  final key = state.activeKey;
  final name = state.profiles[key]?.name ?? 'Tamu';
  return state.copyWith(profiles: {...state.profiles, key: Profile(name: name, createdAt: now)});
}

int completedCount(Profile profile, Iterable<String> ids) =>
    ids.where((id) => (profile.levels[id]?.completions ?? 0) > 0).length;

// ---------------------------------------------------------------------------
// Validasi data tersimpan
// ---------------------------------------------------------------------------

int _int(Object? v, [int d = 0]) => v is num && v.isFinite ? v.toInt() : d;

int? _intOrNull(Object? v) => v is num && v.isFinite ? v.toInt() : null;

Profile _sanitizeProfile(Object? raw, String fallbackName) {
  final r = raw is Map ? raw : const {};
  final levelsRaw = r['levels'];
  final levelMap = <String, LevelRecord>{};
  if (levelsRaw is Map) {
    for (final e in levelsRaw.entries) {
      final id = '${e.key}';
      if (levelIdPattern.hasMatch(id)) levelMap[id] = LevelRecord.fromJson(e.value);
    }
  }
  final history = <HistoryEntry>[];
  final historyRaw = r['history'];
  if (historyRaw is List) {
    var i = 0;
    for (final h in historyRaw) {
      if (h is Map && h['label'] is String && (h['label'] as String).isNotEmpty) {
        history.add(HistoryEntry(id: h['id'] is String ? h['id'] as String : 'h$i', label: h['label'] as String, at: _intOrNull(h['at'])));
      }
      i++;
    }
  }
  final tocRaw = r['tocPages'];
  final toc = tocRaw is List ? tocRaw.whereType<num>().map((n) => n.toInt()).toList() : <int>[];
  final name = r['name'];
  return Profile(
    name: name is String && name.isNotEmpty ? name : fallbackName,
    levels: levelMap,
    history: history.take(historyLimit).toList(),
    tocPages: toc,
    createdAt: _int(r['createdAt']),
  );
}

/// Pulihkan state dari JSON; data rusak/asing diganti nilai bawaan.
AppState sanitizeState(Object? raw) {
  final base = AppState.initial();
  if (raw is! Map || raw['version'] != 2) return base;
  final profiles = <String, Profile>{};
  final profilesRaw = raw['profiles'];
  if (profilesRaw is Map) {
    for (final e in profilesRaw.entries) {
      final key = '${e.key}';
      profiles[key] = _sanitizeProfile(e.value, key == guestKey ? 'Tamu' : key);
    }
  }
  profiles.putIfAbsent(guestKey, () => const Profile(name: 'Tamu'));
  final activeRaw = raw['activeProfile'];
  final active = activeRaw is String && profiles.containsKey(activeRaw) ? activeRaw : null;
  final s = raw['settings'] is Map ? raw['settings'] as Map : const {};
  bool b(Object? v, bool d) => v is bool ? v : d;
  return AppState(
    activeProfile: active,
    profiles: profiles,
    settings: Settings(
      voice: b(s['voice'], true),
      sfx: b(s['sfx'], true),
      haptics: b(s['haptics'], true),
      slowSpeech: b(s['slowSpeech'], false),
    ),
  );
}

// ---------------------------------------------------------------------------
// Format waktu riwayat (Bahasa Indonesia)
// ---------------------------------------------------------------------------

const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String _two(int n) => n.toString().padLeft(2, '0');

String formatHistoryTime(int? at, int now) {
  if (at == null) return '';
  final date = DateTime.fromMillisecondsSinceEpoch(at);
  final today = DateTime.fromMillisecondsSinceEpoch(now);
  final yesterday = today.subtract(const Duration(days: 1));
  final time = '${_two(date.hour)}.${_two(date.minute)}';
  if (_sameDay(date, today)) return 'Hari ini, pukul $time';
  if (_sameDay(date, yesterday)) return 'Kemarin, pukul $time';
  return '${date.day} ${_months[date.month - 1]} ${date.year}, pukul $time';
}
