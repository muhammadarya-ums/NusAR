import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/store.dart';
import 'services/sfx.dart';
import 'services/speech.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Android: gambar di balik bilah status & navigasi (iOS sudah begitu).
  if (defaultTargetPlatform == TargetPlatform.android) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  await AppStore.instance.load(PrefsStorage());
  unawaited(SpeechService.instance.warmUp());
  unawaited(SfxService.instance.preload());
  runApp(const _Lifecycle(child: NusArApp()));
}

/// Simpan progres saat aplikasi ke latar belakang / ditutup, dan hentikan
/// narasi agar tidak terus berbicara di belakang layar.
class _Lifecycle extends StatefulWidget {
  const _Lifecycle({required this.child});
  final Widget child;

  @override
  State<_Lifecycle> createState() => _LifecycleState();
}

class _LifecycleState extends State<_Lifecycle> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached || state == AppLifecycleState.hidden) {
      SpeechService.instance.stop();
      unawaited(AppStore.instance.flush());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
