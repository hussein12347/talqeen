import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import '../../../../../../generated/l10n.dart';

class RecitationConfigSheet extends StatefulWidget {
  final int surah;
  final int initialStart;
  final bool initialTajweed;
  final Future<void> Function({
  required int startVerse,
  required int endVerse,
  required bool isTajweed,
  required String strictness,
  }) onStart;

  const RecitationConfigSheet({
    super.key,
    required this.surah,
    this.initialStart = 1,
    required this.initialTajweed,
    required this.onStart,
  });

  static Future<void> show(
      BuildContext context, {
        required int surah,
        int initialStart = 1,
        required bool initialTajweed,
        required Future<void> Function({
        required int startVerse,
        required int endVerse,
        required bool isTajweed,
        required String strictness,
        }) onStart,
      }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RecitationConfigSheet(
        surah: surah,
        initialStart: initialStart,
        initialTajweed: initialTajweed,
        onStart: onStart,
      ),
    );
  }

  @override
  State<RecitationConfigSheet> createState() => _RecitationConfigSheetState();
}

class _RecitationConfigSheetState extends State<RecitationConfigSheet> {
  late int _startVerse;
  late int _endVerse;
  late int _maxVerse;
  String _strictness = 'normal';
  late bool _isTajweed;

  @override
  void initState() {
    super.initState();
    _maxVerse = getVerseCount(widget.surah);
    _startVerse = widget.initialStart.clamp(1, _maxVerse);
    _endVerse = _maxVerse;
    _isTajweed = widget.initialTajweed;
  }

  Widget _configRow(String label, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child:
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);

    return Material(
      color: theme.scaffoldBackgroundColor,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(
              children: [
                Icon(Icons.mic_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  s.recitation_setup,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _configRow(
              s.from_ayah,
              DropdownButton<int>(
                value: _startVerse,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: List.generate(
                  _maxVerse,
                      (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                ),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _startVerse = v;
                    if (_endVerse < _startVerse) _endVerse = _startVerse;
                  });
                },
              ),
            ),
            _configRow(
              s.to_ayah,
              DropdownButton<int>(
                value: _endVerse,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: List.generate(
                  _maxVerse - _startVerse + 1,
                      (i) {
                    final v = _startVerse + i;
                    return DropdownMenuItem(value: v, child: Text('$v'));
                  },
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _endVerse = v);
                },
              ),
            ),
            _configRow(
              s.strictness,
              DropdownButton<String>(
                value: _strictness,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(value: 'easy', child: Text(s.strictness_easy)),
                  DropdownMenuItem(
                      value: 'normal', child: Text(s.strictness_normal)),
                  DropdownMenuItem(
                      value: 'strict', child: Text(s.strictness_strict)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _strictness = v);
                },
              ),
            ),
            Material(
              color: Colors.transparent,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.enable_tajweed,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                value: _isTajweed,
                activeThumbColor: theme.colorScheme.primary,
                onChanged: (v) => setState(() => _isTajweed = v),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.mic),
                label: Text(
                  s.start_recitation,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await widget.onStart(
                    startVerse: _startVerse,
                    endVerse: _endVerse,
                    isTajweed: _isTajweed,
                    strictness: _strictness,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}