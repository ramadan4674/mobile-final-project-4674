import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import 'login_page.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/language_button.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              context.tr('preferences'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('settings_subtitle'),
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              child: SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(context.tr('dark_mode')),
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: context.read<SettingsProvider>().changeTheme,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.language),
                        const SizedBox(width: 12),
                        Text(context.tr('language')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(context.tr('language_current')),
                    const SizedBox(height: 8),
                    const LanguageButton(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(context.watch<AuthProvider>().user?.email ?? ''),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: Text(context.tr('logout')),
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                final success = await auth.logout();
                if (!context.mounted) return;
                if (success) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('auth_error'))),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
