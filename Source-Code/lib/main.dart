import 'dart:async';
import 'package:material_ui/material_ui.dart';

import 'screens/auth/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/auth_store.dart';
import 'state/donara_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = DonaraStore();
  final authStore = AuthStore();
  runApp(DonaraApp(store: store, authStore: authStore));
  store.init();
  authStore.init();
}

class DonaraApp extends StatefulWidget {
  final DonaraStore store;
  final AuthStore authStore;
  final bool enableSplashDelay;

  const DonaraApp({
    super.key,
    required this.store,
    required this.authStore,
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
      listenable: Listenable.merge([widget.store, widget.authStore]),
      builder: (context, _) {
        final ready =
            widget.store.isLoaded && widget.authStore.isLoaded && _splashDone;

        Widget activeScreen;
        if (!ready) {
          activeScreen = const SplashScreen(key: ValueKey('splash'));
        } else if (!widget.store.hasSeenWelcome &&
            !widget.authStore.isAuthenticated) {
          activeScreen = WelcomeScreen(
            key: const ValueKey('welcome'),
            onGetStarted: widget.store.markWelcomeSeen,
          );
        } else if (!widget.authStore.isAuthenticated) {
          activeScreen = AuthScreen(
            key: const ValueKey('auth'),
            authStore: widget.authStore,
          );
        } else {
          activeScreen = HomeShell(
            key: const ValueKey('home'),
            store: widget.store,
            authStore: widget.authStore,
          );
        }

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
            child: activeScreen,
          ),
        );
      },
    );
  }
}
