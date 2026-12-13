import 'dart:io';
import 'dart:typed_data';

import 'package:fieldops_mobile/features/map/tile_area.dart';
import 'package:fieldops_mobile/features/map/tile_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pack = [74.5, 16.76, 74.72, 16.93];
  const ward = [74.58, 16.84, 74.59, 16.85];
  final png = Uint8List.fromList([1, 2, 3]);

  group('planOfflineTiles', () {
    // The per-zoom counts of the pack really built (28,046 tiles): phone and pack must agree.
    for (final (z, count) in [(12, 12), (13, 30), (14, 99), (15, 357), (16, 1353), (17, 5265)]) {
      test('zoom $z covers the same $count tiles as the pack', () {
        expect(tilesInBox(pack, z).length, count);
      });
    }

    test('overview only, when no ward is known', () {
      final plan = planOfflineTiles(packBounds: pack, minZoom: 12, maxZoom: 18, wardBoxes: const []);
      expect(plan.length, 498);
      expect(plan.every((t) => t.z <= 15), isTrue);
    });

    test('adds a ward in detail up to the pack maximum', () {
      final plan = planOfflineTiles(packBounds: pack, minZoom: 12, maxZoom: 18, wardBoxes: const [ward]);
      expect(plan.map((t) => t.z).reduce((a, b) => a > b ? a : b), 18);
      expect(plan.length, lessThan(3000));
      expect(plan.length, plan.toSet().length);
    });

    test('ignores a ward outside the pack', () {
      final plan = planOfflineTiles(packBounds: pack, minZoom: 12, maxZoom: 18, wardBoxes: const [
        [75.29, 17.68, 75.33, 17.72],
      ]);
      expect(plan.length, 498);
    });

    test('leaves out the most detailed zoom of a very large ward', () {
      final plan = planOfflineTiles(packBounds: pack, minZoom: 12, maxZoom: 18, wardBoxes: const [pack]);
      expect(plan.length, lessThanOrEqualTo(3000));
      expect(plan.any((t) => t.z == 18), isFalse);
    });
  });

  group('TileStore', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('tiles'));
    tearDown(() => dir.deleteSync(recursive: true));
    const a = (z: 16, x: 1, y: 2);
    const b = (z: 16, x: 1, y: 3);
    const info = TilePackInfo(minZoom: 12, maxZoom: 18, bounds: pack, builtAt: 'v1');

    test('fetches once, then serves the tile with no network', () async {
      var calls = 0;
      final online = TileStore(dir, (_) async {
        calls++;
        return png;
      });
      expect(await online.tile(a), png);
      expect(await online.tile(a), png);
      expect(calls, 1);
      final offline = TileStore(dir, (_) => throw const SocketException('no network'));
      expect(await offline.tile(a), png);
      await expectLater(offline.tile(b), throwsA(isA<SocketException>()));
    });

    test('a tile not in the pack is null and not saved', () async {
      final store = TileStore(dir, (_) async => null);
      expect(await store.tile(a), isNull);
      expect(await store.prefetch(const [a]), 0);
      expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
    });

    test('prefetch skips saved tiles and leaves no temporary files', () async {
      final fetched = <TileKey>[];
      final store = TileStore(dir, (t) async {
        fetched.add(t);
        return png;
      });
      await store.tile(a);
      fetched.clear();
      expect(await store.prefetch(const [a, b]), 1);
      expect(fetched, [b]);
      expect(await store.prefetch(const [a, b]), 0);
      final names = dir.listSync(recursive: true).whereType<File>().map((f) => f.path);
      expect(names.where((n) => n.endsWith('.tmp')), isEmpty);
    });

    test('prefetch stops soon when the network is gone', () async {
      var calls = 0;
      final store = TileStore(dir, (_) async {
        calls++;
        throw const SocketException('no network');
      });
      final tiles = [for (var y = 0; y < 500; y++) (z: 16, x: 1, y: y)];
      expect(await store.prefetch(tiles), 0);
      expect(calls, lessThan(15));
    });

    test('the pack description survives, and damaged data means no pack', () async {
      final store = TileStore(dir, (_) async => png);
      expect(await store.savedPack(), isNull);
      await store.usePack(info);
      final saved = await store.savedPack();
      expect(saved?.maxZoom, 18);
      expect(saved?.bounds, pack);
      File('${dir.path}/pack.json').writeAsStringSync('{broken');
      expect(await store.savedPack(), isNull);
    });

    test('a rebuilt pack replaces the saved tiles; the same pack keeps them', () async {
      final store = TileStore(dir, (_) async => png);
      await store.usePack(info);
      await store.tile(a);
      await store.usePack(info);
      expect(File('${dir.path}/16/1/2.png').existsSync(), isTrue);
      await store.usePack(const TilePackInfo(minZoom: 12, maxZoom: 18, bounds: pack, builtAt: 'v2'));
      expect(File('${dir.path}/16/1/2.png').existsSync(), isFalse);
      expect((await store.savedPack())?.builtAt, 'v2');
    });
  });
}
