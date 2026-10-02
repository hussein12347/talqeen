import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class LessonIntentService {
  LessonIntentService._();

  static final LessonIntentService instance = LessonIntentService._();

  static final MethodChannel _fileIntentChannel =
     (Platform.isAndroid || Platform.isIOS)?const MethodChannel('com.basira/file_intent'): const MethodChannel('com.talqeen/file_intent');

  StreamSubscription<List<SharedMediaFile>>? _sub;

  final StreamController<String> _fileController =
      StreamController<String>.broadcast();

  Stream<String> get fileStream => _fileController.stream;

  String? _pendingPath;

  String? consumePending() {
    final path = _pendingPath;
    _pendingPath = null;
    return path;
  }

  Future<void> init() async {
    await _sub?.cancel();
    _sub = null;

    if (kIsWeb) return;

    // ✅ على Android و Windows نستخدم الـ MethodChannel بتاعنا
    // لأنه أكثر موثوقية من receive_sharing_intent في حالة "Open with"
    if (Platform.isAndroid || Platform.isWindows) {
      await _initViaMethodChannel();
      return;
    }

    // iOS لسه بيستخدم receive_sharing_intent
    if (Platform.isIOS) {
      await _initMobile();
      return;
    }
  }

  // ══════════════════════════════════════════════════════════
  // MethodChannel path (Android + Windows)
  // ══════════════════════════════════════════════════════════
  Future<void> _initViaMethodChannel() async {
    // 1) سجّل الـ handler الأول عشان ما نضيّعش أي event
    _fileIntentChannel.setMethodCallHandler((call) async {
      debugPrint('[LESSON] onMethodCall: ${call.method} → ${call.arguments}');
      if (call.method == 'onFileIntent') {
        final path = (call.arguments as String?)?.trim();
        if (path != null && path.isNotEmpty) {
          _acceptPath(path);
        }
      }
    });

    // 2) بعدين اسأل عن الملف الأولي (لو التطبيق اتفتح بملف)
    try {
      final initialPath =
          await _fileIntentChannel.invokeMethod<String>('getInitialFile');

      debugPrint('[LESSON] getInitialFile returned: $initialPath');

      if (initialPath != null && initialPath.trim().isNotEmpty) {
        _acceptPath(initialPath.trim());
      }
    } on PlatformException catch (e) {
      debugPrint('[LESSON] getInitialFile PlatformException: $e');
    } catch (e) {
      debugPrint('[LESSON] getInitialFile error: $e');
    }
  }

  void _acceptPath(String path) {
    debugPrint('[LESSON] accept path: $path');

    if (!_isTalqeenFile(path)) {
      debugPrint('[LESSON] rejected (not .talqeen): $path');
      return;
    }

    _pendingPath = path;
    _fileController.add(path);
  }

  // ══════════════════════════════════════════════════════════
  // iOS only
  // ══════════════════════════════════════════════════════════
  Future<void> _initMobile() async {
    _sub = ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleFiles,
      onError: (error) {
        debugPrint('[LESSON] stream error: $error');
      },
    );

    try {
      final initialFiles =
          await ReceiveSharingIntent.instance.getInitialMedia();
      _handleFiles(initialFiles);
      ReceiveSharingIntent.instance.reset();
    } catch (error) {
      debugPrint('[LESSON] initial media error: $error');
    }
  }

  void _handleFiles(List<SharedMediaFile> files) {
    if (files.isEmpty) return;

    for (final file in files) {
      final path = file.path.toString().trim();
      debugPrint('[LESSON] received from plugin: $path');

      if (!_isTalqeenFile(path)) continue;

      _pendingPath = path;
      _fileController.add(path);
      return;
    }
  }

  bool _isTalqeenFile(String path) {
    return path.toLowerCase().endsWith('.talqeen');
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    await _fileController.close();
  }
}