import 'dart:io';

import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class ShareLessonDialog extends StatefulWidget {
  final Future<String?> Function(String title, String? outputDirectory)?
  onCreate;

  const ShareLessonDialog({super.key, this.onCreate});

  @override
  State<ShareLessonDialog> createState() => _ShareLessonDialogState();
}

class _ShareLessonDialogState extends State<ShareLessonDialog> {
  final TextEditingController _titleController = TextEditingController();

  bool _isLoading = false;
  bool _loadingShareMode = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _createLesson({required bool shareAfter}) async {
    final s = S.of(context);
    final title = _titleController.text.trim();

    debugPrint('SHARE LESSON: STARTED - shareAfter=$shareAfter');
    debugPrint('SHARE LESSON: TITLE = $title');

    if (title.isEmpty) {
      SnackbarHelper.showError(s.enter_lesson_title);
      return;
    }

    if (widget.onCreate == null) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingShareMode = shareAfter;
    });

    try {
      final generatedPath = await widget.onCreate!(title, null);

      debugPrint('SHARE LESSON: GENERATED PATH = $generatedPath');

      if (!mounted) return;

      if (generatedPath == null || generatedPath.trim().isEmpty) {
        setState(() {
          _isLoading = false;
        });

        SnackbarHelper.showError(s.lesson_file_creation_failed);
        return;
      }

      final sourceFile = File(generatedPath);

      if (!await sourceFile.exists()) {
        debugPrint('SHARE LESSON: FILE NOT FOUND');

        setState(() {
          _isLoading = false;
        });

        SnackbarHelper.showError(s.lesson_file_creation_failed);
        return;
      }

      final sourceLength = await sourceFile.length();

      debugPrint('SHARE LESSON: FILE SIZE = $sourceLength bytes');

      if (sourceLength <= 0) {
        debugPrint('SHARE LESSON: FILE IS EMPTY');

        setState(() {
          _isLoading = false;
        });

        SnackbarHelper.showError(s.lesson_file_creation_failed);
        return;
      }

      if (shareAfter) {
        debugPrint('SHARE LESSON: SHARING DIRECTLY');

        if (mounted) Navigator.pop(context);

        await Future<void>.delayed(const Duration(milliseconds: 150));

        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(generatedPath, mimeType: 'application/octet-stream')],
            title: s.share_lesson_title,
            subject: s.share_lesson_title,
            text: title,
          ),
        );

        debugPrint('SHARE LESSON: SHARE DONE');
      } else {
        debugPrint('SHARE LESSON: OPENING SAVE DIALOG');

        final bytes = await sourceFile.readAsBytes();
        final fileName = p.basename(generatedPath);

        final Uri? savedUri = await FilePicker.saveFile(
          dialogTitle: s.share_lesson_title,
          fileName: fileName,
          bytes: bytes,
          type: FileType.custom,
          allowedExtensions: const ['talqeen'],
        );

        debugPrint('SHARE LESSON: SAVE DIALOG RESULT = $savedUri');

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        Navigator.pop(context);

        if (savedUri == null) {
          SnackbarHelper.showInfo(s.lesson_save_cancelled);
        } else {
          SnackbarHelper.showSuccess(s.lesson_saved_successfully);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('SHARE LESSON: ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      SnackbarHelper.showError(s.lesson_file_creation_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isBusy = _isLoading;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          color: theme.dialogTheme.backgroundColor ?? colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.share_rounded,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    s.share_lesson_title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isBusy ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              s.share_lesson_description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.done,
              enabled: !isBusy,
              onSubmitted: (_) {
                if (!isBusy) {
                  _createLesson(shareAfter: false);
                }
              },
              decoration: InputDecoration(
                labelText: s.lesson_title_label,
                hintText: s.lesson_title_hint,
                prefixIcon: const Icon(Icons.edit_note_rounded),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.share_lesson_info,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () => _createLesson(shareAfter: false),
                    icon: (_isLoading && !_loadingShareMode)
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.primary,
                            ),
                          )
                        : Icon(
                            Icons.save_alt_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                    label: Flexible(
                      child: Text(
                        s.save_to_device,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      foregroundColor: colorScheme.primary,
                      side: BorderSide(
                        color: colorScheme.primary.withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () => _createLesson(shareAfter: true),
                    icon: (_isLoading && _loadingShareMode)
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.share_rounded, size: 18),
                    label: Flexible(
                      child: Text(
                        s.share_now,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
