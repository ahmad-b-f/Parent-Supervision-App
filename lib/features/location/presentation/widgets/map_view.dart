import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../providers/location_providers.dart';

class MapCoord {
  const MapCoord(this.lat, this.lng);

  final double lat;
  final double lng;

  LatLng toLatLng() => LatLng(lat, lng);
}

class MapViewConfig {
  const MapViewConfig({
    required this.center,
    this.zoom = 15,
    this.accuracyMeters,
    this.marker,
    this.startMarker,
    this.endMarker,
    this.polyline = const [],
    this.interactive = true,
    this.controller,
  });

  final MapCoord center;
  final double zoom;
  final double? accuracyMeters;
  final MapCoord? marker;
  final MapCoord? startMarker;
  final MapCoord? endMarker;
  final List<MapCoord> polyline;
  final bool interactive;
  final MapViewController? controller;
}

class MapViewController {
  MapCoord? lastCenter;
  double? lastZoom;
  void Function(MapCoord coord, double? zoom)? _moveHandler;
  void Function(double delta)? _zoomHandler;

  void centerOn(MapCoord coord, {double? zoom}) {
    lastCenter = coord;
    if (zoom != null) lastZoom = zoom;
    _moveHandler?.call(coord, zoom);
  }

  void zoomIn() => _zoomHandler?.call(1);

  void zoomOut() => _zoomHandler?.call(-1);
}

class MapView extends ConsumerWidget {
  const MapView({super.key, required this.config});

  final MapViewConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrideBuilder = ref.watch(mapViewBuilderProvider);
    if (overrideBuilder != null) {
      return overrideBuilder(context, config);
    }
    return _OsmMapView(config: config);
  }
}

class _OsmMapView extends StatefulWidget {
  const _OsmMapView({required this.config});

  final MapViewConfig config;

  @override
  State<_OsmMapView> createState() => _OsmMapViewState();
}

class _OsmMapViewState extends State<_OsmMapView> {
  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgent = 'com.safescreen.safescreen';
  static const _minZoom = 3.0;
  static const _maxZoom = 18.0;

  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _attach(widget.config.controller);
  }

  @override
  void didUpdateWidget(covariant _OsmMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.controller != widget.config.controller) {
      _detach(oldWidget.config.controller);
      _attach(widget.config.controller);
    }
  }

  @override
  void dispose() {
    _detach(widget.config.controller);
    _mapController.dispose();
    super.dispose();
  }

  void _attach(MapViewController? controller) {
    if (controller == null) return;
    controller._moveHandler = _move;
    controller._zoomHandler = _zoomBy;
  }

  void _detach(MapViewController? controller) {
    if (controller == null) return;
    if (controller._moveHandler == _move) controller._moveHandler = null;
    if (controller._zoomHandler == _zoomBy) controller._zoomHandler = null;
  }

  void _move(MapCoord coord, double? zoom) {
    if (!mounted) return;
    final targetZoom = (zoom ?? _mapController.camera.zoom).clamp(
      _minZoom,
      _maxZoom,
    );
    _mapController.move(coord.toLatLng(), targetZoom);
  }

  void _zoomBy(double delta) {
    if (!mounted) return;
    final cam = _mapController.camera;
    final next = (cam.zoom + delta).clamp(_minZoom, _maxZoom);
    _mapController.move(cam.center, next);
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final markers = <Marker>[
      if (cfg.startMarker != null)
        Marker(
          point: cfg.startMarker!.toLatLng(),
          width: AppSize.mapEndDot,
          height: AppSize.mapEndDot,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryDeep,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.surface,
                width: AppSize.borderBold,
              ),
            ),
          ),
        ),
      if (cfg.endMarker != null)
        Marker(
          point: cfg.endMarker!.toLatLng(),
          width: AppSize.mapPinSize,
          height: AppSize.mapPinSize,
          child: const Icon(
            Icons.location_on_rounded,
            size: AppSize.mapPinSize,
            color: AppColors.accent,
          ),
        ),
      if (cfg.marker != null)
        Marker(
          point: cfg.marker!.toLatLng(),
          width: AppSize.mapPinSize,
          height: AppSize.mapPinSize,
          child: const Icon(
            Icons.location_on_rounded,
            size: AppSize.mapPinSize,
            color: AppColors.accent,
          ),
        ),
    ];

    final map = FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: cfg.center.toLatLng(),
        initialZoom: cfg.zoom,
        minZoom: _minZoom,
        maxZoom: _maxZoom,
        interactionOptions: cfg.interactive
            ? const InteractionOptions()
            : const InteractionOptions(flags: InteractiveFlag.none),
      ),
      children: [
        TileLayer(urlTemplate: _tileUrl, userAgentPackageName: _userAgent),
        if (cfg.accuracyMeters != null &&
            cfg.accuracyMeters! > 0 &&
            cfg.marker != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: cfg.marker!.toLatLng(),
                radius: cfg.accuracyMeters!,
                useRadiusInMeter: true,
                color: AppColors.primaryTint.withValues(alpha: 0.45),
                borderColor: AppColors.primary,
                borderStrokeWidth: AppSize.border,
              ),
            ],
          ),
        if (cfg.polyline.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [for (final p in cfg.polyline) p.toLatLng()],
                color: AppColors.primary,
                strokeWidth: AppSize.polylineWidth,
              ),
            ],
          ),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
      ],
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (cfg.interactive) map else IgnorePointer(child: map),
        Positioned(
          right: AppSpace.s8,
          bottom: AppSpace.s8,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s8,
              vertical: AppSpace.s4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Text(
              Strings.locationAttribution,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.tiny.copyWith(color: AppColors.inkSoft),
            ),
          ),
        ),
      ],
    );
  }
}
