import 'dart:io';
import 'dart:ui';

import 'package:talqeen/const/resource.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/features/quran/data/models/drawing_stroke_model.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/lesson_draw/lesson_color_picker_dialog.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/lesson_draw/share_lesson_dialog.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class LessonMoveableButton extends StatefulWidget {
  final DrawingTool currentTool;
  final ValueChanged<DrawingTool> onToolChanged;
  final VoidCallback onClear;

  final Color currentPenColor;
  final Color currentHighlightColor;

  final ValueChanged<Color> onPenColorChange;
  final ValueChanged<Color> onHighlightColorChange;

  const LessonMoveableButton({
    super.key,
    required this.currentTool,
    required this.onToolChanged,
    required this.onClear,
    required this.currentPenColor,
    required this.currentHighlightColor,
    required this.onPenColorChange,
    required this.onHighlightColorChange,
  });

  @override
  State<LessonMoveableButton> createState() => _LessonMoveableButtonState();
}

class _LessonMoveableButtonState extends State<LessonMoveableButton> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  final double height = 50;
  final double expandedHeight = 70;
  final double width = 50;

  double xPosition = 300;
  double yPosition = 300;

  bool isExpanded = false;
  bool isExpandToLeft = false;

  ColorFilter? _getActiveFilter(DrawingTool tool) {
    return widget.currentTool == tool
        ? ColorFilter.mode(Theme.of(context).primaryColor, BlendMode.srcIn)
        : null;
  }

  Future<void> _showColorPicker({
    required Color currentColor,
    required ValueChanged<Color> onColorChanged,
  }) async {
    final Color? result = await showDialog<Color>(
      context: context,
      builder: (_) {
        return LessonColorPickerDialog(currentColor: currentColor);
      },
    );

    if (result != null) {
      onColorChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double expandedWidth = MediaQuery.sizeOf(context).width < 385
        ? MediaQuery.sizeOf(context).width
        : 385;

    return AnimatedPositioned(
      duration: Duration(milliseconds: isExpandToLeft ? 500 : 0),
      top: yPosition.clamp(0.0, MediaQuery.sizeOf(context).height - height),
      left: xPosition.clamp(
        0.0,
        MediaQuery.sizeOf(context).width - (isExpanded ? expandedWidth : width),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              final screenSize = MediaQuery.sizeOf(context);
              final currentWidth = isExpanded ? expandedWidth : width;

              xPosition = (xPosition + details.delta.dx).clamp(
                0.0,
                screenSize.width - currentWidth,
              );

              yPosition = (yPosition + details.delta.dy).clamp(
                0.0,
                screenSize.height - height,
              );

              isExpandToLeft = false;
            });
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: isExpanded ? expandedHeight : height,
                width: isExpanded ? expandedWidth : width,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  textDirection: isExpandToLeft
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (!isExpanded) {
                            final screenWidth = MediaQuery.sizeOf(
                              context,
                            ).width;

                            isExpanded = true;

                            if (xPosition + expandedWidth > screenWidth) {
                              xPosition = screenWidth - expandedWidth;
                              isExpandToLeft = true;
                            } else {
                              isExpandToLeft = false;
                            }
                          } else {
                            if (isExpandToLeft) {
                              xPosition += expandedWidth - width;
                            }

                            isExpanded = false;
                            isExpandToLeft = false;
                          }
                        });
                      },
                      icon: Icon(
                        isExpanded ? Icons.clear : Icons.edit,
                        color: isExpanded
                            ? Colors.red
                            : Theme.of(context).primaryColor,
                      ),
                    ),

                    if (isExpanded)
                      Flexible(
                        fit: FlexFit.loose,
                        child: Scrollbar(
                          controller: _scrollController,
                          thumbVisibility: true,
                          trackVisibility: false,
                          thickness: 6,
                          radius: const Radius.circular(10),
                          interactive: true,
                          child: ShaderMask(
                            shaderCallback: (Rect bounds) {
                              return LinearGradient(
                                begin: isExpandToLeft
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                end: isExpandToLeft
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                colors: const [
                                  Colors.transparent,
                                  Colors.white,
                                  Colors.white,
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.08, 0.92, 1.0],
                              ).createShader(bounds);
                            },
                            blendMode: BlendMode.dstIn,
                            child: ListView(
                              controller: _scrollController,
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              scrollDirection: Axis.horizontal,
                              reverse: !isExpandToLeft,
                              children: [
                                IconButton(
                                  tooltip: S.of(context).endMemorizationSession,
                                  onPressed: () {
                                    context
                                        .read<QuranCubit>()
                                        .toggleMemorizationSession();
                                  },
                                  icon: Icon(
                                    Icons.stop_circle,
                                    color: Colors.red,
                                  ),
                                ),
                                IconButton(
                                  tooltip: S
                                      .of(context)
                                      .shareMemorizationSession,

                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => ShareLessonDialog(
                                        onCreate:
                                            (title, outputDirectory) async {
                                              return await context
                                                  .read<QuranCubit>()
                                                  .createCurrentLessonFile(
                                                    title: title,
                                                    outputDirectory:
                                                        outputDirectory,
                                                  );
                                            },
                                      ),
                                    );
                                  },
                                  icon: Icon(CupertinoIcons.share),
                                ),
                                IconButton(
                                  tooltip: S
                                      .of(context)
                                      .saveMemorizationSession,

                                  onPressed: () async {
                                    await context
                                        .read<QuranCubit>()
                                        .addSessionBookMarksToDataBase();
                                    SnackbarHelper.showSuccess(
                                      S.of(context).done,
                                    );
                                  },
                                  icon: Icon(Icons.save),
                                ),

                                IconButton(
                                  tooltip: S.of(context).hand_pointer_tool,
                                  onPressed: () {
                                    widget.onToolChanged(DrawingTool.pointer);
                                  },
                                  icon: SvgPicture.asset(
                                    Platform.isAndroid || Platform.isIOS
                                        ? R.assetsSvgsHandPointerSvg
                                        : R.assetsSvgsCursorSvg,
                                    width: 25,
                                    height: 25,
                                    colorFilter: _getActiveFilter(
                                      DrawingTool.pointer,
                                    ),
                                  ),
                                ),

                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: S.of(context).penTool,
                                      onPressed: () {
                                        widget.onToolChanged(DrawingTool.draw);
                                      },
                                      icon: Icon(
                                        Icons.draw,
                                        size: 25,
                                        color:
                                            widget.currentTool ==
                                                DrawingTool.draw
                                            ? Theme.of(context).primaryColor
                                            : Theme.of(
                                                    context,
                                                  ).iconTheme.color ??
                                                  Colors.black87,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _showColorPicker(
                                          currentColor: widget.currentPenColor,
                                          onColorChanged:
                                              widget.onPenColorChange,
                                        );
                                      },
                                      child: Container(
                                        width: 20,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: widget.currentPenColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: S.of(context).highlighter_tool,
                                      onPressed: () {
                                        widget.onToolChanged(
                                          DrawingTool.highlight,
                                        );
                                      },
                                      icon: SvgPicture.asset(
                                        R.assetsSvgsHighlighterSvg,
                                        width: 25,
                                        height: 25,

                                        colorFilter: _getActiveFilter(
                                          DrawingTool.highlight,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _showColorPicker(
                                          currentColor:
                                              widget.currentHighlightColor,
                                          onColorChanged:
                                              widget.onHighlightColorChange,
                                        );
                                      },
                                      child: Container(
                                        width: 20,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: widget.currentHighlightColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                IconButton(
                                  tooltip: S.of(context).eraser_tool,
                                  onPressed: () {
                                    widget.onToolChanged(DrawingTool.eraser);
                                  },
                                  icon: SvgPicture.asset(
                                    R.assetsSvgsEraserSvg,
                                    width: 25,
                                    height: 25,

                                    colorFilter: _getActiveFilter(
                                      DrawingTool.eraser,
                                    ),
                                  ),
                                ),

                                IconButton(
                                  tooltip: S.of(context).delete_tool,
                                  onPressed: () {
                                    widget.onClear();
                                  },
                                  icon: SvgPicture.asset(
                                    R.assetsSvgsDeleteSvg,
                                    width: 25,
                                    height: 25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
