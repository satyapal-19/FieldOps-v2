import 'dart:math';

/// One map tile (standard XYZ address).
typedef TileKey = ({int z, int x, int y});

/// Every tile of zoom [z] touching [box], given as [west, south, east, north].
List<TileKey> tilesInBox(List<double> box, int z) {
  final n = 1 << z;
  int column(double lon) => (((lon + 180) / 360) * n).floor().clamp(0, n - 1);
  int row(double lat) {
    final s = sin(lat * pi / 180);
    return ((0.5 - log((1 + s) / (1 - s)) / (4 * pi)) * n).floor().clamp(0, n - 1);
  }

  return [
    for (var x = column(box[0]); x <= column(box[2]); x++)
      for (var y = row(box[3]); y <= row(box[1]); y++) (z: z, x: x, y: y),
  ];
}

/// What a phone keeps for use without a network (pure): the whole pack area up
/// to [overviewMaxZoom], and full detail for its wards plus a margin of about
/// 500 m. When wards would exceed [maxTiles], the most detailed zooms are left out.
List<TileKey> planOfflineTiles({
  required List<double> packBounds,
  required int minZoom,
  required int maxZoom,
  required List<List<double>> wardBoxes,
  int overviewMaxZoom = 15,
  double wardMargin = 0.005,
  int maxTiles = 3000,
}) {
  final plan = <TileKey>{
    for (var z = minZoom; z <= min(overviewMaxZoom, maxZoom); z++) ...tilesInBox(packBounds, z),
  };
  final clipped = <List<double>>[];
  for (final b in wardBoxes) {
    final west = max(b[0] - wardMargin, packBounds[0]);
    final south = max(b[1] - wardMargin, packBounds[1]);
    final east = min(b[2] + wardMargin, packBounds[2]);
    final north = min(b[3] + wardMargin, packBounds[3]);
    if (west < east && south < north) clipped.add([west, south, east, north]);
  }
  for (var z = max(minZoom, overviewMaxZoom + 1); z <= maxZoom; z++) {
    final level = {for (final b in clipped) ...tilesInBox(b, z)};
    if (plan.length + level.length > maxTiles) break;
    plan.addAll(level);
  }
  return plan.toList();
}
