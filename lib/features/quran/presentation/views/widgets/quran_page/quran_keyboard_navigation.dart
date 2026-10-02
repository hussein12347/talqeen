import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuranKeyboardNavigation extends StatelessWidget {
  final Widget child;
  final PageController pageController;

  const QuranKeyboardNavigation({
    super.key,
    required this.child,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (!pageController.hasClients) return KeyEventResult.ignored;

        final isTwoPageMode = MediaQuery.of(context).size.width >= 750;

        if (event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
          return KeyEventResult.handled;
        }

        if (isTwoPageMode) {
          final currentPage = pageController.page?.round() ?? 0;

          if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            final nextPage = currentPage + 2;
            if (nextPage < 604) {
              pageController.animateToPage(
                nextPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
            return KeyEventResult.handled;
          }

          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            final previousPage = currentPage - 2;
            if (previousPage >= 0) {
              pageController.animateToPage(
                previousPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
            return KeyEventResult.handled;
          }
        } else {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
            return KeyEventResult.handled;
          }

          if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
            return KeyEventResult.handled;
          }
        }

        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
