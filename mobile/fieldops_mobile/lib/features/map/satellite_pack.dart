import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The satellite pictures that ship inside the app (`assets/satellite`, built by
/// `scripts/build-satellite-pack.py`). They work without a network and cost no
/// data. Sentinel-2, 10 m per pixel: good for finding your way, not for houses.
class SatellitePack {
  static const tileAsset = 'assets/satellite/{z}_{x}_{y}.webp';

  final int minZoom;
  final int maxZoom;

  /// Each area as [west, south, east, north].
  final List<List<double>> areas;
  final String attribution;

  /// `YYYY-MM-DD` of the pictures.
  final String taken;

  const SatellitePack({
    required this.minZoom,
    required this.maxZoom,
    required this.areas,
    required this.attribution,
    required this.taken,
  });

  static SatellitePack? fromJson(Object? json) {
    if (json is! Map) return null;
    try {
      return SatellitePack(
        minZoom: json['minZoom'] as int,
        maxZoom: json['maxZoom'] as int,
        areas: [
          for (final a in json['areas'] as List)
            [for (final v in (a as Map)['bounds'] as List) (v as num).toDouble()],
        ],
        attribution: json['attribution'] as String,
        taken: json['taken'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  /// Null when this build carries no pictures: the map then offers no switch.
  static Future<SatellitePack?> load() async {
    try {
      return fromJson(jsonDecode(await rootBundle.loadString('assets/satellite/manifest.json')));
    } catch (e) {
      debugPrint('Satellite pack: $e');
      return null;
    }
  }
}
