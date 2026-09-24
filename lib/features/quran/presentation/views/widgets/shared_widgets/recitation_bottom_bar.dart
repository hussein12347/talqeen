import 'package:flutter/material.dart';

import '../../../../../../generated/l10n.dart';
import '../../../manger/quran/quran_cubit.dart';

class RecitationBottomBar extends StatelessWidget {
  final QuranCubit cubit;
  final Color primary;
  final VoidCallback? onStopRecitation;

  const RecitationBottomBar({
    super.key,
    required this.cubit,
    required this.primary,
    this.onStopRecitation,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: primary.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _BarBtn(
                  icon: cubit.hideWords ? Icons.visibility_off : Icons.visibility,
                  label: cubit.hideWords ? s.show_words : s.hide_words,
                  active: cubit.hideWords,
                  color: primary,
                  onTap: cubit.toggleHideWords,
                ),
              ),
              GestureDetector(
                onTap: () {
                  onStopRecitation?.call();
                  cubit.stopRecitation();
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.stop_rounded, color: Colors.red, size: 30),
                ),
              ),
              Expanded(
                child: _BarBtn(
                  icon: cubit.isTajweed ? Icons.gavel : Icons.gavel_outlined,
                  label: cubit.isTajweed ? s.tajweed_enabled : s.tajweed_disabled,
                  active: cubit.isTajweed,
                  color: primary,
                  onTap: () => cubit.setTajweed(!cubit.isTajweed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _BarBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? color : Colors.grey, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: active ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}