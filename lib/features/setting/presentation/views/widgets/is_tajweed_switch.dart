import 'package:elda3ia_tour/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/l10n.dart';
import 'setting_card.dart';

/// Displays the Tajweed reading preference switch within the settings panel.
///
/// This widget listens to the current Quran state and exposes a toggle for
/// enabling or disabling Tajweed mode while reading.
class IsTajweedMoodSection extends StatelessWidget {
  const IsTajweedMoodSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        final cubit = context.read<QuranCubit>();

        return Column(
          children: [
            SettingCard(
              context: context,
              title: s.reading_seating,
              child: ListTile(
                leading: Icon(
                  Icons.color_lens_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(s.enable_tajweed),
                trailing: Switch.adaptive(
                  value: cubit.isReadingTajweed,
                  onChanged: (v) => cubit.toggleReadingTajweed(v),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
