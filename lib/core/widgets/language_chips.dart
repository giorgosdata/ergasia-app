import 'package:flutter/material.dart';

class LanguageChips extends StatelessWidget {
  final List<String> languages;

  const LanguageChips({super.key, required this.languages});

  String flagForLang(String l) {
    switch (l) {
      case 'Greek':
        return '🇬🇷';
      case 'English':
        return '🇬🇧';
      case 'Albanian':
        return '🇦🇱';
      case 'Arabic':
        return '🇸🇦';
      case 'Bulgarian':
        return '🇧🇬';
      case 'French':
        return '🇫🇷';
      case 'German':
        return '🇩🇪';
      case 'Italian':
        return '🇮🇹';
      case 'Romanian':
        return '🇷🇴';
      case 'Russian':
        return '🇷🇺';
      case 'Spanish':
        return '🇪🇸';
      case 'Turkish':
        return '🇹🇷';
      case 'Ukrainian':
        return '🇺🇦';
      case 'Syrian Arabic':
        return '🇸🇾';
      case 'Persian':
        return '🇮🇷';
      case 'Urdu':
        return '🇵🇰';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (languages.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: languages.take(5).map((l) {
        return Chip(label: Text('${flagForLang(l)} $l'));
      }).toList(),
    );
  }
}
