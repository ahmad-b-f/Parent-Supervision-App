import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/device_status.dart';
import '../../domain/week_summary.dart';

class CurrentAppCard extends StatelessWidget {
  const CurrentAppCard({
    super.key,
    required this.status,
    required this.isOnline,
    required this.now,
  });

  final DeviceStatus status;
  final bool isOnline;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final pkg = status.currentPackage;
    final hasApp = isOnline && pkg != null && pkg.isNotEmpty;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(Strings.openRightNow, style: AppText.caption),
          const SizedBox(height: AppSpace.s12),
          if (!isOnline)
            _OfflineRow(lastSeen: status.lastSeen, now: now)
          else if (!hasApp)
            const _HomeScreenRow()
          else
            _RunningAppRow(
              pkg: pkg,
              appName: (status.currentAppName ?? '').trim().isNotEmpty
                  ? status.currentAppName!
                  : readablePackageName(pkg),
              since: status.currentAppSince,
              now: now,
            ),
        ],
      ),
    );
  }
}

class _OfflineRow extends StatelessWidget {
  const _OfflineRow({required this.lastSeen, required this.now});

  final DateTime? lastSeen;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.phonelink_off_outlined,
          size: AppSize.iconCard,
          color: AppColors.muted,
        ),
        const SizedBox(width: AppSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Strings.phoneIsOffline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyBold.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: AppSpace.s4),
              Text(
                formatLastSeen(lastSeen, now: now),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeScreenRow extends StatelessWidget {
  const _HomeScreenRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(
          Icons.home_outlined,
          size: AppSize.iconCard,
          color: AppColors.primary,
        ),
        SizedBox(width: AppSpace.s12),
        Expanded(
          child: Text(
            Strings.onHomeScreen,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyL,
          ),
        ),
      ],
    );
  }
}

class _RunningAppRow extends StatelessWidget {
  const _RunningAppRow({
    required this.pkg,
    required this.appName,
    required this.since,
    required this.now,
  });

  final String pkg;
  final String appName;
  final DateTime? since;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final openSince = since;
    return Row(
      children: [
        AppAvatar(name: appName, pkg: pkg, size: AppSize.avatarCard),
        const SizedBox(width: AppSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyL,
              ),
              if (openSince != null) ...[
                const SizedBox(height: AppSpace.s4),
                Text(
                  formatOpenFor(openSince, now: now),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
