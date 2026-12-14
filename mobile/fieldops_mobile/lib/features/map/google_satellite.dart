import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as g;
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import 'ward_map.dart';

enum SatelliteView { off, google, stored }

/// Google's pictures are sharper but need a key, a network and wards to open on; the pictures
/// inside the app cover every other case. [opened] is false until the map tab is first shown:
/// the shell builds that tab at startup, and Google must not be contacted for someone who never
/// looks at the map.
SatelliteView chooseSatellite({
  required bool wanted,
  required bool hasKey,
  required bool opened,
  required bool reachable,
  required bool hasWards,
  required bool hasStored,
}) {
  if (!wanted) return SatelliteView.off;
  if (hasKey && opened && reachable && hasWards) return SatelliteView.google;
  return hasStored ? SatelliteView.stored : SatelliteView.off;
}

/// Whether Google answers now. Being on Wi-Fi is not enough: it may have no internet behind it,
/// and Google's map then stays blank without reporting an error.
Future<bool> googleReachable() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    return await Future(() async {
      final request = await client.getUrl(Uri.parse('https://www.gstatic.com/generate_204'));
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode == 204; // A Wi-Fi sign-in page answers something else.
    }).timeout(const Duration(seconds: 8));
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}

/// Google's satellite map with road names, for phones that are online.
///
/// Google receives the area being viewed. The privacy notice says location is not given to any
/// company, so this opens on [start] (the ward or the city, see `googleStart`), goes to the worker
/// only when they tap "my location", and Google's own location layer stays off. Google's terms do
/// not allow keeping these pictures on the phone.
class GoogleSatelliteMap extends StatefulWidget {
  final WardShape? own;
  final List<WardShape> others;

  /// The area to open on; must hold at least one point.
  final List<LatLng> start;
  final List<LatLng> route;
  final LatLng? me;

  const GoogleSatelliteMap({
    super.key,
    required this.own,
    required this.others,
    required this.start,
    this.route = const [],
    this.me,
  });

  @override
  State<GoogleSatelliteMap> createState() => GoogleSatelliteMapState();
}

class GoogleSatelliteMapState extends State<GoogleSatelliteMap> {
  g.GoogleMapController? _controller;
  final Map<String, g.BitmapDescriptor> _codes = {};
  late g.LatLngBounds _shown = _startBox;

  static g.LatLng _g(LatLng p) => g.LatLng(p.latitude, p.longitude);

  g.LatLngBounds get _startBox {
    final (southWest, northEast) = boxOf(widget.start)!;
    return g.LatLngBounds(southwest: _g(southWest), northeast: _g(northEast));
  }

  List<WardShape> get _wards => [...widget.others, if (widget.own != null) widget.own!];

  @override
  void initState() {
    super.initState();
    _drawCodes();
  }

  @override
  void didUpdateWidget(GoogleSatelliteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _drawCodes();
    if (_startBox == _shown) return;
    _shown = _startBox;
    _move(g.CameraUpdate.newLatLngBounds(_shown, 32));
  }

  /// Only for the "my location" button.
  Future<void> goTo(LatLng p) => _move(g.CameraUpdate.newLatLngZoom(_g(p), 17));

  Future<void> _move(g.CameraUpdate update) async {
    try {
      await _controller?.animateCamera(update);
    } catch (e) {
      debugPrint('Google map camera: $e');
    }
  }

  /// Google's polygons carry no text, so each ward code is drawn as a small picture.
  Future<void> _drawCodes() async {
    final missing = {for (final w in _wards) w.code}.difference(_codes.keys.toSet());
    if (missing.isEmpty) return;
    const ratio = 3.0;
    for (final code in missing) {
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: code,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(blurRadius: 3), Shadow(blurRadius: 3)],
          ),
        ),
      )..layout();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(ratio);
      text.paint(canvas, const Offset(4, 4));
      final image = await recorder.endRecording().toImage(
            ((text.width + 8) * ratio).ceil(),
            ((text.height + 8) * ratio).ceil(),
          );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      text.dispose();
      if (png != null) {
        _codes[code] = g.BitmapDescriptor.bytes(png.buffer.asUint8List(), imagePixelRatio: ratio);
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    final box = _startBox;
    return g.GoogleMap(
      mapType: g.MapType.hybrid,
      initialCameraPosition: g.CameraPosition(
        target: g.LatLng(
          (box.southwest.latitude + box.northeast.latitude) / 2,
          (box.southwest.longitude + box.northeast.longitude) / 2,
        ),
        zoom: 12,
      ),
      onMapCreated: (c) {
        _controller = c;
        _shown = _startBox;
        _move(g.CameraUpdate.newLatLngBounds(_shown, 32));
      },
      // Keeps Google's logo, which must stay visible, above our map / satellite switch.
      padding: const EdgeInsets.only(bottom: 64),
      // North stays up, as on the street map.
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      zoomControlsEnabled: false,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      polygons: {
        for (final w in _wards)
          for (final (i, ring) in w.rings.indexed)
            if (ring.isNotEmpty)
              g.Polygon(
                polygonId: g.PolygonId('${w.id}-$i'),
                points: ring.map(_g).toList(),
                fillColor: Colors.transparent,
                strokeColor: w.id == widget.own?.id ? Colors.yellowAccent : Colors.white,
                strokeWidth: w.id == widget.own?.id ? 4 : 2,
                zIndex: w.id == widget.own?.id ? 1 : 0,
              ),
      },
      polylines: {
        if (widget.route.length > 1)
          g.Polyline(
            polylineId: const g.PolylineId('route'),
            points: widget.route.map(_g).toList(),
            color: AppColors.holiday,
            width: 4,
          ),
      },
      markers: {
        for (final w in _wards)
          if (_codes[w.code] case final icon? when w.points.isNotEmpty)
            g.Marker(
              markerId: g.MarkerId('code-${w.id}'),
              position: _g(w.centre),
              icon: icon,
              anchor: const Offset(0.5, 0.5),
              consumeTapEvents: true,
            ),
        if (me != null) g.Marker(markerId: const g.MarkerId('me'), position: _g(me), zIndexInt: 1),
      },
    );
  }
}
