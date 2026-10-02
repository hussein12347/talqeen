import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../generated/l10n.dart';

class AyahContextMenu {
  static Future<String?> show(
    BuildContext context, {
    required Offset globalPosition,
    required bool isBookmarked,
    required bool hasNote,
  }) async {
    final s = S.of(context);
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

    return showMenu<String>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: RelativeRect.fromLTRB(
        globalPosition.dx,
        globalPosition.dy,
        overlay.size.width - globalPosition.dx,
        overlay.size.height - globalPosition.dy,
      ),
      items: [
        PopupMenuItem(
          value: 'recite',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.mic, color: Colors.green.shade600),
            title: Text(
              s.start_recitation,
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'tafsir',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book),
            title: Text(s.tafsir_and_translation),
          ),
        ),
        PopupMenuItem(
          value: 'tadabour',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(s.tadabour),
          ),
        ),

        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'memorization_session',
          child: BlocBuilder<QuranCubit, QuranState>(
            builder: (context, state) {
              final isSession = context
                  .read<QuranCubit>()
                  .isMemorizationSession;

              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isSession
                      ? Icons.stop_circle_outlined
                      : Icons.record_voice_over_outlined,
                  color: isSession ? Colors.red : null,
                ),
                title: Text(
                  isSession
                      ? s.endMemorizationSession
                      : s.startMemorizationSession,
                ),
              );
            },
          ),
        ),
        const PopupMenuDivider(),
        if (isBookmarked)
          PopupMenuItem(
            value: 'remove_bookmark',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.bookmark_remove,
                color: Colors.redAccent,
              ),
              title: Text(s.remove_bookmark),
            ),
          )
        else
          PopupMenuItem(
            value: 'add_bookmark',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bookmark_add_outlined),
              title: Text(s.add_bookmark),
            ),
          ),
        if (hasNote)
          PopupMenuItem(
            value: 'view_note',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.note_alt_outlined),
              title: Text(s.view_note),
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'play_single',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.play_circle_outline),
            title: Text(s.play_single_verse),
          ),
        ),
        PopupMenuItem(
          value: 'play_to_end',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.playlist_play),
            title: Text(s.play_to_end_of_surah),
          ),
        ),
        PopupMenuItem(
          value: 'play_full',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.library_music),
            title: Text(s.play_full_quran),
          ),
        ),
        PopupMenuItem(
          value: 'play_custom',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.queue_music),
            title: Text(s.play_custom_range),
          ),
        ),
        PopupMenuItem(
          value: 'copy',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.copy),
            title: Text(s.copy_verse),
          ),
        ),
      ],
    );
  }
}
