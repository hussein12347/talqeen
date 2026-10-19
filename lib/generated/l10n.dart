// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Choose Primary Color`
  String get choose_primary_color {
    return Intl.message(
      'Choose Primary Color',
      name: 'choose_primary_color',
      desc: '',
      args: [],
    );
  }

  /// `App Color`
  String get app_color {
    return Intl.message(
      'App Color',
      name: 'app_color',
      desc: '',
      args: [],
    );
  }

  /// `App Language`
  String get app_language {
    return Intl.message(
      'App Language',
      name: 'app_language',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message(
      'Language',
      name: 'language',
      desc: '',
      args: [],
    );
  }

  /// `Dark Mode`
  String get dark_mode {
    return Intl.message(
      'Dark Mode',
      name: 'dark_mode',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get appearance {
    return Intl.message(
      'Appearance',
      name: 'appearance',
      desc: '',
      args: [],
    );
  }

  /// `Font Scale`
  String get font_scale {
    return Intl.message(
      'Font Scale',
      name: 'font_scale',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message(
      'Settings',
      name: 'settings',
      desc: '',
      args: [],
    );
  }

  /// `Quran`
  String get quran {
    return Intl.message(
      'Quran',
      name: 'quran',
      desc: '',
      args: [],
    );
  }

  /// `Last Read`
  String get lastRead {
    return Intl.message(
      'Last Read',
      name: 'lastRead',
      desc: '',
      args: [],
    );
  }

  /// `Page`
  String get page {
    return Intl.message(
      'Page',
      name: 'page',
      desc: '',
      args: [],
    );
  }

  /// `Surah`
  String get surah {
    return Intl.message(
      'Surah',
      name: 'surah',
      desc: '',
      args: [],
    );
  }

  /// `Juz`
  String get juz {
    return Intl.message(
      'Juz',
      name: 'juz',
      desc: '',
      args: [],
    );
  }

  /// `Verses`
  String get numberOfVerses {
    return Intl.message(
      'Verses',
      name: 'numberOfVerses',
      desc: '',
      args: [],
    );
  }

  /// `Hizb`
  String get hizb {
    return Intl.message(
      'Hizb',
      name: 'hizb',
      desc: '',
      args: [],
    );
  }

  /// `Play Recitation`
  String get play {
    return Intl.message(
      'Play Recitation',
      name: 'play',
      desc: '',
      args: [],
    );
  }

  /// `Copy Verse`
  String get copy {
    return Intl.message(
      'Copy Verse',
      name: 'copy',
      desc: '',
      args: [],
    );
  }

  /// `Verse`
  String get verse {
    return Intl.message(
      'Verse',
      name: 'verse',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get copiedToClipboard {
    return Intl.message(
      'Copied to clipboard',
      name: 'copiedToClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Repeat Verse`
  String get repeat_verse {
    return Intl.message(
      'Repeat Verse',
      name: 'repeat_verse',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get stop {
    return Intl.message(
      'Stop',
      name: 'stop',
      desc: '',
      args: [],
    );
  }

  /// `Disable Repeat`
  String get disable_repeat {
    return Intl.message(
      'Disable Repeat',
      name: 'disable_repeat',
      desc: '',
      args: [],
    );
  }

  /// `Search by page or surah`
  String get search_by_page_or_surah {
    return Intl.message(
      'Search by page or surah',
      name: 'search_by_page_or_surah',
      desc: '',
      args: [],
    );
  }

  /// `No results found`
  String get no_results_found {
    return Intl.message(
      'No results found',
      name: 'no_results_found',
      desc: '',
      args: [],
    );
  }

  /// `Starts from surah`
  String get starts_from_surah {
    return Intl.message(
      'Starts from surah',
      name: 'starts_from_surah',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get theme {
    return Intl.message(
      'Theme',
      name: 'theme',
      desc: '',
      args: [],
    );
  }

  /// `Quran Display Mode`
  String get quran_display_mode {
    return Intl.message(
      'Quran Display Mode',
      name: 'quran_display_mode',
      desc: '',
      args: [],
    );
  }

  /// `Mushaf Display Mode(page by page)`
  String get mushaf_display_mode {
    return Intl.message(
      'Mushaf Display Mode(page by page)',
      name: 'mushaf_display_mode',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get search {
    return Intl.message(
      'Search',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  /// `List display mode`
  String get List_display_mode {
    return Intl.message(
      'List display mode',
      name: 'List_display_mode',
      desc: '',
      args: [],
    );
  }

  /// `Search in Quran`
  String get searchInQuran {
    return Intl.message(
      'Search in Quran',
      name: 'searchInQuran',
      desc: '',
      args: [],
    );
  }

  /// `Search for a word or Ayah (e.g., Al-Rahman)...`
  String get searchHintText {
    return Intl.message(
      'Search for a word or Ayah (e.g., Al-Rahman)...',
      name: 'searchHintText',
      desc: '',
      args: [],
    );
  }

  /// `Type a word to search in the verses of the Holy Quran`
  String get searchEmptyText {
    return Intl.message(
      'Type a word to search in the verses of the Holy Quran',
      name: 'searchEmptyText',
      desc: '',
      args: [],
    );
  }

  /// `No results found for`
  String get noResultsFor {
    return Intl.message(
      'No results found for',
      name: 'noResultsFor',
      desc: '',
      args: [],
    );
  }

  /// `Found`
  String get foundResults {
    return Intl.message(
      'Found',
      name: 'foundResults',
      desc: '',
      args: [],
    );
  }

  /// `results`
  String get resultsCount {
    return Intl.message(
      'results',
      name: 'resultsCount',
      desc: '',
      args: [],
    );
  }

  /// `Go to Ayah`
  String get goToAyah {
    return Intl.message(
      'Go to Ayah',
      name: 'goToAyah',
      desc: '',
      args: [],
    );
  }

  /// `Downloads Manager`
  String get downloads_manager {
    return Intl.message(
      'Downloads Manager',
      name: 'downloads_manager',
      desc: '',
      args: [],
    );
  }

  /// `Search for reciter...`
  String get search_reciter {
    return Intl.message(
      'Search for reciter...',
      name: 'search_reciter',
      desc: '',
      args: [],
    );
  }

  /// `No reciter found with this name`
  String get no_reciter_found {
    return Intl.message(
      'No reciter found with this name',
      name: 'no_reciter_found',
      desc: '',
      args: [],
    );
  }

  /// `Batch Download`
  String get batch_download {
    return Intl.message(
      'Batch Download',
      name: 'batch_download',
      desc: '',
      args: [],
    );
  }

  /// `Select the range of Surahs you want to download at once`
  String get batch_download_desc {
    return Intl.message(
      'Select the range of Surahs you want to download at once',
      name: 'batch_download_desc',
      desc: '',
      args: [],
    );
  }

  /// `From Surah`
  String get from_surah {
    return Intl.message(
      'From Surah',
      name: 'from_surah',
      desc: '',
      args: [],
    );
  }

  /// `To Surah`
  String get to_surah {
    return Intl.message(
      'To Surah',
      name: 'to_surah',
      desc: '',
      args: [],
    );
  }

  /// `Start Download`
  String get start_download {
    return Intl.message(
      'Start Download',
      name: 'start_download',
      desc: '',
      args: [],
    );
  }

  /// `Multi Download`
  String get multi_download {
    return Intl.message(
      'Multi Download',
      name: 'multi_download',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded successfully`
  String get download_success {
    return Intl.message(
      'Downloaded successfully',
      name: 'download_success',
      desc: '',
      args: [],
    );
  }

  /// `Verses`
  String get verses {
    return Intl.message(
      'Verses',
      name: 'verses',
      desc: '',
      args: [],
    );
  }

  /// `Ayah`
  String get ayah {
    return Intl.message(
      'Ayah',
      name: 'ayah',
      desc: '',
      args: [],
    );
  }

  /// `Revelation`
  String get revelation {
    return Intl.message(
      'Revelation',
      name: 'revelation',
      desc: '',
      args: [],
    );
  }

  /// `Meccan`
  String get revelation_makki {
    return Intl.message(
      'Meccan',
      name: 'revelation_makki',
      desc: '',
      args: [],
    );
  }

  /// `Medinan`
  String get revelation_madani {
    return Intl.message(
      'Medinan',
      name: 'revelation_madani',
      desc: '',
      args: [],
    );
  }

  /// `Quarter`
  String get quarter {
    return Intl.message(
      'Quarter',
      name: 'quarter',
      desc: '',
      args: [],
    );
  }

  /// `Tafsir Al-Muyassar`
  String get tafsir_moyser {
    return Intl.message(
      'Tafsir Al-Muyassar',
      name: 'tafsir_moyser',
      desc: '',
      args: [],
    );
  }

  /// `Mokhtasar Tafsir (English)`
  String get tafsir_english {
    return Intl.message(
      'Mokhtasar Tafsir (English)',
      name: 'tafsir_english',
      desc: '',
      args: [],
    );
  }

  /// `English Translation`
  String get english_translation {
    return Intl.message(
      'English Translation',
      name: 'english_translation',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get copied_to_clipboard {
    return Intl.message(
      'Copied to clipboard',
      name: 'copied_to_clipboard',
      desc: '',
      args: [],
    );
  }

  /// `Verse bookmarked successfully`
  String get bookmark_saved {
    return Intl.message(
      'Verse bookmarked successfully',
      name: 'bookmark_saved',
      desc: '',
      args: [],
    );
  }

  /// `Verse Info`
  String get ayah_info {
    return Intl.message(
      'Verse Info',
      name: 'ayah_info',
      desc: '',
      args: [],
    );
  }

  /// `Save Bookmark`
  String get save_bookmark {
    return Intl.message(
      'Save Bookmark',
      name: 'save_bookmark',
      desc: '',
      args: [],
    );
  }

  /// `Copy Verse`
  String get copy_ayah {
    return Intl.message(
      'Copy Verse',
      name: 'copy_ayah',
      desc: '',
      args: [],
    );
  }

  /// `Pause`
  String get pause {
    return Intl.message(
      'Pause',
      name: 'pause',
      desc: '',
      args: [],
    );
  }

  /// `Play this verse only`
  String get play_single_verse {
    return Intl.message(
      'Play this verse only',
      name: 'play_single_verse',
      desc: '',
      args: [],
    );
  }

  /// `Play to end of Surah`
  String get play_to_end_of_surah {
    return Intl.message(
      'Play to end of Surah',
      name: 'play_to_end_of_surah',
      desc: '',
      args: [],
    );
  }

  /// `Play full Quran`
  String get play_full_quran {
    return Intl.message(
      'Play full Quran',
      name: 'play_full_quran',
      desc: '',
      args: [],
    );
  }

  /// `Copy Verse`
  String get copy_verse {
    return Intl.message(
      'Copy Verse',
      name: 'copy_verse',
      desc: '',
      args: [],
    );
  }

  /// `Tafsir & Translation`
  String get tafsir_and_translation {
    return Intl.message(
      'Tafsir & Translation',
      name: 'tafsir_and_translation',
      desc: '',
      args: [],
    );
  }

  /// `Play custom range`
  String get play_custom_range {
    return Intl.message(
      'Play custom range',
      name: 'play_custom_range',
      desc: '',
      args: [],
    );
  }

  /// `From (Start):`
  String get from_start {
    return Intl.message(
      'From (Start):',
      name: 'from_start',
      desc: '',
      args: [],
    );
  }

  /// `To (End):`
  String get to_end {
    return Intl.message(
      'To (End):',
      name: 'to_end',
      desc: '',
      args: [],
    );
  }

  /// `Start Recitation`
  String get start_recitation {
    return Intl.message(
      'Start Recitation',
      name: 'start_recitation',
      desc: '',
      args: [],
    );
  }

  /// `Save as Bookmark`
  String get save_bookmark_title {
    return Intl.message(
      'Save as Bookmark',
      name: 'save_bookmark_title',
      desc: '',
      args: [],
    );
  }

  /// `Add a note (Optional)`
  String get add_note_optional {
    return Intl.message(
      'Add a note (Optional)',
      name: 'add_note_optional',
      desc: '',
      args: [],
    );
  }

  /// `Choose bookmark color:`
  String get choose_bookmark_color {
    return Intl.message(
      'Choose bookmark color:',
      name: 'choose_bookmark_color',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark saved successfully!`
  String get bookmark_saved_successfully {
    return Intl.message(
      'Bookmark saved successfully!',
      name: 'bookmark_saved_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Save Bookmark`
  String get save_bookmark_button {
    return Intl.message(
      'Save Bookmark',
      name: 'save_bookmark_button',
      desc: '',
      args: [],
    );
  }

  /// `Bookmarks`
  String get bookmarks {
    return Intl.message(
      'Bookmarks',
      name: 'bookmarks',
      desc: '',
      args: [],
    );
  }

  /// `No saved bookmarks found`
  String get no_bookmarks {
    return Intl.message(
      'No saved bookmarks found',
      name: 'no_bookmarks',
      desc: '',
      args: [],
    );
  }

  /// `No data available`
  String get noData {
    return Intl.message(
      'No data available',
      name: 'noData',
      desc: '',
      args: [],
    );
  }

  /// `Delete Bookmark`
  String get delete_bookmark {
    return Intl.message(
      'Delete Bookmark',
      name: 'delete_bookmark',
      desc: '',
      args: [],
    );
  }

  /// `Remove Bookmark`
  String get remove_bookmark {
    return Intl.message(
      'Remove Bookmark',
      name: 'remove_bookmark',
      desc: '',
      args: [],
    );
  }

  /// `Save Bookmark`
  String get add_bookmark {
    return Intl.message(
      'Save Bookmark',
      name: 'add_bookmark',
      desc: '',
      args: [],
    );
  }

  /// `View Note`
  String get view_note {
    return Intl.message(
      'View Note',
      name: 'view_note',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark removed successfully`
  String get bookmark_removed {
    return Intl.message(
      'Bookmark removed successfully',
      name: 'bookmark_removed',
      desc: '',
      args: [],
    );
  }

  /// `Your Note`
  String get your_note {
    return Intl.message(
      'Your Note',
      name: 'your_note',
      desc: '',
      args: [],
    );
  }

  /// `Go to Page`
  String get goToPage {
    return Intl.message(
      'Go to Page',
      name: 'goToPage',
      desc: '',
      args: [],
    );
  }

  /// `Enter page number`
  String get enterPageNumber {
    return Intl.message(
      'Enter page number',
      name: 'enterPageNumber',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid page (1-604)`
  String get invalidPage {
    return Intl.message(
      'Please enter a valid page (1-604)',
      name: 'invalidPage',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message(
      'Confirm',
      name: 'confirm',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message(
      'Close',
      name: 'close',
      desc: '',
      args: [],
    );
  }

  /// `Talqeen`
  String get app_name {
    return Intl.message(
      'Talqeen',
      name: 'app_name',
      desc: '',
      args: [],
    );
  }

  /// `Mastered Recitation.. Lasting Memorization`
  String get tagline {
    return Intl.message(
      'Mastered Recitation.. Lasting Memorization',
      name: 'tagline',
      desc: '',
      args: [],
    );
  }

  /// `Preparing fonts...`
  String get preparing_fonts {
    return Intl.message(
      'Preparing fonts...',
      name: 'preparing_fonts',
      desc: '',
      args: [],
    );
  }

  /// `Version `
  String get version {
    return Intl.message(
      'Version ',
      name: 'version',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Search...`
  String get recitationSearchTitle {
    return Intl.message(
      'Recitation Search...',
      name: 'recitationSearchTitle',
      desc: '',
      args: [],
    );
  }

  /// `Recite a verse from the Quran for a quick search`
  String get recitationSearchDescription {
    return Intl.message(
      'Recite a verse from the Quran for a quick search',
      name: 'recitationSearchDescription',
      desc: '',
      args: [],
    );
  }

  /// `Listening...`
  String get listening {
    return Intl.message(
      'Listening...',
      name: 'listening',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Mode`
  String get recitation_mode {
    return Intl.message(
      'Recitation Mode',
      name: 'recitation_mode',
      desc: '',
      args: [],
    );
  }

  /// `Stop Recitation`
  String get stop_recitation {
    return Intl.message(
      'Stop Recitation',
      name: 'stop_recitation',
      desc: '',
      args: [],
    );
  }

  /// `Hide Words`
  String get hide_words {
    return Intl.message(
      'Hide Words',
      name: 'hide_words',
      desc: '',
      args: [],
    );
  }

  /// `Show Words`
  String get show_words {
    return Intl.message(
      'Show Words',
      name: 'show_words',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed Enabled`
  String get tajweed_enabled {
    return Intl.message(
      'Tajweed Enabled',
      name: 'tajweed_enabled',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed Disabled`
  String get tajweed_disabled {
    return Intl.message(
      'Tajweed Disabled',
      name: 'tajweed_disabled',
      desc: '',
      args: [],
    );
  }

  /// `1 Error`
  String get error_singular {
    return Intl.message(
      '1 Error',
      name: 'error_singular',
      desc: '',
      args: [],
    );
  }

  /// `Errors`
  String get errors_plural {
    return Intl.message(
      'Errors',
      name: 'errors_plural',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed Rule`
  String get tajweed_rule {
    return Intl.message(
      'Tajweed Rule',
      name: 'tajweed_rule',
      desc: '',
      args: [],
    );
  }

  /// `Hold the sound longer`
  String get held_too_short {
    return Intl.message(
      'Hold the sound longer',
      name: 'held_too_short',
      desc: '',
      args: [],
    );
  }

  /// `Sound held too long`
  String get held_too_long {
    return Intl.message(
      'Sound held too long',
      name: 'held_too_long',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed rule not applied correctly`
  String get tajweed_error_desc {
    return Intl.message(
      'Tajweed rule not applied correctly',
      name: 'tajweed_error_desc',
      desc: '',
      args: [],
    );
  }

  /// `Vowel Mark Error`
  String get tashkeel_error {
    return Intl.message(
      'Vowel Mark Error',
      name: 'tashkeel_error',
      desc: '',
      args: [],
    );
  }

  /// `Pronounced vowel differs from correct one`
  String get tashkeel_error_desc {
    return Intl.message(
      'Pronounced vowel differs from correct one',
      name: 'tashkeel_error_desc',
      desc: '',
      args: [],
    );
  }

  /// `Extra Letter Added`
  String get extra_letter_added {
    return Intl.message(
      'Extra Letter Added',
      name: 'extra_letter_added',
      desc: '',
      args: [],
    );
  }

  /// `Pronunciation Error`
  String get pronunciation_error {
    return Intl.message(
      'Pronunciation Error',
      name: 'pronunciation_error',
      desc: '',
      args: [],
    );
  }

  /// `This letter was skipped`
  String get letter_skipped_desc {
    return Intl.message(
      'This letter was skipped',
      name: 'letter_skipped_desc',
      desc: '',
      args: [],
    );
  }

  /// `An extra letter was added`
  String get extra_letter_desc {
    return Intl.message(
      'An extra letter was added',
      name: 'extra_letter_desc',
      desc: '',
      args: [],
    );
  }

  /// `A different letter was pronounced`
  String get different_letter_desc {
    return Intl.message(
      'A different letter was pronounced',
      name: 'different_letter_desc',
      desc: '',
      args: [],
    );
  }

  /// `Skipped`
  String get action_skipped {
    return Intl.message(
      'Skipped',
      name: 'action_skipped',
      desc: '',
      args: [],
    );
  }

  /// `Added`
  String get action_added {
    return Intl.message(
      'Added',
      name: 'action_added',
      desc: '',
      args: [],
    );
  }

  /// `Changed`
  String get action_changed {
    return Intl.message(
      'Changed',
      name: 'action_changed',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get duration {
    return Intl.message(
      'Duration',
      name: 'duration',
      desc: '',
      args: [],
    );
  }

  /// `Hold sound longer ↑`
  String get hold_longer {
    return Intl.message(
      'Hold sound longer ↑',
      name: 'hold_longer',
      desc: '',
      args: [],
    );
  }

  /// `Sound too long ↓`
  String get sound_too_long {
    return Intl.message(
      'Sound too long ↓',
      name: 'sound_too_long',
      desc: '',
      args: [],
    );
  }

  /// `Correct`
  String get correct_pronunciation {
    return Intl.message(
      'Correct',
      name: 'correct_pronunciation',
      desc: '',
      args: [],
    );
  }

  /// `Yours`
  String get your_pronunciation {
    return Intl.message(
      'Yours',
      name: 'your_pronunciation',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Setup`
  String get recitation_setup {
    return Intl.message(
      'Recitation Setup',
      name: 'recitation_setup',
      desc: '',
      args: [],
    );
  }

  /// `From Ayah:`
  String get from_ayah {
    return Intl.message(
      'From Ayah:',
      name: 'from_ayah',
      desc: '',
      args: [],
    );
  }

  /// `To Ayah:`
  String get to_ayah {
    return Intl.message(
      'To Ayah:',
      name: 'to_ayah',
      desc: '',
      args: [],
    );
  }

  /// `to`
  String get to_ayah_snack {
    return Intl.message(
      'to',
      name: 'to_ayah_snack',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message(
      'Start',
      name: 'start',
      desc: '',
      args: [],
    );
  }

  /// `Started recitation from Ayah`
  String get recitation_started_from {
    return Intl.message(
      'Started recitation from Ayah',
      name: 'recitation_started_from',
      desc: '',
      args: [],
    );
  }

  /// `Restarted from Ayah`
  String get restarted_from_ayah {
    return Intl.message(
      'Restarted from Ayah',
      name: 'restarted_from_ayah',
      desc: '',
      args: [],
    );
  }

  /// `Recitation target completed`
  String get recitation_target_completed {
    return Intl.message(
      'Recitation target completed',
      name: 'recitation_target_completed',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred during Quran voice search`
  String get recitationSearchError {
    return Intl.message(
      'An error occurred during Quran voice search',
      name: 'recitationSearchError',
      desc: '',
      args: [],
    );
  }

  /// `Strictness:`
  String get strictness_level {
    return Intl.message(
      'Strictness:',
      name: 'strictness_level',
      desc: '',
      args: [],
    );
  }

  /// `Easy`
  String get easy {
    return Intl.message(
      'Easy',
      name: 'easy',
      desc: '',
      args: [],
    );
  }

  /// `Normal`
  String get normal {
    return Intl.message(
      'Normal',
      name: 'normal',
      desc: '',
      args: [],
    );
  }

  /// `Strict`
  String get strict {
    return Intl.message(
      'Strict',
      name: 'strict',
      desc: '',
      args: [],
    );
  }

  /// `Recitation completed, praise be to Allah`
  String get recitation_completed {
    return Intl.message(
      'Recitation completed, praise be to Allah',
      name: 'recitation_completed',
      desc: '',
      args: [],
    );
  }

  /// `Strictness`
  String get strictness {
    return Intl.message(
      'Strictness',
      name: 'strictness',
      desc: '',
      args: [],
    );
  }

  /// `Easy`
  String get strictness_easy {
    return Intl.message(
      'Easy',
      name: 'strictness_easy',
      desc: '',
      args: [],
    );
  }

  /// `Normal`
  String get strictness_normal {
    return Intl.message(
      'Normal',
      name: 'strictness_normal',
      desc: '',
      args: [],
    );
  }

  /// `Strict`
  String get strictness_strict {
    return Intl.message(
      'Strict',
      name: 'strictness_strict',
      desc: '',
      args: [],
    );
  }

  /// `Enable Tajweed`
  String get enable_tajweed {
    return Intl.message(
      'Enable Tajweed',
      name: 'enable_tajweed',
      desc: '',
      args: [],
    );
  }

  /// `Errors`
  String get errors {
    return Intl.message(
      'Errors',
      name: 'errors',
      desc: '',
      args: [],
    );
  }

  /// `No saved errors`
  String get no_errors {
    return Intl.message(
      'No saved errors',
      name: 'no_errors',
      desc: '',
      args: [],
    );
  }

  /// `Delete error`
  String get delete_error {
    return Intl.message(
      'Delete error',
      name: 'delete_error',
      desc: '',
      args: [],
    );
  }

  /// `View saved errors`
  String get view_saved_errors {
    return Intl.message(
      'View saved errors',
      name: 'view_saved_errors',
      desc: '',
      args: [],
    );
  }

  /// `Error saved successfully`
  String get error_saved_successfully {
    return Intl.message(
      'Error saved successfully',
      name: 'error_saved_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Save error`
  String get save_error {
    return Intl.message(
      'Save error',
      name: 'save_error',
      desc: '',
      args: [],
    );
  }

  /// `Word`
  String get word {
    return Intl.message(
      'Word',
      name: 'word',
      desc: '',
      args: [],
    );
  }

  /// `Reading Seating`
  String get reading_seating {
    return Intl.message(
      'Reading Seating',
      name: 'reading_seating',
      desc: '',
      args: [],
    );
  }

  /// `Play audio`
  String get play_audio {
    return Intl.message(
      'Play audio',
      name: 'play_audio',
      desc: '',
      args: [],
    );
  }

  /// `Error deleted successfully`
  String get error_deleted_successfully {
    return Intl.message(
      'Error deleted successfully',
      name: 'error_deleted_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Error updated successfully`
  String get error_updated_successfully {
    return Intl.message(
      'Error updated successfully',
      name: 'error_updated_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Update error`
  String get update_error {
    return Intl.message(
      'Update error',
      name: 'update_error',
      desc: '',
      args: [],
    );
  }

  /// `Stop audio`
  String get stop_audio {
    return Intl.message(
      'Stop audio',
      name: 'stop_audio',
      desc: '',
      args: [],
    );
  }

  /// `Auto-show correction dialog`
  String get auto_show_error_dialog {
    return Intl.message(
      'Auto-show correction dialog',
      name: 'auto_show_error_dialog',
      desc: '',
      args: [],
    );
  }

  /// `Listen to correct pronunciation`
  String get listen_to_correct_pronunciation {
    return Intl.message(
      'Listen to correct pronunciation',
      name: 'listen_to_correct_pronunciation',
      desc: '',
      args: [],
    );
  }

  /// `Listening... Pronounce the word to correct it`
  String get waiting_for_correction {
    return Intl.message(
      'Listening... Pronounce the word to correct it',
      name: 'waiting_for_correction',
      desc: '',
      args: [],
    );
  }

  /// `Skipped Word`
  String get skipped_word {
    return Intl.message(
      'Skipped Word',
      name: 'skipped_word',
      desc: '',
      args: [],
    );
  }

  /// `back`
  String get back {
    return Intl.message(
      'back',
      name: 'back',
      desc: '',
      args: [],
    );
  }

  /// `You skipped this word during recitation. Listen and try pronouncing it again to correct it.`
  String get skipped_word_desc {
    return Intl.message(
      'You skipped this word during recitation. Listen and try pronouncing it again to correct it.',
      name: 'skipped_word_desc',
      desc: '',
      args: [],
    );
  }

  /// `Word Not Recognized`
  String get word_not_recognized {
    return Intl.message(
      'Word Not Recognized',
      name: 'word_not_recognized',
      desc: '',
      args: [],
    );
  }

  /// `The word was not captured clearly, you might have skipped it while reading.`
  String get word_not_recognized_desc {
    return Intl.message(
      'The word was not captured clearly, you might have skipped it while reading.',
      name: 'word_not_recognized_desc',
      desc: '',
      args: [],
    );
  }

  /// `No data found`
  String get noDataFound {
    return Intl.message(
      'No data found',
      name: 'noDataFound',
      desc: '',
      args: [],
    );
  }

  /// `Reflections`
  String get stops {
    return Intl.message(
      'Reflections',
      name: 'stops',
      desc: '',
      args: [],
    );
  }

  /// `Guidance`
  String get guidance {
    return Intl.message(
      'Guidance',
      name: 'guidance',
      desc: '',
      args: [],
    );
  }

  /// `Deeds`
  String get works {
    return Intl.message(
      'Deeds',
      name: 'works',
      desc: '',
      args: [],
    );
  }

  /// `Meanings`
  String get meanings {
    return Intl.message(
      'Meanings',
      name: 'meanings',
      desc: '',
      args: [],
    );
  }

  /// `Tadabour`
  String get tadabour {
    return Intl.message(
      'Tadabour',
      name: 'tadabour',
      desc: '',
      args: [],
    );
  }

  /// `Check your internet connection`
  String get check_your_internet_connection {
    return Intl.message(
      'Check your internet connection',
      name: 'check_your_internet_connection',
      desc: '',
      args: [],
    );
  }

  /// `No Tadabour data found for this Ayah`
  String get noTadabourData {
    return Intl.message(
      'No Tadabour data found for this Ayah',
      name: 'noTadabourData',
      desc: '',
      args: [],
    );
  }

  /// `Show tadabour for the selected ayah only`
  String get showSelectedAyahTadabour {
    return Intl.message(
      'Show tadabour for the selected ayah only',
      name: 'showSelectedAyahTadabour',
      desc: '',
      args: [],
    );
  }

  /// `Show tadabour for the entire page`
  String get showFullPageTadabour {
    return Intl.message(
      'Show tadabour for the entire page',
      name: 'showFullPageTadabour',
      desc: '',
      args: [],
    );
  }

  /// `Verse repeat count`
  String get verse_repeat_count {
    return Intl.message(
      'Verse repeat count',
      name: 'verse_repeat_count',
      desc: '',
      args: [],
    );
  }

  /// `Range repeat count`
  String get range_repeat_count {
    return Intl.message(
      'Range repeat count',
      name: 'range_repeat_count',
      desc: '',
      args: [],
    );
  }

  /// `Verse gap`
  String get verse_gap {
    return Intl.message(
      'Verse gap',
      name: 'verse_gap',
      desc: '',
      args: [],
    );
  }

  /// `Seconds`
  String get seconds {
    return Intl.message(
      'Seconds',
      name: 'seconds',
      desc: '',
      args: [],
    );
  }

  /// `Playback Options`
  String get playback_options {
    return Intl.message(
      'Playback Options',
      name: 'playback_options',
      desc: '',
      args: [],
    );
  }

  /// `Sleep Timer`
  String get sleep_timer {
    return Intl.message(
      'Sleep Timer',
      name: 'sleep_timer',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get off {
    return Intl.message(
      'Off',
      name: 'off',
      desc: '',
      args: [],
    );
  }

  /// `min`
  String get minutes {
    return Intl.message(
      'min',
      name: 'minutes',
      desc: '',
      args: [],
    );
  }

  /// `Start Memorization Session`
  String get startMemorizationSession {
    return Intl.message(
      'Start Memorization Session',
      name: 'startMemorizationSession',
      desc: '',
      args: [],
    );
  }

  /// `End Recitation Session`
  String get endMemorizationSession {
    return Intl.message(
      'End Recitation Session',
      name: 'endMemorizationSession',
      desc: '',
      args: [],
    );
  }

  /// `Share Recitation Session`
  String get shareMemorizationSession {
    return Intl.message(
      'Share Recitation Session',
      name: 'shareMemorizationSession',
      desc: '',
      args: [],
    );
  }

  /// `Save Recitation Session`
  String get saveMemorizationSession {
    return Intl.message(
      'Save Recitation Session',
      name: 'saveMemorizationSession',
      desc: '',
      args: [],
    );
  }

  /// `Manual Error`
  String get manual_error {
    return Intl.message(
      'Manual Error',
      name: 'manual_error',
      desc: '',
      args: [],
    );
  }

  /// `A note was added to this word`
  String get manual_error_added {
    return Intl.message(
      'A note was added to this word',
      name: 'manual_error_added',
      desc: '',
      args: [],
    );
  }

  /// `Cursor`
  String get cursor_tool {
    return Intl.message(
      'Cursor',
      name: 'cursor_tool',
      desc: '',
      args: [],
    );
  }

  /// `Clear All`
  String get delete_tool {
    return Intl.message(
      'Clear All',
      name: 'delete_tool',
      desc: '',
      args: [],
    );
  }

  /// `Eraser`
  String get eraser_tool {
    return Intl.message(
      'Eraser',
      name: 'eraser_tool',
      desc: '',
      args: [],
    );
  }

  /// `Pan Tool`
  String get hand_pointer_tool {
    return Intl.message(
      'Pan Tool',
      name: 'hand_pointer_tool',
      desc: '',
      args: [],
    );
  }

  /// `Pen`
  String get penTool {
    return Intl.message(
      'Pen',
      name: 'penTool',
      desc: '',
      args: [],
    );
  }

  /// `Highlighter`
  String get highlighter_tool {
    return Intl.message(
      'Highlighter',
      name: 'highlighter_tool',
      desc: '',
      args: [],
    );
  }

  /// `Choose Color`
  String get choose_color {
    return Intl.message(
      'Choose Color',
      name: 'choose_color',
      desc: '',
      args: [],
    );
  }

  /// `done`
  String get done {
    return Intl.message(
      'done',
      name: 'done',
      desc: '',
      args: [],
    );
  }

  /// `Recording voice note`
  String get recording_voice_note {
    return Intl.message(
      'Recording voice note',
      name: 'recording_voice_note',
      desc: '',
      args: [],
    );
  }

  /// `Voice recording`
  String get audio_recording {
    return Intl.message(
      'Voice recording',
      name: 'audio_recording',
      desc: '',
      args: [],
    );
  }

  /// `Add voice recording`
  String get add_audio_recording {
    return Intl.message(
      'Add voice recording',
      name: 'add_audio_recording',
      desc: '',
      args: [],
    );
  }

  /// `Share Lesson`
  String get share_lesson_title {
    return Intl.message(
      'Share Lesson',
      name: 'share_lesson_title',
      desc: '',
      args: [],
    );
  }

  /// `Create a file containing the lesson notes and voice recordings to send to the student.`
  String get share_lesson_description {
    return Intl.message(
      'Create a file containing the lesson notes and voice recordings to send to the student.',
      name: 'share_lesson_description',
      desc: '',
      args: [],
    );
  }

  /// `Lesson title`
  String get lesson_title_label {
    return Intl.message(
      'Lesson title',
      name: 'lesson_title_label',
      desc: '',
      args: [],
    );
  }

  /// `Example: Surah An-Nur Lesson`
  String get lesson_title_hint {
    return Intl.message(
      'Example: Surah An-Nur Lesson',
      name: 'lesson_title_hint',
      desc: '',
      args: [],
    );
  }

  /// `The lesson notes and voice recordings will be included in the lesson file.`
  String get share_lesson_info {
    return Intl.message(
      'The lesson notes and voice recordings will be included in the lesson file.',
      name: 'share_lesson_info',
      desc: '',
      args: [],
    );
  }

  /// `Create File`
  String get create_lesson_file {
    return Intl.message(
      'Create File',
      name: 'create_lesson_file',
      desc: '',
      args: [],
    );
  }

  /// `Save location`
  String get lesson_save_location {
    return Intl.message(
      'Save location',
      name: 'lesson_save_location',
      desc: '',
      args: [],
    );
  }

  /// `App default folder`
  String get default_save_location {
    return Intl.message(
      'App default folder',
      name: 'default_save_location',
      desc: '',
      args: [],
    );
  }

  /// `Create & Share`
  String get create_and_share {
    return Intl.message(
      'Create & Share',
      name: 'create_and_share',
      desc: '',
      args: [],
    );
  }

  /// `Enter the lesson title first`
  String get enter_lesson_title {
    return Intl.message(
      'Enter the lesson title first',
      name: 'enter_lesson_title',
      desc: '',
      args: [],
    );
  }

  /// `Failed to create the lesson file`
  String get lesson_file_creation_failed {
    return Intl.message(
      'Failed to create the lesson file',
      name: 'lesson_file_creation_failed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save the lesson file to the selected location`
  String get lesson_file_save_failed {
    return Intl.message(
      'Failed to save the lesson file to the selected location',
      name: 'lesson_file_save_failed',
      desc: '',
      args: [],
    );
  }

  /// `Import Lesson`
  String get import_lesson_title {
    return Intl.message(
      'Import Lesson',
      name: 'import_lesson_title',
      desc: '',
      args: [],
    );
  }

  /// `Select a Talqeen lesson file to import the notes and recordings associated with it.`
  String get import_lesson_description {
    return Intl.message(
      'Select a Talqeen lesson file to import the notes and recordings associated with it.',
      name: 'import_lesson_description',
      desc: '',
      args: [],
    );
  }

  /// `Lesson File`
  String get lesson_file_label {
    return Intl.message(
      'Lesson File',
      name: 'lesson_file_label',
      desc: '',
      args: [],
    );
  }

  /// `No file selected`
  String get no_lesson_file_selected {
    return Intl.message(
      'No file selected',
      name: 'no_lesson_file_selected',
      desc: '',
      args: [],
    );
  }

  /// `Select the lesson file first`
  String get select_lesson_file {
    return Intl.message(
      'Select the lesson file first',
      name: 'select_lesson_file',
      desc: '',
      args: [],
    );
  }

  /// `Import Lesson`
  String get import_lesson {
    return Intl.message(
      'Import Lesson',
      name: 'import_lesson',
      desc: '',
      args: [],
    );
  }

  /// `The file must have the .talqeen extension and be created from the Talqeen app.`
  String get import_lesson_info {
    return Intl.message(
      'The file must have the .talqeen extension and be created from the Talqeen app.',
      name: 'import_lesson_info',
      desc: '',
      args: [],
    );
  }

  /// `Invalid lesson file.`
  String get lesson_file_invalid {
    return Intl.message(
      'Invalid lesson file.',
      name: 'lesson_file_invalid',
      desc: '',
      args: [],
    );
  }

  /// `Failed to select the lesson file.`
  String get lesson_file_selection_failed {
    return Intl.message(
      'Failed to select the lesson file.',
      name: 'lesson_file_selection_failed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to import lesson, please check the file.`
  String get lesson_import_failed {
    return Intl.message(
      'Failed to import lesson, please check the file.',
      name: 'lesson_import_failed',
      desc: '',
      args: [],
    );
  }

  /// `Lesson imported successfully.`
  String get lesson_import_success {
    return Intl.message(
      'Lesson imported successfully.',
      name: 'lesson_import_success',
      desc: '',
      args: [],
    );
  }

  /// `Save to device`
  String get save_to_device {
    return Intl.message(
      'Save to device',
      name: 'save_to_device',
      desc: '',
      args: [],
    );
  }

  /// `Share`
  String get share_now {
    return Intl.message(
      'Share',
      name: 'share_now',
      desc: '',
      args: [],
    );
  }

  /// `Lesson saved successfully`
  String get lesson_saved_successfully {
    return Intl.message(
      'Lesson saved successfully',
      name: 'lesson_saved_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Save cancelled`
  String get lesson_save_cancelled {
    return Intl.message(
      'Save cancelled',
      name: 'lesson_save_cancelled',
      desc: '',
      args: [],
    );
  }

  /// `Importing lesson...`
  String get importing_lesson {
    return Intl.message(
      'Importing lesson...',
      name: 'importing_lesson',
      desc: '',
      args: [],
    );
  }

  /// `Choose lesson file`
  String get choose_lesson_file {
    return Intl.message(
      'Choose lesson file',
      name: 'choose_lesson_file',
      desc: '',
      args: [],
    );
  }

  /// `Lesson imported successfully`
  String get lesson_imported_successfully {
    return Intl.message(
      'Lesson imported successfully',
      name: 'lesson_imported_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Smooth mode`
  String get smooth_mode {
    return Intl.message(
      'Smooth mode',
      name: 'smooth_mode',
      desc: '',
      args: [],
    );
  }

  /// `Loads the page lazily.`
  String get enable_smooth_mode {
    return Intl.message(
      'Loads the page lazily.',
      name: 'enable_smooth_mode',
      desc: '',
      args: [],
    );
  }

  /// `Error Recording`
  String get error_recording {
    return Intl.message(
      'Error Recording',
      name: 'error_recording',
      desc: '',
      args: [],
    );
  }

  /// `Play Recording`
  String get play_recording {
    return Intl.message(
      'Play Recording',
      name: 'play_recording',
      desc: '',
      args: [],
    );
  }

  /// `Failed to play the recording`
  String get recording_playback_failed {
    return Intl.message(
      'Failed to play the recording',
      name: 'recording_playback_failed',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
