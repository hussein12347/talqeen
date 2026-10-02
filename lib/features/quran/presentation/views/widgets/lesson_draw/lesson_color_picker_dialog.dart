import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';

class LessonColorPickerDialog extends StatefulWidget {
  final Color currentColor;

  const LessonColorPickerDialog({super.key, required this.currentColor});

  @override
  State<LessonColorPickerDialog> createState() =>
      _LessonColorPickerDialogState();
}

class _LessonColorPickerDialogState extends State<LessonColorPickerDialog> {
  late Color selectedColor;

  final List<Color> colors = [
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.yellow,
  ];

  @override
  void initState() {
    super.initState();
    selectedColor = widget.currentColor;
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);

    return AlertDialog(
      title: Text(localization.choose_color),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: selectedColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey, width: 2),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: colors.map((color) {
              final isSelected = selectedColor == color;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedColor = color;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localization.cancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, selectedColor);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(localization.done),
          ),
        ),
      ],
    );
  }
}
