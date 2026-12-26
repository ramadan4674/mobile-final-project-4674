import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/language_button.dart';
import 'home_page.dart';
import 'sign_up_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void showMessage(String key) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(key))));
  }

  Future<void> submit({bool google = false}) async {
    final auth = context.read<AuthProvider>();
    if (auth.busy) return;
    if (!google && (email.text.trim().isEmpty || password.text.isEmpty)) {
      showMessage('missing');
      return;
    }
    final success = google
        ? await auth.google()
        : await auth.login(email.text, password.text);
    if (!mounted) return;
    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } else if (auth.error != null) {
      showMessage(auth.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app_name')),
        actions: const [LanguageButton(), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Image.asset(
                'assets/images/logo.png',
                width: 72,
                height: 72,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.tr('welcome_back'),
              style: text.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              context.tr('login_subtitle'),
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            AppTextField(
              controller: email,
              label: context.tr('email'),
              icon: Icons.alternate_email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: password,
              label: context.tr('password'),
              icon: Icons.lock_outline,
              isPassword: true,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () async {
                  final auth = context.read<AuthProvider>();
                  if (email.text.trim().isEmpty) {
                    showMessage('missing');
                    return;
                  }
                  final ok = await auth.reset(email.text);
                  if (mounted) {
                    showMessage(ok ? 'sent' : auth.error ?? 'auth_error');
                  }
                },
                child: Text(context.tr('forgot_password')),
              ),
            ),
            const SizedBox(height: 24),
            if (context.watch<AuthProvider>().busy)
              const Center(child: CircularProgressIndicator())
            else
              AppButton(text: context.tr('login'), onPressed: () => submit()),
            if (!const bool.fromEnvironment('LOCAL_AUTH'))
              OutlinedButton.icon(
                onPressed: () => submit(google: true),
                icon: const Icon(Icons.account_circle_outlined),
                label: Text(context.tr('google')),
              ),
            const SizedBox(height: 20),
            Text(context.tr('no_account'), textAlign: TextAlign.center),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpPage()),
                );
              },
              child: Text(context.tr('signup')),
            ),
            const SizedBox(height: 12),
            if (context.watch<AuthProvider>().auth == null)
              Text(
                context.tr('setup'),
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
