import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../core/store.dart';
import '../game/widgets.dart' show Pressable;
import 'tw.dart';

/// Tombol dengan efek mengecil saat ditekan (`active:scale-95` versi web).
class Tap extends StatelessWidget {
  const Tap({super.key, required this.child, this.onTap, this.semanticLabel, this.scale = 0.96, this.selected});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double scale;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        selected: selected,
        builder: (context, pressed) => AnimatedScale(
          scale: pressed ? scale : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedOpacity(opacity: onTap == null ? 0.5 : 1, duration: const Duration(milliseconds: 150), child: child),
        ),
      );
}

/// Logo teks "NusAR" (biru tua + toska) dengan tanda kecil di atasnya.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 39, this.mark = true});
  final double size;
  final bool mark;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: -size * 0.077, height: 1);
    // Logo diperlakukan seperti gambar: ukurannya tetap walau teks
    // diperbesar lewat pengaturan aksesibilitas.
    final text = Text.rich(
      TextSpan(children: [
        TextSpan(text: 'Nus', style: style.copyWith(color: Brand.navy)),
        TextSpan(text: 'AR', style: style.copyWith(color: Brand.teal)),
      ]),
      semanticsLabel: 'NusAR',
      textScaler: TextScaler.noScaling,
    );
    if (!mark) return text;
    return Padding(
      padding: EdgeInsets.only(top: size * 0.3),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          text,
          Positioned(
            left: 0,
            right: 0,
            top: -size * 0.62,
            child: Align(
              alignment: const Alignment(0, 0),
              child: Transform.rotate(
                angle: math.pi,
                child: ExcludeSemantics(
                  child: Text('⌁', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: size * 0.97, color: const Color(0xFF53A9D0), height: 1)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NavItem {
  const NavItem(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

const List<NavItem> navItems = [
  NavItem('Home', Icons.explore_outlined, Routes.home),
  NavItem('Modules', Icons.menu_book_outlined, Routes.toc),
  NavItem('Scan', Icons.qr_code_scanner_rounded, Routes.scan),
  NavItem('Progress', Icons.bar_chart_rounded, Routes.progress),
  NavItem('Profile', Icons.account_circle_outlined, Routes.profile),
];

/// Navigasi bawah (ponsel & tablet portrait).
class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.active});
  final String active;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 9, 8, math.max(9, bottom)),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEBF0ED))),
        boxShadow: [BoxShadow(color: Color(0x0D20504D), blurRadius: 18, offset: Offset(0, -4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final item in navItems)
            Tap(
              semanticLabel: item.label,
              selected: item.label == active,
              onTap: () => AppNav.openTab(context, item.route),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 24, color: item.label == active ? Brand.teal : const Color(0xFF8B9292), weight: item.label == active ? 700 : 400),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: item.label == active ? Brand.teal : const Color(0xFF8B9292),
                        fontWeight: item.label == active ? FontWeight.w800 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Panel menu samping (sidebar desktop; laci/drawer di ponsel).
class SideMenu extends StatelessWidget {
  const SideMenu({super.key, required this.active, this.inDrawer = false});
  final String active;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 228 + (inDrawer ? 32 : 0),
      decoration: const BoxDecoration(color: Color(0xFFF0FAF7), border: Border(right: BorderSide(color: Color(0xFFE2EFEC)))),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 35, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BrandLogo(size: 31),
                  const Spacer(),
                  if (inDrawer)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: Brand.muted,
                      tooltip: 'Tutup menu',
                    ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 56, 0, 14),
                child: Text('LEARN WITH NUSAR', style: TextStyle(color: Color(0xFF7B9B9C), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
              for (final item in navItems) ...[
                Tap(
                  semanticLabel: item.label,
                  selected: item.label == active,
                  onTap: () {
                    if (inDrawer) Navigator.of(context).pop();
                    AppNav.openTab(context, item.route);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: item.label == active ? const Color(0xFFD9F4ED) : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        Icon(item.icon, size: 20, color: item.label == active ? Brand.teal : const Color(0xFF668286)),
                        const SizedBox(width: 13),
                        Text(
                          item.label,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: item.label == active ? Brand.teal : const Color(0xFF668286)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFD9F4ED), borderRadius: BorderRadius.circular(15)),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome_outlined, size: 20, color: Color(0xFF347C79)),
                    SizedBox(height: 6),
                    Text('Keep exploring!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF347C79))),
                    SizedBox(height: 6),
                    Text('New adventures are waiting.', style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF669390))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Latar krem dengan gradasi hijau samar di kanan atas (`.nusar-shell`).
class ShellBackground extends StatelessWidget {
  const ShellBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Brand.cream,
          gradient: RadialGradient(
            center: Alignment(0.9, -0.7),
            radius: 0.5,
            colors: [Color(0xFFEDF9F3), Color(0xFFEDF9F3), Color(0x00EDF9F3)],
            stops: [0, 0.4, 1],
          ),
        ),
        child: child,
      );
}

/// Kerangka halaman (topbar, menu, bottom-nav) yang sama dengan halaman
/// Profil & Progres versi web.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.titleEm,
    required this.topTitle,
    required this.topSubtitle,
    required this.children,
    this.activeNav = '',
    this.profileActive = false,
  });

  final String eyebrow;
  final String title;
  final String titleEm;
  final String topTitle;
  final String topSubtitle;
  final String activeNav;
  final bool profileActive;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Lebar yang benar-benar bisa dipakai: di ponsel lanskap ada area aman
    // kiri/kanan (poni / Dynamic Island) yang tidak boleh berisi konten.
    final insets = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width - insets.horizontal;
    final desktop = width >= 1100;
    final tablet = width >= 760;
    final hPad = width * 0.05;
    final content = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: _TopBar(
              showMenu: !tablet,
              topTitle: tablet ? topTitle : null,
              topSubtitle: topSubtitle,
              profileActive: profileActive,
              padding: EdgeInsets.fromLTRB(hPad, tablet ? 34 : 24, hPad, 10),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad + insets.left, tablet ? 25 : 18, hPad + insets.right, desktop ? 40 : 32),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntroHeading(eyebrow: eyebrow, title: title, titleEm: titleEm),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: Brand.cream,
      drawer: tablet ? null : Drawer(width: 260, backgroundColor: const Color(0xFFF0FAF7), child: SideMenu(active: activeNav, inDrawer: true)),
      bottomNavigationBar: desktop ? null : BottomNav(active: activeNav),
      body: ShellBackground(
        child: desktop ? Row(children: [SideMenu(active: activeNav), Expanded(child: content)]) : content,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.showMenu, required this.topTitle, required this.topSubtitle, required this.profileActive, required this.padding});
  final bool showMenu;
  final String? topTitle;
  final String topSubtitle;
  final bool profileActive;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (showMenu) ...[
            Tap(
              semanticLabel: 'Buka menu',
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Color(0x171D5151), blurRadius: 18, offset: Offset(0, 5))],
                ),
                child: const Icon(Icons.menu_rounded, color: Brand.teal, size: 24),
              ),
            ),
            const SizedBox(width: 16),
            const BrandLogo(),
          ],
          if (topTitle != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topTitle!, style: const TextStyle(color: Brand.navy, fontSize: 17, fontWeight: FontWeight.w800)),
                Text(topSubtitle, style: const TextStyle(color: Brand.muted, fontSize: 12)),
              ],
            ),
          const Spacer(),
          const SizedBox(width: 8),
          Flexible(child: ProfileButton(active: profileActive)),
        ],
      ),
    );
  }
}

