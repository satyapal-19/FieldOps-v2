import 'package:fieldops_api/fieldops_api.dart';
import 'package:latlong2/latlong.dart';

import 'geojson.dart';

/// One ward, or the person's office, as the map draws it.
class WardShape {
  final String id;
  final String code;
  final List<List<LatLng>> rings;

  const WardShape({required this.id, required this.code, required this.rings});

  factory WardShape.of(WardDto w) => WardShape(
        id: w.id,
        code: w.code,
        rings: outerRings(w.boundary.toMap().map((k, v) => MapEntry(k, v?.value))),
      );

  factory WardShape.office(OfficeDto o) => WardShape(
        id: o.id,
        code: o.code,
        rings: outerRings(o.premises.toMap().map((k, v) => MapEntry(k, v?.value))),
      );

  bool contains(LatLng p) => rings.any((r) => _inside(r, p));

  Iterable<LatLng> get points => rings.expand((r) => r);

  /// Middle of the boundary's box: where the code is written.
  LatLng get centre {
    final b = boxOf(points)!;
    return LatLng((b.$1.latitude + b.$2.latitude) / 2, (b.$1.longitude + b.$2.longitude) / 2);
  }

  /// Ray casting. Only to choose what the map shows; the server decides attendance.
  static bool _inside(List<LatLng> ring, LatLng p) {
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final (a, b) = (ring[i], ring[j]);
      if ((a.latitude > p.latitude) != (b.latitude > p.latitude) &&
          p.longitude <
              (b.longitude - a.longitude) * (p.latitude - a.latitude) / (b.latitude - a.latitude) +
                  a.longitude) {
        inside = !inside;
      }
    }
    return inside;
  }
}

/// South-west and north-east corners, or null without points.
(LatLng, LatLng)? boxOf(Iterable<LatLng> points) {
  if (points.isEmpty) return null;
  var (south, west, north, east) = (90.0, 180.0, -90.0, -180.0);
  for (final p in points) {
    if (p.latitude < south) south = p.latitude;
    if (p.latitude > north) north = p.latitude;
    if (p.longitude < west) west = p.longitude;
    if (p.longitude > east) east = p.longitude;
  }
  return (LatLng(south, west), LatLng(north, east));
}

/// Wards in and around Sangli, Miraj and Kupwad; a test ward far away is left out.
List<WardShape> cityWards(List<WardShape> wards) => [
      for (final w in wards)
        if (w.points.isNotEmpty && _inCity(w.centre)) w,
    ];

bool _inCity(LatLng p) =>
    p.latitude > 16.76 && p.latitude < 16.93 && p.longitude > 74.50 && p.longitude < 74.72;

/// What the street map shows first: the person's ward; but when they are somewhere else, the ward
/// they are standing in, or simply where they are. Empty when nothing is known.
List<LatLng> streetStart({WardShape? own, required List<WardShape> wards, LatLng? me}) {
  final ownPoints = own?.points.toList() ?? const <LatLng>[];
  if (me == null || (own?.contains(me) ?? false)) return ownPoints;
  for (final w in wards) {
    if (w.contains(me)) return w.points.toList();
  }
  return [me];
}

/// What Google's map shows first. Google sees the area on screen, and the privacy notice says
/// location goes to no company, so this is the person's ward or the whole city, never the place
/// or ward they happen to be in. The "my location" button goes there when they choose to.
List<LatLng> googleStart({WardShape? own, required List<WardShape> wards, LatLng? me}) {
  final city = cityWards(wards).expand((w) => w.points).toList();
  final ownPoints = own?.points.toList() ?? const <LatLng>[];
  final awayInCity = me != null && !(own?.contains(me) ?? false) && _inCity(me);
  return city.isNotEmpty && (ownPoints.isEmpty || awayInCity) ? city : ownPoints;
}
