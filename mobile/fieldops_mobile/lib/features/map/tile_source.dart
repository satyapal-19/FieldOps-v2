/// Where the map's tiles come from (pure, tested).
///
/// Order: `--dart-define=TILE_URL=...`, then the offline SMKMC pack on our own
/// server when its manifest says one is installed, then the public OSM server.
class TileSource {
  const TileSource({
    required this.url,
    this.minZoom,
    this.maxZoom,
    this.bounds,
    this.isPack = false,
  });

  final String url;

  /// Our own pack, which the phone may keep and pre-download. Never true for
  /// the public OSM server, whose usage policy forbids pre-downloading.
  final bool isPack;

  /// Zooms the pack holds; the map scales the nearest ones outside this range.
  final int? minZoom;
  final int? maxZoom;

  /// [west, south, east, north] of the pack; nothing is requested outside it.
  final List<double>? bounds;

  static const publicUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Whether any of [points] (latitude, longitude) lies outside this pack, so the
  /// map needs public OSM tiles there too (a trial ward outside SMKMC, say).
  /// False for a non-pack source or a pack without bounds (it covers everything).
  bool misses(Iterable<(double, double)> points) {
    final b = bounds;
    if (!isPack || b == null || b.length != 4) return false;
    final [west, south, east, north] = b;
    return points.any((p) => p.$1 < south || p.$1 > north || p.$2 < west || p.$2 > east);
  }

  /// [packAvailable] is null when the server's manifest could not be read.
  static TileSource resolve({
    required String override,
    required String apiBaseUrl,
    required bool? packAvailable,
    num? minZoom,
    num? maxZoom,
    List<num>? bounds,
  }) {
    if (override.isNotEmpty) return TileSource(url: override);
    if (packAvailable != true || apiBaseUrl.isEmpty) {
      return const TileSource(url: publicUrl);
    }
    return TileSource(
      url: '$apiBaseUrl/api/v1/tiles/{z}/{x}/{y}.png',
      isPack: true,
      minZoom: minZoom?.toInt(),
      maxZoom: maxZoom?.toInt(),
      bounds: bounds != null && bounds.length == 4
          ? bounds.map((v) => v.toDouble()).toList()
          : null,
    );
  }
}
