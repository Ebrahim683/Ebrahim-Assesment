// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:ebrahim_assesmnent/app/app.dart';
import 'package:ebrahim_assesmnent/core/constants/app_asset.dart';
import 'package:ebrahim_assesmnent/features/notices/data/repositories/notice_repository_provider.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/repositories/notice_repository.dart';

class MockNoticeRepository implements NoticeRepository {
  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async => [];

  @override
  Future<void> markAsRead(String id) async {}

  @override
  Future<void> markAsUnread(String id) async {}

  @override
  Future<int> markAllAsRead() async => 0;

  @override
  Future<void> resetReadStates() async {}

  @override
  void setFailNextRequest(bool value) {}

  @override
  void triggerNextFailure() {}

  @override
  bool get shouldFailNextRequest => false;
}

void main() {
  setUpAll(() {
    WidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('App builds and shows the Notices title', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        child: ProviderScope(
          overrides: [
            noticeRepositoryProvider.overrideWithValue(MockNoticeRepository()),
          ],
          child: EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('bn')],
            startLocale: const Locale('en'),
            path: AppAsset.translations,
            fallbackLocale: const Locale('en'),
            child: const App(),
          ),
        ),
      ),
    );

    // Wait for the translation assets to load.
    await tester.pumpAndSettle();

    // Verify that the app renders and shows the Notices title.
    expect(find.byType(App), findsOneWidget);
    expect(find.text('Notices'), findsAtLeastNWidgets(1));
  });
}
