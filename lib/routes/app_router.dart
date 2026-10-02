import 'package:talqeen/features/home/presentation/views/home.dart';
import 'package:talqeen/features/quran/presentation/views/import_lesson_page.dart';
import 'package:talqeen/features/quran/presentation/views/tadabour_view.dart';
import 'package:talqeen/features/setting/presentation/views/setting_view.dart';
import 'package:talqeen/features/splash_screen/presentation/views/splash_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../const/constant.dart';
import '../features/downloads_mangment/presentation/views/download_screen.dart';
import '../features/home/presentation/views/bookmarks_view.dart';
import '../features/nav_bar/presentation/views/nav_bar.dart';
import '../features/quran/presentation/manger/quran/quran_cubit.dart';
import '../features/quran/presentation/views/quran_list_view.dart';
import '../features/quran/presentation/views/quran_search_view.dart';
import '../features/quran/presentation/views/quran_view.dart';

abstract class AppRouter {
  static final router = GoRouter(
    initialLocation: kSplashRoute,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: kFavoriteRoute,
                builder: (context, state) => BookmarksView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: kHomeRoute,
                builder: (context, state) => HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: kSettingsRoute,
                builder: (context, state) => SettingsView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: kSearchRoute,
        builder: (context, state) => const QuranSearchView(),
      ),
      GoRoute(
        path: kSplashRoute,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: kQuranPageViewRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;

          final isMushafMode = context.read<QuranCubit>().isMushafMode;

          if (isMushafMode) {
            return QuranView(
              surahNumber: extra['surahNumber']!,
              pageNumber: extra['pageNumber'],
              verseNumber: extra['verseNumber'],
            );
          } else {
            return QuranListView(
              surahNumber: extra['surahNumber']!,
              pageNumber: extra['pageNumber'],
              verseNumber: extra['verseNumber'],
            );
          }
        },
      ),
      GoRoute(
        path: kDownloadsRoute,
        builder: (context, state) => RecitersDownloadScreen(),
      ),
      GoRoute(
        path: kTadabourRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final int pageNumber = extra?['pageNumber'] as int? ?? 1;
          final int surahNumber = extra?['surahNumber'] as int? ?? 1;
          final int ayaNumber = extra?['ayaNumber'] as int? ?? 1;

          return TadabourView(
            pageNumber: pageNumber,
            surahNumber: surahNumber,
            ayaNumber: ayaNumber,
          );
        },
      ),
      GoRoute(
        path: kImportLessonRoute,
        builder: (context, state) {
          // ✅ استقبل الملف من أي شكل من الأشكال التالية:
          //    1) extra = Map<String, dynamic>{'filePath': '...'}  (من main.dart)
          //    2) extra = String مباشرة
          //    3) query parameter ?file=...
          String? filePath;

          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            filePath = extra['filePath'] as String?;
          } else if (extra is String) {
            filePath = extra;
          }

          filePath ??= state.uri.queryParameters['file'];

          return ImportLessonPage(
            initialFilePath: filePath,
          );
        },
      ),
    ],

    // ✅ لو حصل "Page Not Found" لأي سبب، هيظهرلك المسار الفعلي
    // عشان تسهل التشخيص. شيله بعد ما تتأكد إن كل حاجة تمام.
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Page not found',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(kHomeRoute),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}