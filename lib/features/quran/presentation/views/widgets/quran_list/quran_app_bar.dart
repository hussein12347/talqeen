import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../../core/utls/functions/is_arabic.dart';
import '../../../../../../generated/l10n.dart';
class QuranAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedSurah;
  final Color primaryColor;
  final ValueChanged<int?> onSurahChanged;
  final VoidCallback onCustomRangePressed;

  const QuranAppBar({
    super.key,
    required this.selectedSurah,
    required this.primaryColor,
    required this.onSurahChanged,
    required this.onCustomRangePressed,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AppBar(
      title: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedSurah,
          dropdownColor: Theme.of(context).scaffoldBackgroundColor,
          iconEnabledColor: primaryColor,
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
          items: List.generate(114, (index) {
            int surahNum = index + 1;
            return DropdownMenuItem(
              value: surahNum,
              child: Text('${s.surah} ${LanguageHelper.isArabic() ? getSurahNameArabic(surahNum) : getSurahName(surahNum)}'),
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
          onPressed: onCustomRangePressed,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}