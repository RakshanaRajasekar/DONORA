import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'state/donara_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = DonaraStore();
  runApp(DonaraApp(store: store));
  store.init();
}

class DonaraApp extends StatefulWidget {
  final DonaraStore store;
  final bool enableSplashDelay;

  const DonaraApp({
    super.key,
    required this.store,
    this.enableSplashDelay = true,
  });

  @override
  State<DonaraApp> createState() => _DonaraAppState();
}

class _DonaraAppState extends State<DonaraApp> {
  bool _splashDone = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!widget.enableSplashDelay) {
      _splashDone = true;
    } else {
      _timer = Timer(const Duration(milliseconds: 2400), () {
        if (mounted) {
          setState(() => _splashDone = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final ready = widget.store.isLoaded && _splashDone;
        return MaterialApp(
          title: 'Donara',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.store.settings.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            child: ready
                ? HomeShell(key: const ValueKey('home'), store: widget.store)
                : const SplashScreen(key: ValueKey('splash')),
          ),
        );
      },
    );
  }
}
