import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/models/app_error.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../data/models/location_point.dart';
import '../providers/location_providers.dart';
import '../widgets/location_widgets.dart';
import '../widgets/map_card.dart';
import '../widgets/map_view.dart';

class LocationHistoryScreen extends ConsumerStatefulWidget {
  const LocationHistoryScreen({super.key});

  @override
  ConsumerState<LocationHistoryScreen> createState() =>
      _LocationHistoryScreenState();
}

class _LocationHistoryScreenState extends ConsumerState<LocationHistoryScreen> {
  final MapViewController _mapController = MapViewController();
  int? _selectedPointIndex;

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(effectiveSelectedChildProvider);
    final range = ref.watch(selectedHistoryRangeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(Strings.locationHistoryTitle),
      ),
      body: SafeArea(
        child: child == null
            ? const EmptyState(
                icon: Icons.history_outlined,
                title: Strings.parentEmptyTitle,
                message: Strings.parentEmptyBody,
              )
            : _HistoryBody(
                childId: child.childId,
                range: range,
                mapController: _mapController,
                selectedIndex: _selectedPointIndex,
                onSelectRange: (r) {
                  setState(() => _selectedPointIndex = null);
                  ref.read(selectedHistoryRangeProvider.notifier).select(r);
                },
                onSelectPoint: (index, point) {
                  setState(() => _selectedPointIndex = index);
                  _mapController.centerOn(
                    MapCoord(point.lat, point.lng),
                    zoom: 16,
                  );
                },
              ),
      ),
    );
  }
}

class _HistoryBody extends ConsumerWidget {
  const _HistoryBody({
    required this.childId,
    required this.range,
    required this.mapController,
    required this.selectedIndex,
    required this.onSelectRange,
    required this.onSelectPoint,
  });

  final String childId;
  final HistoryRange range;
  final MapViewController mapController;
  final int? selectedIndex;
  final ValueChanged<HistoryRange> onSelectRange;
  final void Function(int index, LocationPoint point) onSelectPoint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (childId: childId, range: range);
    final historyAsync = ref.watch(locationHistoryProvider(query));
    final points = historyAsync.hasValue ? historyAsync.value : null;

    return ListView(
      children: [
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s8),
              LocationRangeChips(selected: range, onSelect: onSelectRange),
              const SizedBox(height: AppSpace.cardGap),
              if (historyAsync.isLoading && points == null) ...[
                const LoadingSkeleton(
                  height: AppSize.mapHistoryH,
                  radius: AppRadius.large,
                ),
                const SizedBox(height: AppSpace.cardGap),
                const LoadingSkeleton(
                  height: AppSize.listSkeletonH,
                  radius: AppRadius.list,
                ),
              ] else if (historyAsync.hasError && points == null)
                ErrorView(
                  message: AppError.from(historyAsync.error!).message,
                  onRetry: () => ref.invalidate(locationHistoryProvider(query)),
                )
              else if (points == null || points.isEmpty)
                const EmptyState(
                  icon: Icons.route_outlined,
                  title: Strings.locationHistoryEmptyTitle,
                  message: Strings.locationHistoryEmptyBody,
                )
              else
                ..._buildHistoryContent(points),
              const SizedBox(height: AppSpace.s24),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildHistoryContent(List<LocationPoint> points) {
    final coords = [for (final p in points) MapCoord(p.lat, p.lng)];
    final reversed = points.reversed.toList();

    return [
      MapCard(
        key: ValueKey('hist_${childId}_${range.name}'),
        height: AppSize.mapHistoryH,
        controller: mapController,
        onRecenter: () => mapController.centerOn(coords.last, zoom: 15),
        config: MapViewConfig(
          center: coords.last,
          zoom: 14,
          startMarker: coords.first,
          endMarker: coords.last,
          polyline: coords,
          controller: mapController,
        ),
      ),
      const SizedBox(height: AppSpace.cardGap),
      AppCard(
        radius: AppRadius.list,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < reversed.length; i++)
              LocationHistoryRow(
                point: reversed[i],
                selected: selectedIndex == i,
                showDivider: i < reversed.length - 1,
                onTap: () => onSelectPoint(i, reversed[i]),
              ),
          ],
        ),
      ),
    ];
  }
}
