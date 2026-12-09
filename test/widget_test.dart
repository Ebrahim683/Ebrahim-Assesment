// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:ebrahim_assesmnent/app/app.dart';
import 'package:ebrahim_assesmnent/core/constants/app_asset.dart';

void main() {
  setUpAll(() {
    WidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('App builds and shows the Notices title', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        startLocale: const Locale('en'),
        path: AppAsset.translations,
        fallbackLocale: const Locale('en'),
        child: const App(),
      ),
    );

    // Wait for the translation assets to load.
    await tester.pumpAndSettle();

    // Verify that the app renders and shows the Notices title.
    expect(find.byType(App), findsOneWidget);
    expect(find.text('Notices'), findsAtLeastNWidgets(1));
  });
}
