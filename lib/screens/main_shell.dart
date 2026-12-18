import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/custom_bottom_navigation.dart';
import 'flashcards_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'quiz_screen.dart';
import 'vocabulary_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  String? _selectedVocabCategory;

  void _openVocabularyCategory(String category) {
    setState(() {
      _selectedVocabCategory = category;
    });
    AppStateScope.of(context).setTabIndex(1);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final currentIndex = appState.currentTabIndex;

    final screens = [
      HomeScreen(
        onSelectCategory: _openVocabularyCategory,
        onContinueLearning: () => appState.setTabIndex(1),
        onOpenFlashcards: () => appState.setTabIndex(2),
        onOpenQuiz: () => appState.setTabIndex(3),
      ),
      VocabularyScreen(initialCategory: _selectedVocabCategory),
      const FlashcardsScreen(),
      const QuizScreen(),
      ProfileScreen(
        onOpenFlashcards: () => appState.setTabIndex(2),
        onOpenQuiz: () => appState.setTabIndex(3),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: currentIndex,
        onTap: (index) {
          appState.tts.stop();
          appState.setTabIndex(index);
        },
      ),
    );
  }
}
