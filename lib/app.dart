import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';

class LanguageLearningApp extends StatefulWidget {
  final AppState? appState;
  final Widget? homeOverride;

  const LanguageLearningApp({
    super.key,
    this.appState,
    this.homeOverride,
  });

  @override
  State<LanguageLearningApp> createState() => _LanguageLearningAppState();
}

class _LanguageLearningAppState extends State<LanguageLearningApp> {
  late final AppState _appState;
  late final bool _ownsAppState;

  @override
  void initState() {
    super.initState();
    _ownsAppState = widget.appState == null;
    _appState = widget.appState ?? AppState();
  }

  @override
  void dispose() {
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        child: widget.homeOverride ?? const SplashScreen(),
        builder: (context, homeChild) {
          return MaterialApp(
            title: 'LANGUAGE LEARNING APP',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _appState.settings.current.flutterThemeMode,
            home: homeChild,
          );
        },
      ),
    );
  }
}
