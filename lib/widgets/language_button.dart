import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return TextButton.icon(
      onPressed: () => settings.switchLanguage(context),
      icon: const Icon(Icons.language),
      label: Text(
        settings.language.languageCode == 'ar' ? 'English' : 'العربية',
      ),
    );
  }
}
