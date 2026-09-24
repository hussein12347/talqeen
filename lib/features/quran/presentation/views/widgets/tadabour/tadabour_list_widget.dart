import 'package:elda3ia_tour/const/resource.dart';
import 'package:elda3ia_tour/core/utls/functions/convert_to_arabic.dart';
import 'package:elda3ia_tour/core/utls/functions/is_arabic.dart';
import 'package:elda3ia_tour/core/utls/styles/app_styles.dart';
import 'package:elda3ia_tour/features/quran/data/models/tadabour_model.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/tadabour/tadabour_item_widget.dart';
import 'package:elda3ia_tour/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class TadabourListWidget extends StatelessWidget {
  const TadabourListWidget({
    super.key,
    required this.list,
    required this.defaultSurahNumber,
    required this.isAyahOnly,
    required this.defaultAyaNumber,
  });

  final List<TadabourModel> list;
  final int defaultSurahNumber;
  final int defaultAyaNumber;

  final bool isAyahOnly;
bool _isAyaMatch(TadabourModel item, int activeAya) {
    final start = item.startAya;
    final end = item.endAya;
    if (start != null && end != null) return activeAya >= start && activeAya <= end;
    if (start != null) return activeAya == start;
    if (end != null) return activeAya == end;
    return false;
  }
  @override
  Widget build(BuildContext context) {
    
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Theme.of(context).hintColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 72,
                color: Theme.of(context).hintColor.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              S.of(context).noTadabourData,
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 24),
      itemBuilder: (context, index) {
      final item = list[index];

        bool isSelected = false;
        if (!isAyahOnly) {
          isSelected = _isAyaMatch(item, defaultAyaNumber);
        }

        return TadabourItemWidget(
          item: item,
          defaultSurahNumber: defaultSurahNumber,
          isSelected: isSelected, 
        );
      },
    );
  }
}