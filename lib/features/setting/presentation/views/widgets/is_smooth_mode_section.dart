import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/l10n.dart';
import 'setting_card.dart';

class IsSmoothModeSection extends StatelessWidget {
  const IsSmoothModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        final cubit = context.read<QuranCubit>();

        return SettingCard(
          context: context,
          title: s.reading_seating,
          child: ListTile(
            leading: Icon(
              Icons.animation_rounded,
              color: theme.colorScheme.primary,
            ),
            title: Text(s.enable_smooth_mode),
            trailing: Switch.adaptive(
              value: cubit.isSmooth,
              onChanged: (v) => cubit.toggleIsSmooth(v),
            ),
          ),
        );
      },
    );
  }
}