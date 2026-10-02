import 'package:talqeen/const/resource.dart';
import 'package:talqeen/core/utls/functions/is_arabic.dart';
import 'package:talqeen/core/utls/styles/app_styles.dart';
import 'package:talqeen/features/quran/data/models/tadabour_model.dart';
import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class TadabourItemWidget extends StatelessWidget {
  const TadabourItemWidget({
    super.key,
    required this.item,
    required this.defaultSurahNumber,
    required this.isSelected,
  });

  final TadabourModel item;
  final int defaultSurahNumber;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: 0.05)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.15)
                : theme.shadowColor.withValues(alpha: 0.06),
            blurRadius: isSelected ? 30 : 24,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.8)
              : theme.dividerColor.withValues(alpha: 0.06),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -5,
              right: 5,
              child: Icon(
                Icons.format_quote_rounded,
                size: 60,
                color: colorScheme.primary.withValues(
                  alpha: isSelected ? 0.6 : 0.4,
                ),
              ),
            ),
            Positioned(
              top: -35,
              left: -20,
              child: Image.asset(
                R.assetsImagesPngOrnamentPng,
                width: 200,
                height: 150,
                color: colorScheme.primary.withValues(
                  alpha: isSelected ? 0.6 : 0.4,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (item.suraNumber != null)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.15),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          LanguageHelper.isArabic()
                              ? "surah${item.suraNumber?.toString().padLeft(3, '0') ?? '001'}"
                              : getSurahName(
                                  item.suraNumber ?? defaultSurahNumber,
                                ),
                          style: TextStyle(
                            fontSize: LanguageHelper.isArabic() ? 28 : 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                            fontFamily: LanguageHelper.isArabic()
                                ? 'surahName'
                                : null,
                          ),
                        ),
                      ),
                    ),
                  if (item.ayahName != null && item.ayahName!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    SelectableText(
                      item.ayahName!,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppStyles.semiBold28(context).copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                        height: 1.8,
                        fontFamily: 'Hafs',
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Theme.of(
                            context,
                          ).dividerColor.withValues(alpha: 0.15),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.brightness_7_rounded,
                          size: 16,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.4),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Theme.of(
                            context,
                          ).dividerColor.withValues(alpha: 0.15),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SelectableText(
                    item.text ?? '',
                    textAlign: TextAlign.justify,
                    textDirection: LanguageHelper.isArabic()
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.9,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.color?.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
