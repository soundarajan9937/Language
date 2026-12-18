import 'package:flutter/material.dart';

class SupportedLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String shortCode;
  final String ttsLocale;
  final Color color;
  final String greetingSample;

  const SupportedLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.shortCode,
    required this.ttsLocale,
    required this.color,
    required this.greetingSample,
  });
}

class SupportedLanguages {
  SupportedLanguages._();

  static const List<SupportedLanguage> all = [
    SupportedLanguage(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      shortCode: 'EN',
      ttsLocale: 'en-US',
      color: Color(0xFF4B9CF5),
      greetingSample: 'Hello!',
    ),
    SupportedLanguage(
      code: 'ta',
      name: 'Tamil',
      nativeName: 'தமிழ்',
      shortCode: 'TA',
      ttsLocale: 'ta-IN',
      color: Color(0xFFFF8066),
      greetingSample: 'வணக்கம்!',
    ),
    SupportedLanguage(
      code: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      shortCode: 'HI',
      ttsLocale: 'hi-IN',
      color: Color(0xFF35B77A),
      greetingSample: 'नमस्ते!',
    ),
    SupportedLanguage(
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
      shortCode: 'FR',
      ttsLocale: 'fr-FR',
      color: Color(0xFF7656E8),
      greetingSample: 'Bonjour !',
    ),
    SupportedLanguage(
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      shortCode: 'ES',
      ttsLocale: 'es-ES',
      color: Color(0xFFF5A623),
      greetingSample: '¡Hola!',
    ),
  ];

  static SupportedLanguage byCode(String code) {
    return all.firstWhere(
      (lang) => lang.code == code,
      orElse: () => all.first,
    );
  }
}
