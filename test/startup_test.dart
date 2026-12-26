import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:midterm_mobile_app/main.dart';
import 'package:midterm_mobile_app/pages/splash_page.dart';
import 'package:midterm_mobile_app/widgets/language_button.dart';

void main() {
  testWidgets('Startup and language switch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(localizedApp(null));
    await tester.pumpAndSettle();
    expect(find.byType(SplashPage), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    expect(find.text('تخطّي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
