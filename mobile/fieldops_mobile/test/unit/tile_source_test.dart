import 'package:fieldops_mobile/features/map/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const api = 'https://fieldops.example';

  test('a TILE_URL define wins over everything', () {
    final s = TileSource.resolve(
      override: 'https://own/{z}/{x}/{y}.png',
      apiBaseUrl: api,
      packAvailable: true,
      minZoom: 12,
    );
    expect(s.url, 'https://own/{z}/{x}/{y}.png');
    expect(s.minZoom, isNull);
  });

  test('uses the server pack with its zooms and bounds when installed', () {
    final s = TileSource.resolve(
      override: '',
      apiBaseUrl: api,
      packAvailable: true,
      minZoom: 12,
      maxZoom: 18,
      bounds: [74.5, 16.76, 74.72, 16.93],
    );
    expect(s.url, '$api/api/v1/tiles/{z}/{x}/{y}.png');
    expect(s.minZoom, 12);
    expect(s.maxZoom, 18);
    expect(s.bounds, [74.5, 16.76, 74.72, 16.93]);
    expect(s.isPack, isTrue);
  });

  test('only our own pack may be pre-downloaded', () {
    expect(TileSource.resolve(override: 'https://own/{z}/{x}/{y}.png', apiBaseUrl: api, packAvailable: true).isPack, isFalse);
    expect(TileSource.resolve(override: '', apiBaseUrl: api, packAvailable: false).isPack, isFalse);
  });

  test('ignores malformed bounds', () {
    final s = TileSource.resolve(override: '', apiBaseUrl: api, packAvailable: true, bounds: [1, 2]);
    expect(s.bounds, isNull);
  });

  for (final (label, available, base) in [
    ('no pack installed', false, api),
    ('manifest unreadable', null, api),
    ('no API configured', true, ''),
  ]) {
    test('falls back to public OSM: $label', () {
      final s = TileSource.resolve(override: '', apiBaseUrl: base, packAvailable: available);
      expect(s.url, TileSource.publicUrl);
    });
  }
}
