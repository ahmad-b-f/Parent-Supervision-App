import 'package:flutter/material.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import 'map_view.dart';

class MapCard extends StatelessWidget {
  const MapCard({
    super.key,
    required this.config,
    required this.controller,
    required this.onRecenter,
    this.height = AppSize.mapCardH,
  });

  final MapViewConfig config;
  final MapViewController controller;
  final VoidCallback onRecenter;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.line,
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(color: AppColors.line, width: AppSize.borderThin),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: MapView(config: config)),
            Positioned(
              top: AppSpace.s12,
              right: AppSpace.s12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MapActionButton(
                    icon: Icons.my_location_outlined,
                    tooltip: Strings.locationRecenter,
                    onPressed: onRecenter,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  _MapActionButton(
                    icon: Icons.add_rounded,
                    tooltip: Strings.locationZoomIn,
                    onPressed: controller.zoomIn,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  _MapActionButton(
                    icon: Icons.remove_rounded,
                    tooltip: Strings.locationZoomOut,
                    onPressed: controller.zoomOut,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size(AppSize.touch, AppSize.touch),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: const BorderSide(
            color: AppColors.line,
            width: AppSize.borderThin,
          ),
        ),
      ),
      icon: Icon(icon, size: AppSize.iconNav),
    );
  }
}
