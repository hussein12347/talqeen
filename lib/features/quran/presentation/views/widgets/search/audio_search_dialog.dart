import 'package:elda3ia_tour/core/utls/functions/show_message.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../const/constant.dart';
import '../../../manger/quran/quran_cubit.dart';
import '../../../../../../generated/l10n.dart';

class AudioSearchDialog extends StatefulWidget {
  const AudioSearchDialog({super.key});

  @override
  State<AudioSearchDialog> createState() => _AudioSearchDialogState();
}

class _AudioSearchDialogState extends State<AudioSearchDialog> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuranCubit>().searchQuranByVoice();
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return BlocConsumer<QuranCubit, QuranState>(
      listener: (context, state) {
        if (state is AudioSearchDone) {
          final match = state.match;

          Navigator.of(context).pop();

          context.push(
            kQuranPageViewRoute,
            extra: {
              "surahNumber": match?.surah,
              "verseNumber": match?.ayah,
            },
          );
        }

        if (state is AudioSearchError) {
          Navigator.of(context).pop();

          SnackbarHelper.showError(S.of(context).recitationSearchError);
        }
      },
      builder: (context, state) {
        final cubit = context.read<QuranCubit>();

        return PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            if (didPop) {
              cubit.stopAudioSearch();
            }
          },
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CupertinoIcons.mic_fill,
                    size: 48,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  S.of(context).recitationSearchTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.of(context).recitationSearchDescription,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () async {
                      await cubit.stopAudioSearch();

                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      S.of(context).cancel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}