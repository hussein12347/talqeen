import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:talqeen/features/quran/presentation/services/cash_top_bar_data.dart';

import '../../../../../const/resource.dart';
import '../../../../../core/utls/functions/is_arabic.dart';
import '../../../../../core/utls/styles/app_styles.dart';
import '../../../../../generated/l10n.dart';

class QuranTopBarWidget extends StatelessWidget {
  final int pageNumber;
  final PageController pageController;

  const QuranTopBarWidget({
    super.key,
    required this.pageNumber,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: QuranTopBarCache.ready,
      builder: (context, isReady, _) {
        if (!isReady) return const SizedBox(height: 40);

        final data = QuranTopBarCache.get(pageNumber);
        if (data == null) return const SizedBox(height: 40);

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isArabic = LanguageHelper.isArabic();
        final surahName =
            isArabic ? data.surahNameArabic : data.surahNameEnglish;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  surahName,
                  style: isArabic
                      ? AppStyles.regular18(context)
                          .copyWith(fontFamily: 'surahName', fontSize: 22)
                      : AppStyles.bold16(context),
                ),
                Text(
                  "${S.of(context).juz} ${data.juz}",
                  style: AppStyles.regular12(context)
                      .copyWith(color: Theme.of(context).hintColor),
                ),
              ],
            ),
            const Spacer(),
            QuranPageCounterWidget(
              pageNumber: pageNumber,
              pageController: pageController,
              data: data,
            ),
            const Spacer(),
            SvgPicture.asset(
              pageNumber % 2 == 0
                  ? R.assetsImagesSvgPageLeftSvg
                  : R.assetsImagesSvgPageRightSvg,
              colorFilter: ColorFilter.mode(
                isDark ? Colors.white : Colors.black,
                BlendMode.srcIn,
              ),
              height: 32,
            ),
          ],
        );
      },
    );
  }
}

class QuranPageCounterWidget extends StatelessWidget {
  final int pageNumber;
  final PageController pageController;
  final QuranTopBarData data;

  const QuranPageCounterWidget({
    super.key,
    required this.pageNumber,
    required this.pageController,
    required this.data,
  });

  String _convertToArabicNumber(int number) {
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((d) => RegExp(r'[0-9]').hasMatch(d)
            ? arabicNumbers[int.parse(d)]
            : d)
        .join();
  }

  String _getHizbText() {
    if (!data.showHizbText) return '';
    final isArabic = LanguageHelper.isArabic();
    final hizbNumber = isArabic
        ? _convertToArabicNumber(data.hizb)
        : data.hizb.toString();

    if (isArabic) {
      switch (data.quarterInHizb) {
        case 1:
          return 'الحزب $hizbNumber';
        case 2:
          return 'ربع الحزب $hizbNumber';
        case 3:
          return 'نصف الحزب $hizbNumber';
        case 4:
          return 'ثلاثة أرباع الحزب $hizbNumber';
      }
    } else {
      switch (data.quarterInHizb) {
        case 1:
          return 'Hizb $hizbNumber';
        case 2:
          return '1/4 Hizb $hizbNumber';
        case 3:
          return '1/2 Hizb $hizbNumber';
        case 4:
          return '3/4 Hizb $hizbNumber';
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final isArabic = LanguageHelper.isArabic();
    final showHizbText = data.showHizbText;

    return InkWell(
      onTap: () => _showGoToPageDialog(context),
      child: !showHizbText
          ? Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  isDark
                      ? R.assetsImagesPngMainpagenumNoInvertPng
                      : R.assetsImagesPngMainpagenumNoPng,
                  fit: BoxFit.fill,
                  width: 60,
                  height: 25,
                ),
                Text(
                  isArabic
                      ? _convertToArabicNumber(pageNumber)
                      : pageNumber.toString(),
                  style: AppStyles.regular14(context)
                      .copyWith(color: textColor),
                ),
              ],
            )
          : SizedBox(
              height: 30,
              width: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    isDark
                        ? R.assetsImagesPngMainpagenumInvertPng
                        : R.assetsImagesPngMainpagenumPng,
                    fit: BoxFit.fill,
                    width: 200,
                    height: 40,
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                isArabic
                                    ? _convertToArabicNumber(pageNumber)
                                    : pageNumber.toString(),
                                style: AppStyles.regular14(context)
                                    .copyWith(color: textColor),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 7,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Directionality(
                                textDirection: isArabic
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                child: Text(
                                  _getHizbText(),
                                  style: AppStyles.regular12(context)
                                      .copyWith(color: textColor),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _showGoToPageDialog(BuildContext context) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          S.of(context).goToPage,
          textAlign: TextAlign.center,
          style: AppStyles.medium20(context),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: S.of(context).enterPageNumber,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return S.of(context).invalidPage;
              }
              final page = int.tryParse(value);
              if (page == null || page < 1 || page > 604) {
                return S.of(context).invalidPage;
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final targetPage = int.parse(controller.text);
                pageController.jumpToPage(targetPage - 1);
                Navigator.pop(context);
              }
            },
            child: Text(S.of(context).confirm),
          ),
        ],
      ),
    );
  }
}