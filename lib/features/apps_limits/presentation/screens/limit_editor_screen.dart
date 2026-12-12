import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snack.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/day_circles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/app_limit.dart';
import '../../domain/limit_rules.dart';
import '../providers/apps_providers.dart';
import '../widgets/limit_card.dart';
import '../widgets/time_stepper.dart';

class LimitEditorArgs {
  const LimitEditorArgs({
    required this.childId,
    required this.childName,
    required this.package,
    required this.appName,
    required this.usedSeconds,
    this.initialLimit,
  });

  final String childId;
  final String childName;
  final String package;
  final String appName;
  final int usedSeconds;
  final AppLimit? initialLimit;
}

class LimitEditorScreen extends ConsumerStatefulWidget {
  const LimitEditorScreen({super.key, required this.args});

  final LimitEditorArgs args;

  @override
  ConsumerState<LimitEditorScreen> createState() => _LimitEditorScreenState();
}

class _LimitEditorScreenState extends ConsumerState<LimitEditorScreen> {
  late int _minutes;
  late Set<int> _days;
  late bool _enabled;
  late int _initialMinutes;
  late Set<int> _initialDays;
  late bool _initialEnabled;

  String? _dayError;
  bool _saving = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.args.initialLimit;
    _minutes = initial?.dailyMinutes ?? 60;
    _days = initial != null && initial.days.isNotEmpty
        ? {...initial.days}
        : {...LimitRules.allDays};
    _enabled = initial?.enabled ?? true;
    _initialMinutes = _minutes;
    _initialDays = {..._days};
    _initialEnabled = _enabled;
  }

  bool get _hasChanges =>
      _minutes != _initialMinutes ||
      !setEquals(_days, _initialDays) ||
      _enabled != _initialEnabled;

  AppLimit get _draft => AppLimit(
    childId: widget.args.childId,
    package: widget.args.package,
    dailyMinutes: _minutes,
    days: _days,
    enabled: _enabled,
  );

  void _onDaysChanged(Set<int> next) {
    if (next.isEmpty) {
      setState(() => _dayError = Strings.atLeastOneDayError);
      return;
    }
    setState(() {
      _days = next;
      _dayError = null;
    });
  }

  Future<void> _save() async {
    final repo = ref.read(limitsRepositoryProvider);
    if (repo == null || _saving) return;

    setState(() => _saving = true);
    try {
      await repo.upsertLimit(_draft);
      ref.invalidate(appLimitsProvider(widget.args.childId));
      if (!mounted) return;
      _allowPop = true;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        AppSnack.show(context, AppError.from(e).message);
      }
    }
  }

  Future<void> _confirmRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(Strings.removeLimitTitle),
        content: Text(Strings.removeLimitBody(widget.args.appName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(Strings.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              Strings.removeAction,
              style: AppText.label.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repo = ref.read(limitsRepositoryProvider);
    if (repo == null) return;
    setState(() => _saving = true);
    try {
      await repo.deleteLimit(
        childId: widget.args.childId,
        package: widget.args.package,
      );
      ref.invalidate(appLimitsProvider(widget.args.childId));
      if (!mounted) return;
      _allowPop = true;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        AppSnack.show(context, AppError.from(e).message);
      }
    }
  }

  Future<void> _onBackAttempt() async {
    if (_saving) return;
    if (!_hasChanges) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(Strings.discardChangesTitle),
        content: const Text(Strings.discardChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(Strings.keepEditingAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(Strings.discardAction),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPopNow = _allowPop || !_hasChanges;

    return PopScope(
      canPop: canPopNow,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackAttempt();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: AppBackButton(onPressed: _onBackAttempt),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(Strings.limitEditorTitle),
              Text(widget.args.childName, style: AppText.caption),
            ],
          ),
        ),
        body: SafeArea(
          child: ListView(
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpace.s8),
                    LimitEditorHeaderCard(
                      appName: widget.args.appName,
                      package: widget.args.package,
                      usedSeconds: widget.args.usedSeconds,
                      limit: _draft,
                      onToggle: (v) => setState(() => _enabled = v),
                    ),
                    const SizedBox(height: AppSpace.cardGap),
                    TimeStepper(
                      minutes: _minutes,
                      onChanged: (m) => setState(() => _minutes = m),
                    ),
                    const SizedBox(height: AppSpace.cardGap),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            Strings.appliesOnLabel,
                            style: AppText.heading,
                          ),
                          const SizedBox(height: AppSpace.s12),
                          DayCircles(
                            selected: _days,
                            onChanged: _onDaysChanged,
                          ),
                          if (_dayError != null) ...[
                            const SizedBox(height: AppSpace.s8),
                            Text(
                              _dayError!,
                              style: AppText.caption.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.cardGap),
                    _InfoBannerDark(
                      text: Strings.limitInfoBanner(
                        widget.args.appName,
                        widget.args.childName,
                      ),
                    ),
                    const SizedBox(height: AppSpace.s24),
                    PrimaryButton(
                      label: Strings.saveLimitButton,
                      loading: _saving,
                      onPressed: _saving ? null : _save,
                    ),
                    if (widget.args.initialLimit != null) ...[
                      const SizedBox(height: AppSpace.s8),
                      Center(
                        child: TextButton(
                          onPressed: _saving ? null : _confirmRemove,
                          child: Text(
                            Strings.removeLimitButton,
                            style: AppText.label.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.s24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBannerDark extends StatelessWidget {
  const _InfoBannerDark({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primaryDeep,
      radius: AppRadius.list,
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: AppSize.iconCard,
            color: AppColors.accent,
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Text(
              text,
              style: AppText.label.copyWith(
                color: AppColors.onDarkSoft,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
