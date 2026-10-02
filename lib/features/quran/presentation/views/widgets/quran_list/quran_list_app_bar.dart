import 'package:talqeen/core/utls/functions/is_arabic.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranListAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedSurah;
  final ValueChanged<int?> onSurahChanged;
  final VoidCallback onCustomRangeTap;

  const QuranListAppBar({
    super.key,
    required this.selectedSurah,
    required this.onSurahChanged,
    required this.onCustomRangeTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return AppBar(
      title: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedSurah,
          dropdownColor: Theme.of(context).scaffoldBackgroundColor,
          iconEnabledColor: primary,
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          items: List.generate(114, (i) {
            final n = i + 1;
            return DropdownMenuItem(
              value: n,
              child: Text(
                '${s.surah} ${LanguageHelper.isArabic() ? getSurahNameArabic(n) : getSurahName(n)}',
              ),
            );
          }),
          onChanged: onSurahChanged,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.queue_music),
          tooltip: s.play_custom_range,
          onPressed: onCustomRangeTap,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
