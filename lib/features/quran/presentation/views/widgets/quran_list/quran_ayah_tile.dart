// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../../../../core/utls/audio_state/audio_state.dart';
// import '../../../../../../core/utls/widgets/app_animations.dart';
// import '../../../../../../generated/l10n.dart';
// import '../../../../data/repos/quran_repo_impl.dart';
// import '../../../../../../core/utls/audio_state/audio_cubit.dart';
// import '../aya_card.dart';

// class QuranAyahTile extends StatelessWidget {
//   final int surahNumber;
//   final int verseNumber;
//   final int pageNumber;
//   final Widget ayahWidget;
//   final bool isHighlighted;
//   final Color highlightColor;
//   final bool isThisAyahSelected;
//   final bool isBookmarked;
//   final bool hasNote;
//   final dynamic existingBookmark;
//   final VoidCallback onTogglePlayerVisibility;
//   final VoidCallback onInfo;
//   final VoidCallback onTadabour;

//   final VoidCallback onBookmark;
//   final VoidCallback? onViewNote;
//   final VoidCallback onCopy;
//   final VoidCallback onTogglePlay;
//   final ValueChanged<String?> onMenuSelected;

//   const QuranAyahTile({
//     super.key,
//     required this.surahNumber,
//     required this.verseNumber,
//     required this.pageNumber,
//     required this.ayahWidget,
//     required this.isHighlighted,
//     required this.highlightColor,
//     required this.isThisAyahSelected,
//     required this.isBookmarked,
//     required this.hasNote,
//     required this.existingBookmark,
//     required this.onTogglePlayerVisibility,
//     required this.onInfo,
//     required this.onTadabour,
//     required this.onBookmark,
//     required this.onViewNote,
//     required this.onCopy,
//     required this.onTogglePlay,
//     required this.onMenuSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final s = S.of(context);

//     return BlocBuilder<AudioCubit, AudioState>(
//       builder: (context, audioState) {
//         final bool isPlaying = audioState.isPlaying;

//         return GestureDetector(
//           onTap: onTogglePlayerVisibility,
//           onLongPressStart: (details) async {
//             final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
//             final value = await showMenu<String>(
//               context: context,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               position: RelativeRect.fromLTRB(
//                 details.globalPosition.dx, details.globalPosition.dy,
//                 overlay.size.width - details.globalPosition.dx,
//                 overlay.size.height - details.globalPosition.dy,
//               ),
//               items: <PopupMenuEntry<String>>[
//                 const PopupMenuItem<String>(
//                   value: 'recite',
//                   child: ListTile(
//                     leading: Icon(Icons.mic, color: Colors.green),
//                     title: Text('بدء التسميع', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 const PopupMenuDivider(),
//                 PopupMenuItem<String>(
//                   value: 'tafsir',
//                   child: ListTile(
//                     leading: const Icon(Icons.menu_book),
//                     title: Text(s.tafsir_and_translation),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 if (isBookmarked)
//                   PopupMenuItem<String>(
//                     value: 'remove_bookmark',
//                     child: ListTile(
//                       leading: const Icon(Icons.bookmark_remove, color: Colors.redAccent),
//                       title: Text(s.remove_bookmark),
//                       contentPadding: EdgeInsets.zero,
//                       visualDensity: VisualDensity.compact,
//                     ),
//                   )
//                 else
//                   PopupMenuItem<String>(
//                     value: 'add_bookmark',
//                     child: ListTile(
//                       leading: const Icon(Icons.bookmark_add_outlined),
//                       title: Text(s.add_bookmark),
//                       contentPadding: EdgeInsets.zero,
//                       visualDensity: VisualDensity.compact,
//                     ),
//                   ),
//                 if (hasNote)
//                   PopupMenuItem<String>(
//                     value: 'view_note',
//                     child: ListTile(
//                       leading: const Icon(Icons.note_alt_outlined),
//                       title: Text(s.view_note),
//                       contentPadding: EdgeInsets.zero,
//                       visualDensity: VisualDensity.compact,
//                     ),
//                   ),
//                 const PopupMenuDivider(),
//                 PopupMenuItem<String>(
//                   value: 'play_single',
//                   child: ListTile(
//                     leading: const Icon(Icons.play_circle_outline),
//                     title: Text(s.play_single_verse),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 PopupMenuItem<String>(
//                   value: 'play_to_end',
//                   child: ListTile(
//                     leading: const Icon(Icons.playlist_play),
//                     title: Text(s.play_to_end_of_surah),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 PopupMenuItem<String>(
//                   value: 'play_full',
//                   child: ListTile(
//                     leading: const Icon(Icons.library_music),
//                     title: Text(s.play_full_quran),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 PopupMenuItem<String>(
//                   value: 'play_custom',
//                   child: ListTile(
//                     leading: const Icon(Icons.queue_music),
//                     title: Text(s.play_custom_range),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//                 PopupMenuItem<String>(
//                   value: 'copy',
//                   child: ListTile(
//                     leading: const Icon(Icons.copy),
//                     title: Text(s.copy_verse),
//                     contentPadding: EdgeInsets.zero,
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ),
//               ],
//             );
//             if (value != null) onMenuSelected(value);
//           },
//           child: AyahCard(
        
//             verseNumber: verseNumber,
//             othmanicText: '',
//             customAyahWidget: ayahWidget,
//             isHighlighted: isHighlighted,
//             englishTranslation: QuranRepoImpl().getEnTranslation(surahNumber: surahNumber, ayahNumber: verseNumber),
//             englishTafsir: QuranRepoImpl().getEnTafsir(surahNumber: surahNumber, ayahNumber: verseNumber),
//             highlightColor: highlightColor,
//             isPlaying: isPlaying,
//             isThisAyahSelected: isThisAyahSelected,
//             isBookmarked: isBookmarked,
//             hasNote: hasNote,
//             onInfo: onInfo,
//             onTadabour: onTadabour,
//             onBookmark: onBookmark,
//             onViewNote: onViewNote,
//             onCopy: onCopy,
//             onTogglePlay: onTogglePlay,
//           ),
//         ).animateDelayOnly(duration: const Duration(milliseconds: 600));
//       },
//     );
//   }
// }