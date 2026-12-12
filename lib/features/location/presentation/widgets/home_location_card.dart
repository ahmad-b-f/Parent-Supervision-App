import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../dashboard/data/models/device_status.dart';
import '../providers/location_providers.dart';
import 'map_view.dart';

class HomeLocationCard extends ConsumerWidget {
  const HomeLocationCard({
    super.key,
    required this.status,
    required this.now,
    required this.onTap,
  });

  final DeviceStatus status;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!status.hasLocation) {
      return AppCard(
        onTap: onTap,
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: AppSize.iconCard,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(Strings.locationCardLabel, style: AppText.caption),
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    Strings.locationCardWaiting,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyBold.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: AppSize.iconNav,
              color: AppColors.muted,
            ),
          ],
        ),
      );
    }

    final coord = MapCoord(status.lat!, status.lng!);
    final addressAsync = ref.watch(
      addressForCoordsProvider(coordKey(status.lat!, status.lng!)),
    );
    final address = addressAsync.hasValue ? addressAsync.value : null;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppSize.mapThumbH,
            child: MapView(
              key: ValueKey('thumb_${status.childId}'),
              config: MapViewConfig(
                center: coord,
                zoom: 15,
                marker: coord,
                accuracyMeters: status.accuracy,
                interactive: false,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s16),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: AppSize.iconNav,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        address != null && address.isNotEmpty
                            ? address
                            : Strings.locationCardTapHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyL,
                      ),
                      const SizedBox(height: AppSpace.s4),
                      Text(
                        updatedAgo(status.locAt!, now: now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: AppSize.iconNav,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
