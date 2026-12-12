import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/app_snack.dart';
import '../../../../core/widgets/app_toggle.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../dashboard/data/models/usage_item.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../dashboard/presentation/widgets/child_switcher.dart';
import '../../../pairing/data/models/link.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../../data/models/app_limit.dart';
import '../../data/models/installed_app.dart';
import '../providers/apps_providers.dart';
import '../widgets/limit_card.dart';
import 'limit_editor_screen.dart';

class AppsScreen extends ConsumerStatefulWidget {
  const AppsScreen({super.key});

  @override
  ConsumerState<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends ConsumerState<AppsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  AppsFilter _filter = AppsFilter.all;
  bool _showSystem = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openEditor(Link child, AppLimitEntry entry) {
    context.push(
      Routes.parentAppLimit,
      extra: LimitEditorArgs(
        childId: child.childId,
        childName: child.childName,
        package: entry.app.package,
        appName: entry.app.appName,
        usedSeconds: entry.usedSeconds,
        initialLimit: entry.limit,
      ),
    );
  }

  Future<void> _onToggle(Link child, AppLimitEntry entry, bool next) async {
    final limit = entry.limit;
    if (limit == null) {
      if (next) _openEditor(child, entry);
      return;
    }

    final repo = ref.read(limitsRepositoryProvider);
    if (repo == null) return;
    try {
      await repo.setEnabled(
        childId: child.childId,
        package: entry.app.package,
        enabled: next,
      );
      ref.invalidate(appLimitsProvider(child.childId));
    } catch (e) {
      if (mounted) AppSnack.show(context, AppError.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(linksProvider);
    final selected = ref.watch(effectiveSelectedChildProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.navApps),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(child: _buildBody(context, linksAsync, selected)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncValue<List<Link>> linksAsync,
    Link? selected,
  ) {
    final links = linksAsync.hasValue ? linksAsync.value : null;
    if (linksAsync.isLoading && links == null) {
      return const _AppsLoading();
    }
    if (linksAsync.hasError && links == null) {
      return ErrorView(
        message: AppError.from(linksAsync.error!).message,
        onRetry: () => ref.invalidate(linksProvider),
      );
    }
    if (links == null || links.isEmpty || selected == null) {
      return EmptyState(
        icon: Icons.apps_outlined,
        title: Strings.parentEmptyTitle,
        message: Strings.parentEmptyBody,
        actionLabel: Strings.parentAddChild,
        onAction: () => context.push(Routes.parentPair),
      );
    }

    final appsAsync = ref.watch(installedAppsProvider(selected.childId));
    final limitsAsync = ref.watch(appLimitsProvider(selected.childId));
    final usageAsync = ref.watch(todayUsageProvider(selected.childId));

    final apps = appsAsync.hasValue ? appsAsync.value : null;
    final limits = limitsAsync.hasValue ? limitsAsync.value : null;
    final usage = usageAsync.hasValue ? usageAsync.value : null;

    if (appsAsync.isLoading && apps == null) {
      return const _AppsLoading();
    }
    if (appsAsync.hasError && apps == null) {
      return ErrorView(
        message: AppError.from(appsAsync.error!).message,
        onRetry: () => ref.invalidate(installedAppsProvider(selected.childId)),
      );
    }

    final entries = buildAppEntries(
      apps: apps ?? const <InstalledApp>[],
      usage: usage ?? const <UsageItem>[],
      limits: limits ?? const <AppLimit>[],
      query: _query,
      filter: _filter,
      showSystemApps: _showSystem,
    );

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(installedAppsProvider(selected.childId));
        ref.invalidate(appLimitsProvider(selected.childId));
        ref.invalidate(todayUsageProvider(selected.childId));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.s8),
                Text(
                  selected.childName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title,
                ),
                if (links.length > 1) ...[
                  const SizedBox(height: AppSpace.s12),
                  ChildSwitcher(
                    links: links,
                    selectedChildId: selected.childId,
                    onSelect: (id) =>
                        ref.read(selectedChildIdProvider.notifier).select(id),
                  ),
                ],
                const SizedBox(height: AppSpace.cardGap),
                AppField(
                  label: Strings.appsSearchLabel,
                  hint: Strings.appsSearchHint,
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          tooltip: Strings.appsClearSearch,
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpace.s12),
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    _FilterChip(
                      label: Strings.appsFilterAll,
                      selected: _filter == AppsFilter.all,
                      onTap: () => setState(() => _filter = AppsFilter.all),
                    ),
                    _FilterChip(
                      label: Strings.appsFilterWithLimits,
                      selected: _filter == AppsFilter.withLimits,
                      onTap: () =>
                          setState(() => _filter = AppsFilter.withLimits),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
                Row(
                  children: [
                    const Expanded(
                      child: Text(Strings.appsShowSystem, style: AppText.body),
                    ),
                    AppToggle(
                      value: _showSystem,
                      onChanged: (v) => setState(() => _showSystem = v),
                      label: Strings.appsShowSystem,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.cardGap),
                if (apps == null || apps.isEmpty)
                  EmptyState(
                    icon: Icons.phone_android_outlined,
                    title: Strings.appsWaitingTitle,
                    message: Strings.appsWaitingBody(selected.childName),
                  )
                else if (entries.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_outlined,
                    title: Strings.appsNoMatchesTitle,
                    message: Strings.appsNoMatchesBody,
                  )
                else
                  AppCard(
                    radius: AppRadius.list,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < entries.length; i++)
                          LimitRowCard(
                            appName: entries[i].app.appName,
                            package: entries[i].app.package,
                            usedSeconds: entries[i].usedSeconds,
                            limit: entries[i].limit,
                            showDivider: i < entries.length - 1,
                            onTap: () => _openEditor(selected, entries[i]),
                            onToggle: (v) => _onToggle(selected, entries[i], v),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpace.s24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

class _AppsLoading extends StatelessWidget {
  const _AppsLoading();

  @override
  Widget build(BuildContext context) {
    return const ContentWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppSpace.s16),
          LoadingSkeleton(height: AppSize.inputH, radius: AppRadius.input),
          SizedBox(height: AppSpace.cardGap),
          LoadingSkeleton(
            height: AppSize.listSkeletonH,
            radius: AppRadius.list,
          ),
        ],
      ),
    );
  }
}
