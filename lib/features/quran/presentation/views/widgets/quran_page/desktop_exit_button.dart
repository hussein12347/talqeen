import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';

class DesktopExitButton extends StatelessWidget {
  final bool show;

  const DesktopExitButton({super.key, required this.show});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 24,
      left: 0,
      right: 0,
      child: Center(
        child: SafeArea(
          child: AnimatedOpacity(
            opacity: show ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: !show,
              child: Material(
                color: Colors.black.withValues(alpha: 0.6),
                shape: const CircleBorder(),
                child: IconButton(
                  iconSize: 28,
                  padding: const EdgeInsets.all(12),
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: S.of(context).close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
