import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'tile_area.dart';

/// Fetches one tile from the server; null when the pack does not have it.
/// Throws when the server cannot be reached.
typedef TileFetcher = Future<Uint8List?> Function(TileKey tile);

/// The pack's description, kept on the phone so the map works when the server
/// cannot be reached.
class TilePackInfo {
  const TilePackInfo({required this.minZoom, required this.maxZoom, required this.bounds, this.builtAt});

  final int minZoom;
  final int maxZoom;
  final List<double> bounds;
  final String? builtAt;

  Map<String, Object?> toJson() =>
      {'minZoom': minZoom, 'maxZoom': maxZoom, 'bounds': bounds, 'builtAt': builtAt};

  /// Null for anything unusable, so a damaged file only means "no saved pack".
  static TilePackInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final (min, max, bounds) = (json['minZoom'], json['maxZoom'], json['bounds']);
    if (min is! num || max is! num || bounds is! List || bounds.length != 4 || bounds.any((v) => v is! num)) {
      return null;
    }
    return TilePackInfo(
      minZoom: min.toInt(),
      maxZoom: max.toInt(),
      bounds: bounds.map((v) => (v as num).toDouble()).toList(),
      builtAt: json['builtAt'] as String?,
    );
  }
}

/// Map tiles on the phone's own storage: a tile comes from here first, and any
/// tile fetched from the server stays here. No personal data: the tiles are the
/// same public map for everyone, so they survive logout.
class TileStore {
  TileStore(this.root, this.fetch);

  final Directory root;
  final TileFetcher fetch;
  bool _prefetching = false;

  /// Consecutive network failures after which a pre-download stops for now.
  static const _giveUpAfter = 5;

  File get _infoFile => File('${root.path}/pack.json');

  File _file(TileKey t) => File('${root.path}/${t.z}/${t.x}/${t.y}.png');

  /// The pack saved on this phone, if any.
  Future<TilePackInfo?> savedPack() async {
    try {
      return TilePackInfo.fromJson(jsonDecode(await _infoFile.readAsString()));
    } catch (_) {
      return null;
    }
  }

  /// Records the server's current pack. A rebuilt pack replaces the saved tiles,
  /// so the phone never mixes two versions of the map.
  Future<void> usePack(TilePackInfo info) async {
    final saved = await savedPack();
    if (saved != null && saved.builtAt != info.builtAt && await root.exists()) {
      await root.delete(recursive: true);
    }
    await root.create(recursive: true);
    await _infoFile.writeAsString(jsonEncode(info.toJson()));
  }

  /// The tile from the phone, else from the server (and kept). Null when the pack
  /// does not have it; throws when it is not saved and the server is unreachable.
  Future<Uint8List?> tile(TileKey t) async {
    final file = _file(t);
    try {
      return await file.readAsBytes();
    } on FileSystemException {
      final bytes = await fetch(t);
      if (bytes != null) await _save(file, bytes);
      return bytes;
    }
  }

  /// Downloads whatever in [tiles] is not saved yet. Safe to call often: saved
  /// tiles cost no network, a second call during a running one does nothing, and
  /// it stops when the network is gone (the next call carries on). Returns how
  /// many tiles were downloaded.
  Future<int> prefetch(List<TileKey> tiles, {int workers = 4}) async {
    if (_prefetching) return 0;
    _prefetching = true;
    var next = 0;
    var downloaded = 0;
    var failures = 0;
    Future<void> worker() async {
      while (next < tiles.length && failures < _giveUpAfter) {
        final t = tiles[next++];
        final file = _file(t);
        if (await file.exists()) continue;
        try {
          final bytes = await fetch(t);
          failures = 0;
          if (bytes != null) {
            await _save(file, bytes);
            downloaded++;
          }
        } catch (_) {
          failures++;
        }
      }
    }

    try {
      await Future.wait(List.generate(workers, (_) => worker()));
    } finally {
      _prefetching = false;
    }
    return downloaded;
  }

  /// Written to a temporary name first, so an interrupted write never leaves a broken tile.
  Future<void> _save(File file, Uint8List bytes) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.${identityHashCode(bytes)}.tmp');
    await temp.writeAsBytes(bytes, flush: false);
    await temp.rename(file.path);
  }
}
