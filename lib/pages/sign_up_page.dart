import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/language_button.dart';
import 'home_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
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
    if (fullName.text.trim().isEmpty) {
      showMessage('missing');
      return;
    }
    if (password.text != confirmPassword.text) {
      showMessage('mismatch');
      return;
    }
    final success = await auth.register(
      fullName.text,
      email.text,
      password.text,
    );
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
              context.tr('create_account'),
              style: text.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              context.tr('signup_subtitle'),
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            AppTextField(
              controller: fullName,
              label: context.tr('full_name'),
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            AppTextField(
              controller: confirmPassword,
              label: context.tr('confirm_password'),
              icon: Icons.lock_outline,
              isPassword: true,
            ),
            const SizedBox(height: 24),
            if (context.watch<AuthProvider>().busy)
              const Center(child: CircularProgressIndicator())
            else
              AppButton(
                text: context.tr('create_account'),
                onPressed: () => submit(),
              ),
            const SizedBox(height: 20),
            Text(context.tr('have_account'), textAlign: TextAlign.center),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(context.tr('login')),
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
