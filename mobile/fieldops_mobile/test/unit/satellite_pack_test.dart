import 'dart:convert';
import 'dart:io';

import 'package:fieldops_mobile/features/map/satellite_pack.dart';
import 'package:fieldops_mobile/features/map/tile_area.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = jsonDecode(File('assets/satellite/manifest.json').readAsStringSync());
  final pack = SatellitePack.fromJson(manifest)!;

  test('every tile the map can ask for is in the app', () {
    expect(pack.areas, isNotEmpty);
    for (final area in pack.areas) {
      for (var z = pack.minZoom; z <= pack.maxZoom; z++) {
        for (final t in tilesInBox(area, z)) {
          final path = SatellitePack.tileAsset
              .replaceAll('{z}', '${t.z}')
              .replaceAll('{x}', '${t.x}')
              .replaceAll('{y}', '${t.y}');
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
    }
  });

  test('covers all of SMKMC and the field-test ward', () {
    bool covered(double lat, double lng) =>
        pack.areas.any((a) => lng >= a[0] && lng <= a[2] && lat >= a[1] && lat <= a[3]);
    expect(covered(16.862, 74.531), isTrue); // Sangliwadi
    expect(covered(16.790, 74.634), isTrue); // Krishna Ghat
    expect(covered(17.7001, 75.3114), isTrue); // Chincholi Bhose
  });

  test('credits Copernicus, as its licence asks', () {
    expect(pack.attribution, contains('modified Copernicus Sentinel data'));
  });

  test('the pictures stay small enough to ship', () {
    final bytes = Directory('assets/satellite').listSync().whereType<File>().fold(0, (n, f) => n + f.lengthSync());
    expect(bytes, lessThan(15 * 1024 * 1024));
  });

  test('a broken or missing manifest means no satellite view, not a crash', () {
    expect(SatellitePack.fromJson(null), isNull);
    expect(SatellitePack.fromJson({'minZoom': 11}), isNull);
  });
}
