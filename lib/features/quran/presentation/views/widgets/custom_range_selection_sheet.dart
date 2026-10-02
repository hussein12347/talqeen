import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../../../core/utls/functions/is_arabic.dart';
import '../../../../../generated/l10n.dart';

class CustomRangeSelectionSheet extends StatefulWidget {
  final int initialSurah;
  final int initialVerse;

  const CustomRangeSelectionSheet({
    super.key,
    required this.initialSurah,
    required this.initialVerse,
  });

  @override
  State<CustomRangeSelectionSheet> createState() =>
      _CustomRangeSelectionSheetState();
}

class _CustomRangeSelectionSheetState extends State<CustomRangeSelectionSheet> {
  late int startSurah;
  late int startVerse;
  late int endSurah;
  late int endVerse;

  int verseRepeat = 1;
  int rangeRepeat = 1;
  int gapSeconds = 0;
  
  /// Timer state controlled by user input
  int timerMinutes = 0;
  late TextEditingController _timerController;

  @override
  void initState() {
    super.initState();
    startSurah = widget.initialSurah;
    startVerse = widget.initialVerse;
    endSurah = widget.initialSurah;
    endVerse = widget.initialVerse;

    _timerController = TextEditingController(
      text: timerMinutes > 0 ? timerMinutes.toString() : '',
    );
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        // Ensures the sheet moves up when the keyboard opens for the Timer input
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            
            Text(
              s.play_custom_range,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 20),

            // --- Start Point Selection ---
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(s.from_start, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildSurahDropdown(
                    context: context,
                    value: startSurah,
                    minSurah: 1,
                    onChanged: (val) {
                      setState(() {
                        startSurah = val!;
                        startVerse = 1;
                        if (endSurah < startSurah) {
                          endSurah = startSurah;
                          endVerse = 1;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: _buildVerseDropdown(
                    context: context,
                    surah: startSurah,
                    value: startVerse,
                    minVerse: 1,
                    onChanged: (val) {
                      setState(() {
                        startVerse = val!;
                        if (startSurah == endSurah && endVerse < startVerse) {
                          endVerse = startVerse;
                        }
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // --- End Point Selection ---
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(s.to_end, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildSurahDropdown(
                    context: context,
                    value: endSurah,
                    minSurah: startSurah,
                    onChanged: (val) {
                      setState(() {
                        endSurah = val!;
                        if (endSurah == startSurah && endVerse < startVerse) {
                          endVerse = startVerse;
                        } else if (endVerse > getVerseCount(endSurah)) {
                          endVerse = getVerseCount(endSurah);
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: _buildVerseDropdown(
                    context: context,
                    surah: endSurah,
                    value: endVerse,
                    minVerse: startSurah == endSurah ? startVerse : 1,
                    onChanged: (val) {
                      setState(() => endVerse = val!);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- Advanced Playback Options ---
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                s.playback_options,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            
            // Row 1: Repeats
            Row(
              children: [
                Expanded(
                  child: _buildOptionDropdown(
                    context: context,
                    label: s.verse_repeat_count,
                    value: verseRepeat,
                    options: [1, 2, 3, 4, 5, 10, 20],
                    onChanged: (val) => setState(() => verseRepeat = val!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildOptionDropdown(
                    context: context,
                    label: s.range_repeat_count,
                    value: rangeRepeat,
                    options: [1, 2, 3, 4, 5, 10, 20],
                    onChanged: (val) => setState(() => rangeRepeat = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Row 2: Gap & Custom Sleep Timer
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildOptionDropdown(
                    context: context,
                    label: s.verse_gap,
                    value: gapSeconds,
                    options: [0, 1, 2, 3, 4, 5, 10],
                    onChanged: (val) => setState(() => gapSeconds = val!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTimerInput(context),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --- Execution Button ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    'startSurah': startSurah,
                    'startVerse': startVerse,
                    'endSurah': endSurah,
                    'endVerse': endVerse,
                    'verseRepeat': verseRepeat,
                    'rangeRepeat': rangeRepeat,
                    'gapSeconds': gapSeconds,
                    'timerMinutes': timerMinutes,
                  });
                },
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                label: Text(
                  s.start_recitation,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to build compact dropdowns for Surah selection
  Widget _buildSurahDropdown({
    required BuildContext context,
    required int value,
    required int minSurah,
    required void Function(int?) onChanged,
  }) {
    final theme = Theme.of(context);
    List<DropdownMenuItem<int>> items = [];
    for (int i = minSurah; i <= 114; i++) {
      items.add(DropdownMenuItem(
        value: i,
        child: Text(
          LanguageHelper.isArabic() ? getSurahNameArabic(i) : getSurahName(i),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
      ));
    }
    return DropdownButtonFormField<int>(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10),
      ),
      isExpanded: true,
      initialValue: value,
      items: items,
      dropdownColor: theme.cardColor,
      onChanged: onChanged,
    );
  }

  /// Helper to build compact dropdowns for Verse selection
  Widget _buildVerseDropdown({
    required BuildContext context,
    required int surah,
    required int value,
    required int minVerse,
    required void Function(int?) onChanged,
  }) {
    final s = S.of(context);
    final theme = Theme.of(context);
    int maxVerses = getVerseCount(surah);
    List<DropdownMenuItem<int>> items = [];
    
    for (int i = minVerse; i <= maxVerses; i++) {
      items.add(DropdownMenuItem(
        value: i,
        child: Text("${s.ayah} $i", style: const TextStyle(fontSize: 14)),
      ));
    }
    
    int safeValue = (value >= minVerse && value <= maxVerses) ? value : minVerse;

    return DropdownButtonFormField<int>(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10),
      ),
      isExpanded: true,
      initialValue: safeValue,
      items: items,
      dropdownColor: theme.cardColor,
      onChanged: onChanged,
    );
  }

  /// Helper for compact dropdowns (Repeats and Gaps)
  Widget _buildOptionDropdown({
    required BuildContext context,
    required String label,
    required int value,
    required List<int> options,
    required void Function(int?) onChanged,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 48,
          child: DropdownButtonFormField<int>(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10),
            ),
            initialValue: value,
            items: options.map((e) => DropdownMenuItem(value: e, child: Text("$e"))).toList(),
            dropdownColor: theme.cardColor,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  /// Custom TextField for Timer to match dropdown styling
  Widget _buildTimerInput(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.sleep_timer, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _timerController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (val) {
              timerMinutes = int.tryParse(val) ?? 0;
            },
            decoration: InputDecoration(
              hintText: s.off,
              suffixText: s.minutes,
              suffixStyle: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }
}