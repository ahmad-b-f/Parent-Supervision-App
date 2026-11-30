import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class DayCircles extends StatelessWidget {
  const DayCircles({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>>? onChanged;

  void _toggle(int day) {
    final next = {...selected};
    if (!next.remove(day)) next.add(day);
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < Strings.dayLetters.length; i++)
          Expanded(child: _circle(i + 1)),
      ],
    );
  }

  Widget _circle(int day) {
    final on = selected.contains(day);
    return Semantics(
      label: Strings.dayNames[day - 1],
      selected: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => _toggle(day),
        child: SizedBox(
          height: AppSize.touch,
          child: Center(
            child: Container(
              width: AppSize.dayCircle,
              height: AppSize.dayCircle,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.primary : AppColors.line,
                shape: BoxShape.circle,
              ),
              child: ExcludeSemantics(
                child: Text(
                  Strings.dayLetters[day - 1],
                  textScaler: TextScaler.noScaling,
                  style: AppText.label.copyWith(
                    color: on ? AppColors.surface : AppColors.inkSoft,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
