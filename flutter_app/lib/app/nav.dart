import 'package:material_ui/material_ui.dart';

import '../core/catalog.dart';

/// Nama rute aplikasi (sama dengan path versi web).
class Routes {
  Routes._();

  static const home = '/';
  static const toc = '/toc';
  static const profile = '/profile';
  static const progress = '/progress';
  static const pendahuluan = '/pendahuluan';
  static const rangkuman = '/rangkuman';
  static const scan = '/scan';
  static const scanHeritage = '/scan-heritage';
  static const scanAnimals = '/scan-animals';
  static const scanMachines = '/scan-machines';
  static const settings = '/settings';
  static const forTeachers = '/for-teachers';
  static const quizzes = '/quizzes';
  static const howToUse = '/how-to-use';
  static const gallery = '/gallery';
  static const bookmarks = '/bookmarks';

  static String hub(int unit) => '/stage$unit';
}

/// Navigasi bersama. Tab utama (bottom nav) tidak menumpuk riwayat: kembali
/// dari tab mana pun mengarah ke Beranda, seperti tombol back versi web.
class AppNav {
  AppNav._();

  static void openTab(BuildContext context, String route) {
    final nav = Navigator.of(context);
    if (route == Routes.home) {
      nav.popUntil((r) => r.isFirst);
      return;
    }
    if (ModalRoute.of(context)?.settings.name == route) return;
    nav.pushNamedAndRemoveUntil(route, (r) => r.isFirst);
  }

  static Future<void> push(BuildContext context, String route) => Navigator.of(context).pushNamed(route);

  /// Kembali ke halaman unit; bila halaman unit tidak ada di tumpukan, buka.
  static void goToHub(BuildContext context, int unit) {
    final hub = Routes.hub(unit);
    final nav = Navigator.of(context);
    var found = false;
    nav.popUntil((route) {
      if (route.settings.name == hub) {
        found = true;
        return true;
      }
      return route.isFirst;
    });
    if (!found) nav.pushNamed(hub);
  }

  /// Ganti level aktif dengan level lain (tombol "Lanjut ke Level N").
  static void replaceWithLevel(BuildContext context, LevelDef level) {
    Navigator.of(context).pushReplacementNamed(level.route);
  }
}
