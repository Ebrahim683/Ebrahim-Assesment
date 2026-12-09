import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/constants/app_asset.dart';
import 'core/network/api_client.dart';
import 'core/network/api_client_provider.dart';
import 'features/notices/data/datasources/notice_remote_data_source.dart';
import 'features/notices/data/repositories/notice_repository_impl.dart';
import 'features/notices/data/repositories/notice_repository_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  final apiClient = await MockApiClient.create();
  final repository = NoticeRepositoryImpl(
    NoticeRemoteDataSource(apiClient),
    prefs,
  );

  runApp(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(apiClient),
        sharedPreferencesProvider.overrideWithValue(prefs),
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: AppAsset.translations,
        fallbackLocale: const Locale('en'),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => const App(),
        ),
      ),
    ),
  );
}