/// Tombol avatar ✦ + nama di kanan atas.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key, this.active = false});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final state = AppStore.instance.state;
        final name = state.isLoggedIn ? state.active.name : 'Masuk';
        return Tap(
          semanticLabel: 'Buka profil',
          onTap: active ? null : () => AppNav.openTab(context, Routes.profile),
          child: Opacity(
            opacity: 1,
            // Layar sangat sempit (mis. iPhone SE 320 pt): cukup avatar,
            // karena avatar + nama + panah butuh minimal 68 pt.
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: constraints.maxWidth < 42 ? constraints.maxWidth : 42,
                    height: constraints.maxWidth < 42 ? constraints.maxWidth : 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF60BFE0),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2F5F9), width: 4),
                    ),
                    child: const FittedBox(child: Text('✦', style: TextStyle(color: Colors.white, fontSize: 18, height: 1))),
                  ),
                  if (constraints.maxWidth >= 80) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, color: MediaQuery.sizeOf(context).width >= 760 ? Brand.ink : Brand.muted),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: Brand.muted),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Judul halaman: eyebrow kecil + judul besar dengan kata kedua berwarna toska.
class IntroHeading extends StatelessWidget {
  const IntroHeading({super.key, required this.eyebrow, required this.title, required this.titleEm});
  final String eyebrow;
  final String title;
  final String titleEm;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = (width * 0.05).clamp(32.0, 54.0);
    return Padding(
      padding: EdgeInsets.only(top: width >= 760 ? 5 : 15, bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow, style: const TextStyle(color: Brand.teal, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$title '),
                TextSpan(text: titleEm, style: const TextStyle(color: Brand.teal)),
              ]),
              style: TextStyle(color: Brand.navy, fontSize: size, fontWeight: FontWeight.w900, height: 1, letterSpacing: -2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu konten dengan gaya yang sama seperti kartu Profil.
class ShellCard extends StatelessWidget {
  const ShellCard({super.key, required this.child, this.padding = const EdgeInsets.all(24), this.margin = const EdgeInsets.only(top: 16), this.radius = 32});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xCCFFFFFF),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Tw.gray100),
          boxShadow: shadowSm,
        ),
        child: child,
      );
}

/// Judul bagian bergaya `.section-title`.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 25, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title,
                    style: const TextStyle(color: Tw.teal600, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              ),
            ),
            if (action != null)
              Tap(
                onTap: onAction,
                semanticLabel: action,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(action!, style: const TextStyle(color: Tw.gray500, fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Tw.gray500),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Tombol penuh (mis. "Mulai Belajar!") bergaya tombol web.
class BlockButton extends StatelessWidget {
  const BlockButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = Tw.blue500,
    this.foreground = Colors.white,
    this.shadowColor = Tw.blue200,
    this.radius = 16,
    this.height = 56,
    this.fontSize = 18,
    this.weight = FontWeight.w900,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final Color? shadowColor;
  final double radius;
  final double height;
  final double fontSize;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        semanticLabel: label,
        scale: 0.98,
        child: Container(
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: shadowColor == null || onTap == null ? null : coloredShadow(shadowColor!),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: foreground), const SizedBox(width: 8)],
              Flexible(child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: foreground, fontSize: fontSize, fontWeight: weight))),
            ],
          ),
        ),
      );
}

/// Bintang 1–3 kecil (kuning bila diraih).
class MiniStars extends StatelessWidget {
  const MiniStars({super.key, required this.value, this.size = 16});
  final int value;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$value dari 3 bintang',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var n = 1; n <= 3; n++)
                Icon(n <= value ? Icons.star_rounded : Icons.star_outline_rounded, size: size + 2, color: n <= value ? Tw.amber400 : Tw.slate300),
            ],
          ),
        ),
      );
}
