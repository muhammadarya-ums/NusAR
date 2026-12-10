import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../core/store_core.dart' show Settings;
import '../services/sfx.dart';
import '../services/speech.dart';
import '../ui/shell.dart';
import '../ui/tw.dart';

typedef _Toggle = ({String label, String desc, IconData icon, bool Function(Settings s) get, Settings Function(Settings s, bool v) set});

final List<_Toggle> _toggles = [
  (label: 'Narasi suara', desc: 'Cak & Ning membacakan instruksi.', icon: Icons.volume_up_rounded, get: (s) => s.voice, set: (s, v) => s.copyWith(voice: v)),
  (label: 'Narasi pelan', desc: 'Suara dibacakan lebih lambat.', icon: Icons.speed_rounded, get: (s) => s.slowSpeech, set: (s, v) => s.copyWith(slowSpeech: v)),
  (label: 'Efek suara', desc: 'Bunyi saat menyentuh & berhasil.', icon: Icons.music_note_rounded, get: (s) => s.sfx, set: (s, v) => s.copyWith(sfx: v)),
  (label: 'Getar', desc: 'Getaran ringan sebagai umpan balik.', icon: Icons.smartphone_rounded, get: (s) => s.haptics, set: (s, v) => s.copyWith(haptics: v)),
];

const _h2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Tw.slate800);

/// Mac tidak bisa bergetar, jadi pilihan "Getar" disembunyikan di sana.
List<_Toggle> get _platformToggles =>
    defaultTargetPlatform == TargetPlatform.macOS ? _toggles.where((t) => t.label != 'Getar').toList() : _toggles;

/// Cara memasang suara Bahasa Indonesia, sesuai menu di tiap platform.
String get _voiceHint => switch (defaultTargetPlatform) {
      TargetPlatform.iOS =>
        'Perangkat ini belum memiliki suara Bahasa Indonesia. Buka Pengaturan → Aksesibilitas → Konten Lisan → Suara, lalu unduh suara Bahasa Indonesia agar narasi terdengar jelas.',
      TargetPlatform.macOS =>
        'Mac ini belum memiliki suara Bahasa Indonesia. Buka Pengaturan Sistem → Aksesibilitas → Konten Lisan → Suara Sistem → Kelola Suara, lalu unduh suara Bahasa Indonesia agar narasi terdengar jelas.',
      _ =>
        'Perangkat ini belum memiliki suara Bahasa Indonesia. Pasang "Google Text-to-Speech" dan unduh paket Bahasa Indonesia agar narasi terdengar jelas.',
    };

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _confirmReset = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    SpeechService.instance.warmUp().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _testVoice() {
    SfxService.instance.play(Sfx.correct);
    SpeechService.instance.speak('Halo! Aku Ning. Suaraku sudah terdengar, kan?');
  }

  @override
  void dispose() {
    SpeechService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final state = AppStore.instance.state;
        final settings = state.settings;
        return AppShell(
          eyebrow: 'PENGATURAN',
          title: 'Pengaturan',
          titleEm: 'Aplikasi.',
          topTitle: 'Pengaturan',
          topSubtitle: 'Suara, getar & data',
          children: [
            ShellCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Suara & Getar', style: _h2),
                  const SizedBox(height: 16),
                  for (final (i, t) in _platformToggles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _SwitchRow(
                      label: t.label,
                      desc: t.desc,
                      icon: t.icon,
                      on: t.get(settings),
                      onChanged: (v) => AppStore.instance.updateSettings(t.set(settings, v)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  BlockButton(label: 'Coba Suara', onTap: _testVoice, fontSize: 16, weight: FontWeight.w900),
                  if (SpeechService.instance.engineReady && !SpeechService.instance.hasIndonesianVoice) ...[
                    const SizedBox(height: 12),
                    Text(_voiceHint, style: const TextStyle(fontSize: 14, color: Tw.slate500, height: 1.5)),
                  ],
                ],
              ),
            ),
            ShellCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Data Progres', style: _h2),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(text: 'Profil aktif: '),
                      TextSpan(text: state.isLoggedIn ? state.active.name : 'Tamu', style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate700)),
                      const TextSpan(text: '. Data tersimpan di perangkat ini.'),
                    ]),
                    style: const TextStyle(fontSize: 14, color: Tw.slate500, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: _confirmReset ? _confirmBox() : _resetButton(),
                  ),
                  if (_done)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text('Progres profil sudah dihapus.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Tw.teal600)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _resetButton() => BlockButton(
        label: 'Hapus progres profil ini',
        icon: Icons.restart_alt_rounded,
        color: Tw.red50,
        foreground: Tw.red500,
        shadowColor: null,
        fontSize: 16,
        weight: FontWeight.w700,
        onTap: () => setState(() {
          _confirmReset = true;
          _done = false;
        }),
      );

  Widget _confirmBox() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Tw.red50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Tw.red100, width: 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Semua bintang, riwayat, dan catatan level untuk profil ini akan dihapus dan tidak bisa dikembalikan. Lanjutkan?',
              style: TextStyle(fontWeight: FontWeight.w700, color: Tw.red600, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: BlockButton(
                    label: 'Batal',
                    color: Colors.white,
                    foreground: Tw.slate600,
                    shadowColor: null,
                    radius: 12,
                    height: 48,
                    fontSize: 16,
                    weight: FontWeight.w700,
                    onTap: () => setState(() => _confirmReset = false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BlockButton(
                    label: 'Ya, hapus',
                    color: Tw.red500,
                    shadowColor: null,
                    radius: 12,
                    height: 48,
                    fontSize: 16,
                    weight: FontWeight.w700,
                    onTap: () {
                      AppStore.instance.resetActiveProfile();
                      setState(() {
                        _confirmReset = false;
                        _done = true;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.desc, required this.icon, required this.on, required this.onChanged});
  final String label;
  final String desc;
  final IconData icon;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: on,
        label: '$label. $desc',
        excludeSemantics: true,
        onTap: () => onChanged(!on),
        child: Tap(
          scale: 0.99,
          onTap: () => onChanged(!on),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Tw.slate50, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: on ? Tw.teal100 : Tw.slate200, shape: BoxShape.circle),
                  child: Icon(icon, size: 22, color: on ? Tw.teal600 : Tw.slate400),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Tw.slate800)),
                      Text(desc, style: const TextStyle(fontSize: 14, color: Tw.slate500)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 32,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: on ? Tw.teal500 : Tw.slate300, borderRadius: BorderRadius.circular(999)),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
