import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../levels/u1_l1_nelayan_cilik.dart';
import '../levels/u1_l2_lapak_ikan.dart';
import '../levels/u1_l3_batik_semanggi.dart';
import '../levels/u2_l1_pak_pos.dart';
import '../levels/u2_l2_tugu_pahlawan.dart';
import '../levels/u2_l3_hari_pahlawan.dart';
import '../levels/u3_l1_siaga_gempa.dart';
import '../levels/u3_l2_banjir_rob.dart';
import '../levels/u3_l3_detektif_api.dart';
import '../pages/home_page.dart';
import '../pages/hub_page.dart';
import '../pages/info_pages.dart';
import '../pages/pendahuluan_page.dart';
import '../pages/profile_pages.dart';
import '../pages/rangkuman_page.dart';
import '../pages/scan_page.dart';
import '../pages/settings_page.dart';
import '../pages/toc_page.dart';
import '../ui/tw.dart';
import 'nav.dart';

/// Peta rute → halaman. Path-nya sama persis dengan versi web, sehingga QR
/// berisi rute internal (mis. `/stage1/level1`) bisa langsung dibuka.
final Map<String, WidgetBuilder> appRoutes = {
  Routes.home: (_) => const HomePage(),
  Routes.toc: (_) => const TocPage(),
  Routes.profile: (_) => const ProfilePage(),
  Routes.progress: (_) => const ProgressPage(),
  Routes.pendahuluan: (_) => const PendahuluanPage(),
  Routes.rangkuman: (_) => const RangkumanPage(),
  Routes.scan: (_) => const ScanPage(),
  Routes.scanHeritage: (_) => const ScanPage(variant: ScanVariant.heritage),
  Routes.scanAnimals: (_) => const ScanPage(variant: ScanVariant.animals),
  Routes.scanMachines: (_) => const ScanPage(variant: ScanVariant.machines),
  Routes.settings: (_) => const SettingsPage(),
  Routes.forTeachers: (_) => const ForTeachersPage(),
  Routes.quizzes: (_) => const QuizzesPage(),
  Routes.howToUse: (_) => const HowToUsePage(),
  Routes.gallery: (_) => const GalleryPage(),
  Routes.bookmarks: (_) => const BookmarksPage(),
  Routes.hub(1): (_) => const UnitHubPage(unit: 1),
  Routes.hub(2): (_) => const UnitHubPage(unit: 2),
  Routes.hub(3): (_) => const UnitHubPage(unit: 3),
  '/stage1/level1': (_) => const Unit1Level1(),
  '/stage1/level2': (_) => const Unit1Level2(),
  '/stage1/level3': (_) => const Unit1Level3(),
  '/stage2/level1': (_) => const Unit2Level1(),
  '/stage2/level2': (_) => const Unit2Level2(),
  '/stage2/level3': (_) => const Unit2Level3(),
  '/stage3/level1': (_) => const Unit3Level1(),
  '/stage3/level2': (_) => const Unit3Level2(),
  '/stage3/level3': (_) => const Unit3Level3(),
};

/// `/toc/` → `/toc`, `/TOC` → `/toc`.
String normalizeRoute(String? name) {
  var path = (name ?? Routes.home).trim().toLowerCase();
  if (path.isEmpty) return Routes.home;
  final q = path.indexOf(RegExp(r'[?#]'));
  if (q >= 0) path = path.substring(0, q);
  while (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  return path.isEmpty ? Routes.home : path;
}

Route<dynamic> generateRoute(RouteSettings settings) {
  final path = normalizeRoute(settings.name);
  final builder = appRoutes[path];
  final named = RouteSettings(name: builder == null ? settings.name : path, arguments: settings.arguments);
  return MaterialPageRoute<void>(settings: named, builder: builder ?? (_) => const NotFoundPage());
}

final Map<TargetPlatform, ThemeData> _themes = {};

/// Tema aplikasi. Dibuat per platform karena tipografi bawaan dan transisi
/// halaman mengikuti platform (Roboto di Android, San Francisco di Apple).
ThemeData get appTheme => _themes.putIfAbsent(
      defaultTargetPlatform,
      () => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Brand.teal, primary: Brand.teal, surface: Colors.white),
        scaffoldBackgroundColor: Brand.background,
        splashFactory: InkSparkle.splashFactory,
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          // iPhone/iPad: halaman bergeser dari kanan dan bisa ditutup dengan
          // mengusap dari tepi kiri layar, seperti aplikasi iOS lainnya.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          // Mac (mouse/trackpad, tanpa gestur usap): sama seperti Android.
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        }),
        snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),
    );

class NusArApp extends StatelessWidget {
  const NusArApp({super.key, this.initialRoute = Routes.home, this.navigatorKey});

  final String initialRoute;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.white),
        child: MaterialApp(
          title: 'NusAR',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          navigatorKey: navigatorKey,
          initialRoute: initialRoute,
          onGenerateRoute: generateRoute,
          onUnknownRoute: (settings) => MaterialPageRoute<void>(settings: settings, builder: (_) => const NotFoundPage()),
          builder: (context, child) {
            // Batasi skala teks agar tata letak anak-anak tetap rapi, tapi
            // tetap menghormati pengaturan aksesibilitas hingga 1.3x.
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 1, maxScaleFactor: 1.3)),
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      );
}
