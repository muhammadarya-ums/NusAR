import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/store.dart';
import '../ui/shell.dart';
import '../ui/tw.dart';

class _Tile {
  const _Tile(this.label, this.image, this.route);
  final String label;
  final String image;
  final String route;
}

const _modules = [
  _Tile('My Modules', 'mymodules', Routes.toc),
  _Tile('Activities', 'activities', '/stage1'),
  _Tile('Quizzes', 'quizzes', Routes.quizzes),
  _Tile('My Progress', 'myprogress', Routes.progress),
];

const _materials = [
  _Tile('Surabaya Heritage', 'heritage-3d', Routes.scanHeritage),
  _Tile('Animals Around Us', 'animals-3d', Routes.scanAnimals),
  _Tile('Simple Machines', 'machine-3d', Routes.scanMachines),
];

const _quickAccess = [
  _Tile('How to Use', 'howtouse', Routes.howToUse),
  _Tile('Gallery', 'images', Routes.gallery),
  _Tile('Bookmarks', 'bookmarks', Routes.bookmarks),
  _Tile('For Teachers', 'forteachers', Routes.forTeachers),
  _Tile('Settings', 'settings', Routes.settings),
];

String _ui(String name) => 'assets/images/ui/$name.webp';

/// Catat modul yang dibuka ke riwayat (hanya bila sudah masuk profil).
void _track(String label) {
  if (AppStore.instance.state.isLoggedIn) AppStore.instance.addHistory(label);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _material = 0;
  PageController? _pages;
  double _fraction = 1;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double fraction) {
    if (_pages == null || _fraction != fraction) {
      _pages?.dispose();
      _fraction = fraction;
      _pages = PageController(viewportFraction: fraction, initialPage: _material);
    }
    return _pages!;
  }

  void _goMaterial(int index) {
    final target = index.clamp(0, _materials.length - 1);
    setState(() => _material = target);
    _pages?.animateToPage(target, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final tablet = size.width >= 760;
    final desktop = size.width >= 1100;
    final hPad = size.width * 0.05;

    final body = Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: size.height * 0.4,
          child: IgnorePointer(
            child: Opacity(opacity: 0.4, child: Image.asset(_ui('bg-ornament'), fit: BoxFit.cover, alignment: Alignment.topCenter, excludeFromSemantics: true)),
          ),
        ),
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SafeArea(bottom: false, child: _Header(showMenu: !desktop))),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(hPad, 18, hPad, 32),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _intro(),
                        _hero(tablet),
                        _tip(tablet),
                        SectionTitle(title: 'E-MODULE', action: 'View all', onAction: () => AppNav.push(context, Routes.toc)),
                        _moduleGrid(tablet),
                        SectionTitle(title: 'LEARNING MATERIALS', action: 'See all', onAction: () => AppNav.push(context, Routes.gallery)),
                        _carousel(tablet),
                        const SectionTitle(title: 'QUICK ACCESS'),
                        _quickRow(tablet),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Tw.slate50,
      drawer: desktop ? null : const Drawer(width: 260, backgroundColor: Color(0xFFF0FAF7), child: SideMenu(active: 'Home', inDrawer: true)),
      bottomNavigationBar: desktop ? null : const BottomNav(active: 'Home'),
      body: desktop ? Row(children: [const SideMenu(active: 'Home'), Expanded(child: body)]) : body,
    );
  }

  Widget _intro() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            Text.rich(
              const TextSpan(children: [
                TextSpan(text: 'Explore  '),
                TextSpan(text: '•', style: TextStyle(color: Tw.slate400)),
                TextSpan(text: '  Learn  '),
                TextSpan(text: '•', style: TextStyle(color: Tw.slate400)),
                TextSpan(text: '  Imagine'),
              ]),
              textAlign: TextAlign.center,
              style: TextStyle(color: Tw.sky400, fontWeight: FontWeight.w700, fontSize: MediaQuery.sizeOf(context).width >= 760 ? 16 : 14, letterSpacing: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xCCFFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Tw.amber600, width: 2),
                boxShadow: shadowSm,
              ),
              child: const Text('ETHNO-STEAM', style: TextStyle(color: Tw.amber700, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.4)),
            ),
          ],
        ),
      );

  Widget _hero(bool tablet) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Tap(
          scale: 0.97,
          semanticLabel: 'Mulai pindai AR dan VR',
          onTap: () => AppNav.openTab(context, Routes.scan),
          child: AspectRatio(
            aspectRatio: tablet ? 21 / 9 : 4 / 3,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                gradient: const LinearGradient(begin: Alignment(-1, -0.4), end: Alignment(1, 0.4), colors: [Color(0xFF1CAEAA), Color(0xFF239BAF)]),
                boxShadow: const [BoxShadow(color: Color(0x660F766E), blurRadius: 25, offset: Offset(0, 10))],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(_ui('scan-card-content'), fit: BoxFit.cover, excludeFromSemantics: true),
                  const Positioned(right: 25, bottom: 22, child: Opacity(opacity: 0.8, child: Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 26))),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _tip(bool tablet) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Tw.sky100,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: shadowSm,
          ),
          child: Row(
            children: [
              const _PulsingBulb(),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Point your camera at the image or object to explore in AR/VR!',
                  style: TextStyle(fontSize: tablet ? 16 : 14, fontWeight: FontWeight.w700, color: Tw.sky700, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _moduleGrid(bool tablet) {
    final cols = tablet ? 4 : 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: LayoutBuilder(builder: (context, box) {
        final gap = tablet ? 16.0 : 12.0;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final m in _modules)
              Tap(
                semanticLabel: m.label,
                onTap: () {
                  _track(m.label);
                  AppNav.push(context, m.route);
                },
                child: SizedBox(
                  width: w,
                  child: AspectRatio(
                    aspectRatio: 21 / 9,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(tablet ? 24 : 16),
                      child: Image.asset(_ui(m.image), fit: BoxFit.cover, excludeFromSemantics: true),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _carousel(bool tablet) {
    final fraction = tablet ? 0.5 : 1.0;
    final controller = _controllerFor(fraction);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      child: LayoutBuilder(builder: (context, box) {
        final inner = box.maxWidth - 48;
        final cardW = inner * fraction - (tablet ? 16 : 0);
        final h = cardW * 9 / 16 + 16;
        return SizedBox(
          height: h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: PageView.builder(
                  controller: controller,
                  padEnds: false,
                  itemCount: _materials.length,
                  onPageChanged: (i) => setState(() => _material = i),
                  itemBuilder: (context, i) {
                    final m = _materials[i];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(tablet ? 8 : 0, 8, tablet ? 8 : 0, 8),
                      child: Tap(
                        scale: 0.97,
                        semanticLabel: m.label,
                        onTap: () {
                          _track(m.label);
                          AppNav.push(context, m.route);
                        },
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(_ui(m.image), fit: BoxFit.cover, excludeFromSemantics: true),
                              Positioned(
                                left: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: const Color(0xE6FFFFFF), borderRadius: BorderRadius.circular(12), boxShadow: shadowMd),
                                  child: const Icon(Icons.qr_code_scanner_rounded, color: Tw.teal600, size: 24),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(left: 0, child: _arrow(Icons.chevron_left_rounded, 'Materi sebelumnya', _material > 0 ? () => _goMaterial(_material - 1) : null)),
              Positioned(
                right: 0,
                child: _arrow(Icons.chevron_right_rounded, 'Materi berikutnya', _material < _materials.length - 1 ? () => _goMaterial(_material + 1) : null),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _arrow(IconData icon, String label, VoidCallback? onTap) => Tap(
        semanticLabel: label,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: shadowLg),
          child: Icon(icon, size: 24, color: Tw.gray700),
        ),
      );

  Widget _quickRow(bool tablet) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final q in _quickAccess)
              Flexible(
                child: Tap(
                  semanticLabel: q.label,
                  onTap: () => AppNav.push(context, q.route),
                  child: SizedBox(
                    width: 70,
                    child: Column(
                      children: [
                        SizedBox(
                          width: tablet ? 64 : 48,
                          height: tablet ? 64 : 48,
                          child: Image.asset(_ui(q.image), fit: BoxFit.contain, excludeFromSemantics: true),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          q.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: tablet ? 12 : 10.5, fontWeight: FontWeight.w700, color: Tw.slate700, height: 1.15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.showMenu});
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: showMenu
                ? Tap(
                    semanticLabel: 'Buka menu',
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_rounded, size: 30, color: Tw.slate800),
                        SizedBox(height: 2),
                        Text('MENU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: Tw.slate800)),
                      ],
                    ),
                  )
                : null,
          ),
          Expanded(
            child: Column(
              children: [
                const Icon(Icons.auto_awesome_outlined, size: 20, color: Tw.sky400),
                const SizedBox(height: 2),
                Text.rich(
                  const TextSpan(children: [
                    TextSpan(text: 'Nus', style: TextStyle(color: Tw.blue900)),
                    TextSpan(text: 'AR', style: TextStyle(color: Tw.teal600)),
                  ]),
                  semanticsLabel: 'NusAR',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, height: 1, letterSpacing: -0.9),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 56,
            child: Align(
              alignment: Alignment.centerRight,
              child: ListenableBuilder(
                listenable: AppStore.instance,
                builder: (context, _) {
                  final state = AppStore.instance.state;
                  return Tap(
                    semanticLabel: state.isLoggedIn ? 'Profil ${state.active.name}' : 'Profil',
                    onTap: () => AppNav.openTab(context, Routes.profile),
                    child: Container(
                      width: 48,
                      height: 48,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Tw.blue100,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: shadowMd,
                      ),
                      child: Image.asset('assets/images/game/cak.webp', fit: BoxFit.cover, excludeFromSemantics: true),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikon lampu dengan denyut lembut (`animate-pulse`).
class _PulsingBulb extends StatefulWidget {
  const _PulsingBulb();

  @override
  State<_PulsingBulb> createState() => _PulsingBulbState();
}

class _PulsingBulbState extends State<_PulsingBulb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          final o = t < 0.5 ? 1 - t : t;
          return Opacity(opacity: o.clamp(0.5, 1.0), child: child);
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(color: Tw.sky500, shape: BoxShape.circle, boxShadow: shadowMd),
          child: const Icon(Icons.lightbulb_outline_rounded, size: 24, color: Colors.white),
        ),
      );
}
