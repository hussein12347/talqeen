// lib/features/bookmarks/presentation/views/bookmarks_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../generated/l10n.dart';
import '../../../../const/constant.dart';
import '../../../../core/utls/functions/is_arabic.dart';
import '../../../quran/presentation/manger/quran/quran_cubit.dart';

/// Displays the user's saved Quran bookmarks and tracked verse errors.
///
/// The view organizes content into two tabs: bookmarked verses and reported
/// errors, allowing users to navigate back to the exact verse and manage stored
/// entries.
class BookmarksView extends StatefulWidget {
  const BookmarksView({super.key});

  @override
  State<BookmarksView> createState() => _BookmarksViewState();
}

/// State for [BookmarksView].
///
/// Loads all persisted bookmarks and error markers on initialization so the UI
/// reflects the latest saved data without additional user action.
class _BookmarksViewState extends State<BookmarksView> {
  @override
  void initState() {
    super.initState();
    context.read<QuranCubit>().fetchBookmarks();
    context.read<QuranCubit>().fetchErrorBookmarks();
  }

  /// Builds the bookmark dashboard with a two-tab layout.
  ///
  /// Tab 1 lists saved ayah bookmarks, and Tab 2 lists user-reported Quran
  /// errors. Each item supports navigation to the corresponding page and removal
  /// from storage.
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.bookmarks),
          centerTitle: true,
          bottom: TabBar(
            labelColor: primaryColor,
            unselectedLabelColor: Colors.grey,
            indicatorColor: primaryColor,
            tabs: [
              Tab(text: s.bookmarks),
              Tab(text: s.errors),
            ],
          ),
        ),
        body: BlocBuilder<QuranCubit, QuranState>(
          builder: (context, state) {
            final bookmarks = context.read<QuranCubit>().bookmarks;
            final errorBookmarks = context.read<QuranCubit>().errorBookmarks;

            return TabBarView(
              children: [
                // ----------------- تاب الملاحظات -----------------
                bookmarks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bookmark_border,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.no_bookmarks,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: bookmarks.length + 1,
                        itemBuilder: (context, index) {
                          if (index >= bookmarks.length) {
                            return const SizedBox(
                              height: kBottomNavigationBarHeight + 27,
                            );
                          }
                          final bookmark = bookmarks[index];
                          final int pageNum = getPageNumber(
                            bookmark.surahNumber,
                            bookmark.verseNumber,
                          );
                          final Color bookmarkColor = Color(
                            bookmark.colorValue,
                          );
                          final String ayahText = getVerse(
                            bookmark.surahNumber,
                            bookmark.verseNumber,
                          ).replaceAll('\n', ' ');

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: bookmarkColor.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                context.push(
                                  kQuranPageViewRoute,
                                  extra: {
                                    "surahNumber": bookmark.surahNumber,
                                    "pageNumber": pageNum,
                                    "verseNumber": bookmark.verseNumber,
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: bookmarkColor
                                                  .withValues(alpha: 0.15),
                                              child: Icon(
                                                Icons.bookmark,
                                                color: bookmarkColor,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "${s.surah} ${LanguageHelper.isArabic() ? getSurahNameArabic(bookmark.surahNumber) : getSurahName(bookmark.surahNumber)}",
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "${s.ayah} ${bookmark.verseNumber} • ${s.page} $pageNum",
                                                  style: TextStyle(
                                                    color: Colors.grey.shade600,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                          ),
                                          tooltip: s.delete_bookmark,
                                          onPressed: () {
                                            if (bookmark.id != null) {
                                              
                                              context
                                                  .read<QuranCubit>()
                                                  .deleteBookmark(bookmark.id!);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.04,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: primaryColor.withValues(
                                            alpha: 0.1,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        ayahText,
                                        textAlign: TextAlign.right,
                                        textDirection: TextDirection.rtl,
                                        style: TextStyle(
                                          fontFamily: 'hafs',
                                          fontSize: 20,
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                          height: 1.7,
                                        ),
                                      ),
                                    ),
                                    if (bookmark.note != null &&
                                        bookmark.note!.trim().isNotEmpty) ...[
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: Divider(),
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.note_alt_outlined,
                                            size: 18,
                                            color: Colors.blueAccent,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              bookmark.note!,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                errorBookmarks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.report_gmailerrorred,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.no_errors,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: errorBookmarks.length + 1,
                        itemBuilder: (context, index) {
                          if (index >= errorBookmarks.length) {
                            return const SizedBox(
                              height: kBottomNavigationBarHeight + 27,
                            );
                          }
                          final errorData = errorBookmarks[index];
                          final int pageNum = getPageNumber(
                            errorData.surahNumber,
                            errorData.verseNumber,
                          );

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Colors.redAccent.withValues(alpha: 0.3),
                                width: 1.5,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                context.push(
                                  kQuranPageViewRoute,
                                  extra: {
                                    "surahNumber": errorData.surahNumber,
                                    "pageNumber": pageNum,
                                    "verseNumber": errorData.verseNumber,
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: Colors.redAccent
                                                  .withValues(alpha: 0.15),
                                              child: const Icon(
                                                Icons.report_gmailerrorred,
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "${s.surah} ${LanguageHelper.isArabic() ? getSurahNameArabic(errorData.surahNumber) : getSurahName(errorData.surahNumber)}",
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "${s.ayah} ${errorData.verseNumber} • ${s.page} $pageNum",
                                                  style: TextStyle(
                                                    color: Colors.grey.shade600,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                          ),
                                          tooltip: s.delete_error,
                                          onPressed: () {
                                            if (errorData.id != null) {
                                              context
                                                  .read<QuranCubit>()
                                                  .deleteErrorBookmark(
                                                    errorData.id!,
                                                  );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withValues(
                                          alpha: 0.08,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            "${s.word}: ",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              errorData.wordText.replaceAll(
                                                '۩',
                                                '',
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'hafs',
                                                fontSize: 24,
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}
