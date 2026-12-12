import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../dashboard/data/models/device_status.dart';
import '../../../dashboard/domain/week_summary.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../dashboard/presentation/widgets/child_switcher.dart';
import '../../../pairing/data/models/link.dart';
import '../../../pairing/presentation/providers/pairing_providers.dart';
import '../../domain/location_policy.dart';
import '../providers/location_providers.dart';
import '../widgets/location_widgets.dart';
import '../widgets/map_card.dart';
import '../widgets/map_view.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final MapViewController _mapController = MapViewController();

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(linksProvider);
    final selected = ref.watch(effectiveSelectedChildProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.navLocation),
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
      return const LocationLoadingSkeletons();
    }
    if (linksAsync.hasError && links == null) {
      return ErrorView(
        message: AppError.from(linksAsync.error!).message,
        onRetry: () => ref.invalidate(linksProvider),
      );
    }
    if (links == null || links.isEmpty || selected == null) {
      return EmptyState(
        icon: Icons.location_on_outlined,
        title: Strings.parentEmptyTitle,
        message: Strings.parentEmptyBody,
        actionLabel: Strings.parentAddChild,
        onAction: () => context.push(Routes.parentPair),
      );
    }

    final now = ref.watch(clockProvider)();
    final statusAsync = ref.watch(deviceStatusProvider(selected.childId));
    final status = statusAsync.hasValue ? statusAsync.value : null;

    if (statusAsync.isLoading && status == null) {
      return const LocationLoadingSkeletons();
    }
    if (statusAsync.hasError && status == null) {
      return ErrorView(
        message: AppError.from(statusAsync.error!).message,
        onRetry: () => ref.invalidate(deviceStatusProvider(selected.childId)),
      );
    }

    final online = isDeviceOnline(status?.lastSeen, now: now);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(deviceStatusProvider(selected.childId));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.s8),
                LocationHeader(
                  childName: selected.childName,
                  online: online,
                  lastSeen: status?.lastSeen,
                  now: now,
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
                if (status == null || !status.hasLocation)
                  EmptyState(
                    icon: Icons.location_searching_outlined,
                    title: Strings.locationWaitingTitle,
                    message: Strings.locationWaitingBody(selected.childName),
                  )
                else
                  _LocationDataSection(
                    child: selected,
                    status: status,
                    online: online,
                    now: now,
                    mapController: _mapController,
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

class _LocationDataSection extends ConsumerWidget {
  const _LocationDataSection({
    required this.child,
    required this.status,
    required this.online,
    required this.now,
    required this.mapController,
  });

  final Link child;
  final DeviceStatus status;
  final bool online;
  final DateTime now;
  final MapViewController mapController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coord = MapCoord(status.lat!, status.lng!);
    final stale = LocationPolicy.isLocationStale(
      locAt: status.locAt,
      deviceOnline: online,
      now: now,
    );
    final addressAsync = ref.watch(
      addressForCoordsProvider(coordKey(status.lat!, status.lng!)),
    );
    final address = addressAsync.hasValue ? addressAsync.value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!online) ...[
          LocationNoticeBanner(
            icon: Icons.phonelink_off_outlined,
            text:
                '${Strings.phoneIsOffline} · ${formatLastSeen(status.lastSeen, now: now)}',
            color: AppColors.surface,
            foreground: AppColors.muted,
            borderColor: AppColors.line,
          ),
          const SizedBox(height: AppSpace.cardGap),
        ] else if (stale) ...[
          LocationNoticeBanner(
            icon: Icons.location_off_outlined,
            text: Strings.locationStaleMessage(child.childName),
            color: AppColors.accent,
            foreground: AppColors.ink,
          ),
          const SizedBox(height: AppSpace.cardGap),
        ],
        MapCard(
          key: ValueKey('loc_map_${child.childId}'),
          controller: mapController,
          onRecenter: () => mapController.centerOn(coord, zoom: 15),
          config: MapViewConfig(
            center: coord,
            zoom: 15,
            marker: coord,
            accuracyMeters: status.accuracy,
            controller: mapController,
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (address != null && address.isNotEmpty) ...[
                Text(address, style: AppText.bodyL),
                const SizedBox(height: AppSpace.s8),
              ],
              Text(
                updatedAgo(status.locAt!, now: now),
                style: AppText.captionBold.copyWith(color: AppColors.inkSoft),
              ),
              if (status.accuracy != null) ...[
                const SizedBox(height: AppSpace.s4),
                Text(
                  Strings.locationAccuracy(status.accuracy!.round()),
                  style: AppText.caption,
                ),
              ],
              const SizedBox(height: AppSpace.s16),
              SecondaryButton(
                label: Strings.locationHistoryButton,
                onPressed: () => context.push(Routes.parentLocationHistory),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
