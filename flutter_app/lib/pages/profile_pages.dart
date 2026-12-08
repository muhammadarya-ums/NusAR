import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/store.dart';
import '../core/store_core.dart' show formatHistoryTime;
import '../ui/shell.dart';
import '../ui/tw.dart';

/// Kartu besar bergaya kartu Profil (`rounded-[2.5rem] p-10`).
class _BigCard extends StatelessWidget {
  const _BigCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ShellCard(radius: 40, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40), child: child);
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _login() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    AppStore.instance.login(name);
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final state = AppStore.instance.state;
        return AppShell(
          eyebrow: 'YOUR ACCOUNT',
          title: 'My',
          titleEm: 'Profile.',
          topTitle: 'Your Account',
          topSubtitle: 'Manage your profile',
          activeNav: 'Profile',
          profileActive: true,
          children: [state.isLoggedIn ? _loggedIn(state.active.name) : _loggedOut()],
        );
      },
    );
  }

  Widget _loggedIn(String name) => _BigCard(
        child: Column(
          children: [
            Container(
              width: 112,
              height: 112,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Tw.blue100, shape: BoxShape.circle),
              child: const Text('✦', style: TextStyle(fontSize: 48, color: Tw.blue600, height: 1)),
            ),
            const SizedBox(height: 24),
            Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Tw.slate800)),
            const SizedBox(height: 4),
            const Text('NusAR Explorer', style: TextStyle(color: Tw.slate500, fontWeight: FontWeight.w500)),
            const SizedBox(height: 40),
            BlockButton(
              label: 'Keluar Akun',
              icon: Icons.logout_rounded,
              color: Tw.red50,
              foreground: Tw.red500,
              shadowColor: null,
              fontSize: 16,
              weight: FontWeight.w700,
              onTap: AppStore.instance.logout,
            ),
          ],
        ),
      );

  Widget _loggedOut() => _BigCard(
        child: Column(
          children: [
            const Icon(Icons.account_circle_outlined, size: 80, color: Tw.slate300),
            const SizedBox(height: 24),
            const Text('Selamat Datang!', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Tw.slate800)),
            const SizedBox(height: 8),
            const Text(
              'Masukkan nama panggilan kamu untuk mulai menyimpan progres belajar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Tw.slate500, fontWeight: FontWeight.w500, height: 1.6),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _name,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onSubmitted: (_) => _login(),
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Tw.slate800),
              decoration: InputDecoration(
                hintText: 'Siapa namamu?',
                counterText: '',
                hintStyle: const TextStyle(color: Tw.slate400, fontWeight: FontWeight.w700),
                filled: true,
                fillColor: Tw.slate50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Tw.slate100, width: 2)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Tw.blue400, width: 2)),
              ),
            ),
            const SizedBox(height: 16),
            BlockButton(label: 'Mulai Belajar!', onTap: _name.text.trim().isEmpty ? null : _login),
          ],
        ),
      );
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final state = AppStore.instance.state;
        return AppShell(
          eyebrow: 'YOUR JOURNEY',
          title: 'My',
          titleEm: 'Progress.',
          topTitle: 'Your Journey',
          topSubtitle: 'Track your learning',
          activeNav: 'Progress',
          children: state.isLoggedIn ? _loggedIn(context) : [_loggedOut(context)],
        );
      },
    );
  }

  Widget _loggedOut(BuildContext context) => _BigCard(
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(color: Tw.slate100, shape: BoxShape.circle),
              child: const Icon(Icons.emoji_events_outlined, size: 48, color: Tw.slate300),
            ),
            const SizedBox(height: 24),
            const Text('Belum ada akun!', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Tw.slate800)),
            const SizedBox(height: 8),
            const Text(
              'Buat profil dulu yuk supaya progres belajarmu bisa tersimpan otomatis.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Tw.slate500, fontWeight: FontWeight.w500, height: 1.5),
            ),
            const SizedBox(height: 32),
            BlockButton(label: 'Buat Profil Sekarang', fontSize: 16, onTap: () => AppNav.openTab(context, Routes.profile)),
          ],
        ),
      );

  List<Widget> _loggedIn(BuildContext context) {
    final history = AppStore.instance.profile.history;
    final now = DateTime.now().millisecondsSinceEpoch;
    return [
      Container(
        margin: const EdgeInsets.only(top: 16, bottom: 24),
        padding: const EdgeInsets.all(32),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Tw.indigo500, Tw.purple500]),
          boxShadow: coloredShadow(const Color(0x80E9D5FF)),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -72,
              bottom: -72,
              child: Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x1AFFFFFF), blurRadius: 40)]),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Total aktivitas ${history.length}',
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TOTAL AKTIVITAS', style: TextStyle(color: Color(0xCCFFFFFF), fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.6)),
                          const SizedBox(height: 4),
                          Text('${history.length}', style: const TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.w900, height: 1)),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                  child: const Icon(Icons.emoji_events_outlined, size: 40, color: Tw.yellow300),
                ),
              ],
            ),
          ],
        ),
      ),
      const SectionTitle(title: 'RIWAYAT TERAKHIR'),
      if (history.isEmpty)
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: const Color(0x80FFFFFF), borderRadius: BorderRadius.circular(32), border: Border.all(color: Tw.slate100)),
          child: const Text('Belum ada modul yang kamu buka. Yuk mulai petualanganmu!',
              textAlign: TextAlign.center, style: TextStyle(color: Tw.slate400, fontWeight: FontWeight.w500)),
        )
      else
        for (final item in history)
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xE6FFFFFF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Tw.slate100),
              boxShadow: shadowSm,
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: Tw.blue50, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.menu_book_outlined, size: 28, color: Tw.blue500),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.label, style: const TextStyle(fontWeight: FontWeight.w700, color: Tw.slate800, fontSize: 18)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded, size: 14, color: Tw.yellow400),
                          const SizedBox(width: 6),
                          Text(formatHistoryTime(item.at, now), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Tw.slate400)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    ];
  }
}
