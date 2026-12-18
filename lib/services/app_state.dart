import 'package:flutter/material.dart';

import 'progress_service.dart';
import 'quiz_service.dart';
import 'settings_service.dart';
import 'tts_service.dart';
import 'vocabulary_service.dart';

class AppState extends ChangeNotifier {
  final SettingsService settings;
  final VocabularyService vocabulary;
  final ProgressService progress;
  final QuizService quiz;
  final TtsService tts;

  bool _initialized = false;
  int _currentTabIndex = 0;

  AppState({
    SettingsService? settings,
    VocabularyService? vocabulary,
    ProgressService? progress,
    QuizService? quiz,
    TtsService? tts,
  })  : settings = settings ?? SettingsService(),
        vocabulary = vocabulary ?? VocabularyService(),
        progress = progress ?? ProgressService(),
        quiz = quiz ?? QuizService(),
        tts = tts ?? TtsService() {
    this.settings.addListener(notifyListeners);
    this.progress.addListener(notifyListeners);
    this.tts.addListener(notifyListeners);
  }

  bool get isInitialized => _initialized;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await settings.load();
    } catch (_) {}
    await vocabulary.loadAll();
    try {
      await progress.load();
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    settings.removeListener(notifyListeners);
    progress.removeListener(notifyListeners);
    tts.removeListener(notifyListeners);
    settings.dispose();
    progress.dispose();
    tts.dispose();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}
