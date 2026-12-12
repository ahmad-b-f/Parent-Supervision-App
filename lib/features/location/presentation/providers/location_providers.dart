import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/services/supabase_client.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../data/location_repository.dart';
import '../../data/models/location_point.dart';
import '../widgets/map_view.dart';

enum HistoryRange {
  oneHour(Duration(hours: 1), Strings.locationRange1h),
  sixHours(Duration(hours: 6), Strings.locationRange6h),
  twentyFourHours(Duration(hours: 24), Strings.locationRange24h);

  const HistoryRange(this.duration, this.label);

  final Duration duration;
  final String label;
}

typedef ReverseGeocoder = Future<String?> Function(double lat, double lng);
typedef MapViewBuilder = Widget Function(
  BuildContext context,
  MapViewConfig config,
);
typedef CoordKey = ({int latE4, int lngE4});

CoordKey coordKey(double lat, double lng) =>
    (latE4: (lat * 10000).round(), lngE4: (lng * 10000).round());

final locationRepositoryProvider = Provider<LocationRepository?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) return null;
  return SupabaseLocationRepository(client);
});

class HistoryRangeNotifier extends Notifier<HistoryRange> {
  @override
  HistoryRange build() => HistoryRange.sixHours;

  void select(HistoryRange range) {
    state = range;
  }
}

final selectedHistoryRangeProvider =
    NotifierProvider<HistoryRangeNotifier, HistoryRange>(
      HistoryRangeNotifier.new,
    );

final locationHistoryProvider =
    FutureProvider.family<
      List<LocationPoint>,
      ({String childId, HistoryRange range})
    >((ref, args) async {
      final repo = ref.watch(locationRepositoryProvider);
      if (repo == null) return const [];
      final to = ref.read(clockProvider)();
      final from = to.subtract(args.range.duration);
      return repo.getHistory(childId: args.childId, from: from, to: to);
    }, retry: (_, _) => null);

Future<String?> defaultReverseGeocoder(double lat, double lng) async {
  try {
    final marks = await Geocoding().placemarkFromCoordinates(lat, lng);
    if (marks.isEmpty) return null;
    final p = marks.first;
    final parts = <String>[
      if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
      if ((p.subLocality ?? '').trim().isNotEmpty &&
          p.subLocality!.trim() != p.street?.trim())
        p.subLocality!.trim(),
      if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
    ];
    if (parts.isEmpty) return null;
    return parts.join(', ');
  } catch (_) {
    return null;
  }
}

final reverseGeocoderProvider = Provider<ReverseGeocoder>(
  (_) => defaultReverseGeocoder,
);

final addressForCoordsProvider = FutureProvider.family<String?, CoordKey>((
  ref,
  coords,
) async {
  final geocoder = ref.watch(reverseGeocoderProvider);
  return geocoder(coords.latE4 / 10000.0, coords.lngE4 / 10000.0);
}, retry: (_, _) => null);

final mapViewBuilderProvider = Provider<MapViewBuilder?>((_) => null);
