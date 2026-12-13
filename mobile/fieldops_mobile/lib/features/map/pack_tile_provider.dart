import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';

import 'tile_area.dart';
import 'tile_store.dart';

/// Gives the map its tiles from [TileStore] (the phone first, then our server).
class PackTileProvider extends TileProvider {
  PackTileProvider(this.store);

  final TileStore store;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      _PackTileImage(store, (z: coordinates.z, x: coordinates.x, y: coordinates.y));
}

class _PackTileImage extends ImageProvider<_PackTileImage> {
  const _PackTileImage(this.store, this.tile);

  final TileStore store;
  final TileKey tile;

  @override
  Future<_PackTileImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_PackTileImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    try {
      final bytes = await store.tile(tile);
      if (bytes == null) throw StateError('Tile $tile is not in the pack');
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (_) {
      // Not kept as a failure, so the tile can load once the network is back.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is _PackTileImage && other.tile == tile && identical(other.store, store);

  @override
  int get hashCode => Object.hash(store, tile);
}
