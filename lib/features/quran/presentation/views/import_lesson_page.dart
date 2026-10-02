import 'dart:io';

import 'package:talqeen/const/constant.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ImportLessonPage extends StatefulWidget {
  final String? initialFilePath;

  const ImportLessonPage({super.key, this.initialFilePath});

  @override
  State<ImportLessonPage> createState() => _ImportLessonPageState();
}

class _ImportLessonPageState extends State<ImportLessonPage> {
  bool _isImporting = false;
  final bool _didAutoImport = false;
  bool? _lastResult;

  @override
  void initState() {
    super.initState();

    if (widget.initialFilePath != null &&
        widget.initialFilePath!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _import(widget.initialFilePath!);
      });
    }
  }

  Future<void> _pickFile() async {
    final s = S.of(context);

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['talqeen'],
      );

      if (file == null) return;

      final path = file.path;

      if (path == null || path.isEmpty) {
        debugPrint('PICK FILE HAS NO PATH');

        if (!mounted) return;
        SnackbarHelper.showError(s.lesson_import_failed);
        return;
      }

      await _import(path);
    } catch (e, stackTrace) {
      debugPrint('PICK LESSON FILE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      SnackbarHelper.showError(s.lesson_import_failed);
    }
  }

  Future<void> _import(String path) async {
    if (_isImporting) return;

    final s = S.of(context);
    final cubit = context.read<QuranCubit>();

    debugPrint('IMPORT LESSON PAGE: STARTED FOR $path');

    setState(() {
      _isImporting = true;
      _lastResult = null;
    });

    try {
      final file = File(path);

      if (!await file.exists()) {
        debugPrint('IMPORT LESSON PAGE: FILE NOT FOUND');

        if (!mounted) return;

        setState(() {
          _isImporting = false;
          _lastResult = false;
        });

        SnackbarHelper.showError(s.lesson_import_failed);
        return;
      }

      final success = await cubit.importLessonFile(path);

      debugPrint('IMPORT LESSON PAGE: SUCCESS = $success');

      if (!mounted) return;

      setState(() {
        _isImporting = false;
        _lastResult = success;
      });

      if (success) {
        SnackbarHelper.showSuccess(s.lesson_imported_successfully);
      } else {
        SnackbarHelper.showError(s.lesson_import_failed);
      }
    } catch (e, stackTrace) {
      debugPrint('IMPORT LESSON PAGE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isImporting = false;
        _lastResult = false;
      });

      SnackbarHelper.showError(s.lesson_import_failed);
    }
  }

  /// لو الصفحة دي هي الوحيدة في الـ stack (لأن التطبيق اتفتح بملف مباشرة)،
  /// زر الرجوع هيودّينا للـ Home بدل ما يقفل التطبيق.
  void _handleBack() {
    final router = GoRouter.of(context);

    if (router.canPop()) {
      router.pop();
    } else {
      router.go(kHomeRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      // نتحكم يدويًا في زر الرجوع
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.import_lesson_title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isImporting
                        ? Icons.downloading_rounded
                        : (_lastResult == true
                              ? Icons.check_circle_rounded
                              : _lastResult == false
                              ? Icons.error_rounded
                              : Icons.file_open_rounded),
                    size: 54,
                    color: _lastResult == false
                        ? colorScheme.error
                        : colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _isImporting
                      ? s.importing_lesson
                      : _lastResult == true
                      ? s.lesson_imported_successfully
                      : _lastResult == false
                      ? s.lesson_import_failed
                      : s.import_lesson_description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isImporting)
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                const SizedBox(height: 24),
                if (!_isImporting)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.folder_open_rounded),
                      label: Text(s.choose_lesson_file),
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
          ),
        ),
      ),
    );
  }
}
