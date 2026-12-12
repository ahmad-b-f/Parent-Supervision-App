import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/limit_rules.dart';

class TimeStepper extends StatelessWidget {
  const TimeStepper({
    super.key,
    required this.minutes,
    required this.onChanged,
  });

  final int minutes;
  final ValueChanged<int> onChanged;

  void _stepDown() {
    if (minutes <= LimitRules.minStepMinutes) return;
    final next = minutes - LimitRules.stepMinutes;
    onChanged(
      next < LimitRules.minStepMinutes ? LimitRules.minStepMinutes : next,
    );
  }

  void _stepUp() {
    if (minutes >= LimitRules.maxLimitMinutes) return;
    if (minutes <= 0) {
      onChanged(LimitRules.minStepMinutes);
      return;
    }
    final next = minutes + LimitRules.stepMinutes;
    onChanged(
      next > LimitRules.maxLimitMinutes ? LimitRules.maxLimitMinutes : next,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canDecrement = minutes > LimitRules.minStepMinutes;
    final canIncrement = minutes < LimitRules.maxLimitMinutes;
    final valueText = minutes <= 0
        ? Strings.blockedLabel
        : formatMinutes(minutes);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                tooltip: Strings.decreaseLimit,
                onPressed: canDecrement ? _stepDown : null,
              ),
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        valueText,
                        maxLines: 1,
                        style: AppText.stepperValue,
                      ),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    const Text(
                      Strings.dailyLimitCaption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                tooltip: Strings.increaseLimit,
                onPressed: canIncrement ? _stepUp : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s16),
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              for (final preset in LimitRules.quickPresets)
                _PresetChip(
                  label: formatMinutes(preset),
                  selected: minutes == preset,
                  onTap: () => onChanged(preset),
                ),
              _PresetChip(
                label: Strings.blockAllDay,
                selected: minutes == 0,
                onTap: () => onChanged(0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size(AppSize.stepperBtn, AppSize.stepperBtn),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        disabledForegroundColor: AppColors.off,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: const BorderSide(
            color: AppColors.lineStrong,
            width: AppSize.borderThin,
          ),
        ),
      ),
      icon: Icon(icon, size: AppSize.iconNav),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          side: selected
              ? BorderSide.none
              : const BorderSide(
                  color: AppColors.line,
                  width: AppSize.borderThin,
                ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s16,
                vertical: AppSpace.s12,
              ),
              child: Text(
                label,
                style: AppText.label.copyWith(
                  color: selected ? AppColors.surface : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
