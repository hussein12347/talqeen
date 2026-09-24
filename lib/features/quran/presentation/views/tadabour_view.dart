import 'package:elda3ia_tour/core/utls/functions/convert_to_arabic.dart';
import 'package:elda3ia_tour/core/utls/functions/is_arabic.dart';
import 'package:elda3ia_tour/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/tadabour/tadabour_list_widget.dart';
import 'package:elda3ia_tour/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class TadabourView extends StatefulWidget {
  const TadabourView({
    super.key,
    required this.pageNumber,
    required this.surahNumber,
    required this.ayaNumber,
  });

  final int pageNumber;
  final int ayaNumber;
  final int surahNumber;

  @override
  State<TadabourView> createState() => _TadabourViewState();
}

class _TadabourViewState extends State<TadabourView> {
  bool isAyahOnly = false;
  @override
  void initState() {
    super.initState();
    getTadabour();
  }

  Future<void> getTadabour() async {
    await context.read<QuranCubit>().getTadabourByPage(widget.pageNumber);
  }

  bool _isAyaMatch(dynamic item, int activeAya) {
    final start = item.startAya;
    final end = item.endAya;
    if (start != null && end != null)
      return activeAya >= start && activeAya <= end;
    if (start != null) return activeAya == start;
    if (end != null) return activeAya == end;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LanguageHelper.isArabic()
                ? "surah${widget.surahNumber.toString().padLeft(3, '0')}"
                : getSurahName(widget.surahNumber),
            style: TextStyle(
              fontSize: LanguageHelper.isArabic() ? 35 : 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.secondary,
              fontFamily: LanguageHelper.isArabic() ? 'surahName' : null,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              height: 46,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Theme.of(context).hintColor,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  Tab(text: S.of(context).stops),
                  Tab(text: S.of(context).guidance),
                  Tab(text: S.of(context).works),
                  Tab(text: S.of(context).meanings),
                ],
              ),
            ),
          ),
        ),
        body: BlocBuilder<QuranCubit, QuranState>(
          builder: (context, state) {
            if (state is getTadabourByPageLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is getTadabourByPageDone) {
              var tadabourList = state.tadabourList;

              if (isAyahOnly) {
                tadabourList = tadabourList
                    .where((item) => _isAyaMatch(item, widget.ayaNumber))
                    .toList();
              }

              final stops = tadabourList
                  .where((e) => e.type == 'وقفة')
                  .toList();
              final guidances = tadabourList
                  .where((e) => e.type == 'توجيه')
                  .toList();
              final works = tadabourList.where((e) => e.type == 'عمل').toList();
              final meanings = tadabourList
                  .where((e) => e.type == 'معاني')
                  .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 8.0,
                    ),
                    child: CupertinoSlidingSegmentedControl<bool>(
                      groupValue: isAyahOnly,
                      children: {
                        true: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            S.of(context).showSelectedAyahTadabour,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        false: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            S.of(context).showFullPageTadabour,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      },
                      thumbColor: Theme.of(context).cardColor,
                      onValueChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          isAyahOnly = value;
                        });
                      },
                    ),
                  
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        TadabourListWidget(
                          list: stops,
                          defaultSurahNumber: widget.surahNumber,
                          defaultAyaNumber: widget.ayaNumber,
                          isAyahOnly: isAyahOnly,
                        ),
                        TadabourListWidget(
                          list: guidances,
                          defaultSurahNumber: widget.surahNumber,
                          defaultAyaNumber: widget.ayaNumber,
                          isAyahOnly: isAyahOnly,
                        ),
                        TadabourListWidget(
                          list: works,
                          defaultSurahNumber: widget.surahNumber,
                          defaultAyaNumber: widget.ayaNumber,
                          isAyahOnly: isAyahOnly,
                        ),
                        TadabourListWidget(
                          list: meanings,
                          defaultSurahNumber: widget.surahNumber,
                          defaultAyaNumber: widget.ayaNumber,
                          isAyahOnly: isAyahOnly,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            } else {
              return Center(child: Text(S.of(context).noDataFound));
            }
          },
        ),
      ),
    );
  }
}
