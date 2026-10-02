import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';

class QuranListRangeDialog {
  static Future<int?> show({
    required BuildContext context,
    required int startVerse,
    required int maxVerse,
  }) {
    final theme = Theme.of(context);
    final s = S.of(context);

    int selectedEndVerse = startVerse;

    return showDialog<int>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.mic, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    s.recitation_setup,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${s.from_ayah} $startVerse',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(s.to_ayah),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: selectedEndVerse,
                          dropdownColor: theme.cardColor,
                          items: List.generate(maxVerse - startVerse + 1, (i) {
                            final v = startVerse + i;
                            return DropdownMenuItem(
                              value: v,
                              child: Text('$v'),
                            );
                          }),
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() {
                                selectedEndVerse = v;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    s.cancel,
                    style: TextStyle(color: theme.hintColor),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                  onPressed: () => Navigator.pop(ctx, selectedEndVerse),
                  child: Text(
                    s.start,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
