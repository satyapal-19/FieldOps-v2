import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fieldops_api/fieldops_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_service.dart';
import '../../../core/api/env.dart';
import '../../../core/controllers/auth_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/notify.dart';
import '../../attendance/attendance_rules.dart';
import '../geojson.dart';
import '../google_satellite.dart';
import '../pack_tile_provider.dart';
import '../satellite_pack.dart';
import '../tile_area.dart';
import '../tile_source.dart';
import '../tile_store.dart';
import '../ward_map.dart';

/// Every ward with mine for today marked, where I am, and the route the server recorded for my
/// current shift (`GET /staff/{me}/route`). OpenStreetMap tiles from our own
/// server's offline pack when it has one (see [TileSource]). The phone keeps the
/// city overview and its wards in detail, so the map works without a network; the
/// shell builds this screen at startup, so that happens without opening the map.
class BeatMapScreen extends StatefulWidget {
  const BeatMapScreen({super.key});

  @override
  State<BeatMapScreen> createState() => _BeatMapScreenState();
}

class _BeatMapScreenState extends State<BeatMapScreen> {
  static const _satelliteKey = 'map_satellite';
  static const _wardsKey = 'map_wards';
  static const _officeKey = 'map_office';
  static const _tileOverride = String.fromEnvironment('TILE_URL');
  // Sangli city centre, only until the first fix or ward arrives.
  static const _fallbackCentre = LatLng(16.8524, 74.5815);

  final _map = MapController();
  final _google = GlobalKey<GoogleSatelliteMapState>();
  final _auth = Get.find<AuthController>();
  WardDto? _ward;
  OfficeDto? _office; // Office staff: their office instead of a ward.
  List<WardShape> _wards = const [];
  RouteDto? _route;
  Position? _me;
  bool _loading = false;
  bool _locating = false;
  TileSource? _tiles; // null until known, so no tile goes to the wrong server first
  TilePackInfo? _pack;
  TileStore? _store;
  PackTileProvider? _provider;
  SatellitePack? _satellitePack;
  bool _satellite = false;
  bool _opened = false; // The shell builds this tab at startup, long before anyone looks at it.
  bool _googleReachable = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  @override
  void initState() {
    super.initState();
    _loadTiles();
    _loadSatellite();
    _load();
    if (Env.hasGoogleMaps) {
      _connectivity = Connectivity().onConnectivityChanged.listen((_) => _checkGoogle());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off for a tab the shell keeps hidden.
    if (!_opened && TickerMode.valuesOf(context).enabled) {
      _opened = true;
      _checkGoogle();
      _openWhereIAm();
    }
  }

  @override
  void dispose() {
    _connectivity?.cancel();
    super.dispose();
  }

  Future<void> _checkGoogle() async {
    if (!Env.hasGoogleMaps || !_opened || !_satellite) return;
    final reachable = await googleReachable();
    if (mounted && reachable != _googleReachable) setState(() => _googleReachable = reachable);
  }

  Future<void> _loadSatellite() async {
    final pack = await SatellitePack.load();
    var on = false;
    try {
      on = (await SharedPreferences.getInstance()).getBool(_satelliteKey) ?? false;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _satellitePack = pack;
      _satellite = on && (pack != null || Env.hasGoogleMaps);
    });
    _checkGoogle();
  }

  Future<void> _showSatellite(bool on) async {
    setState(() => _satellite = on);
    _checkGoogle();
    try {
      await (await SharedPreferences.getInstance()).setBool(_satelliteKey, on);
    } catch (_) {}
  }

  Future<void> _loadTiles() async {
    final api = Get.find<ApiService>();
    TileStore? store;
    TilePackInfo? pack;
    bool? available;
    try {
      final dir = await getApplicationSupportDirectory();
      store = TileStore(
        Directory('${dir.path}/map_tiles'),
        (t) => api.tileBytes(t.z, t.x, t.y),
      );
      pack = await store.savedPack();
      available = pack == null ? null : true; // Until the server says otherwise.
    } catch (_) {
      store = null; // No storage: the map still works online.
    }
    try {
      final m = (await api.tiles.tilesControllerManifest()).data;
      available = m?.available;
      final info = m == null ? null : TilePackInfo.fromJson(m.available ? _manifestJson(m) : null);
      if (info != null) {
        pack = info;
        await store?.usePack(info);
      }
    } catch (_) {
      // No network: use the pack saved on this phone, if any.
    }
    final source = TileSource.resolve(
      override: _tileOverride,
      apiBaseUrl: Env.apiBaseUrl,
      packAvailable: available,
      minZoom: pack?.minZoom,
      maxZoom: pack?.maxZoom,
      bounds: pack?.bounds,
    );
    if (!mounted) return;
    setState(() {
      _tiles = source;
      _pack = source.isPack ? pack : null;
      _store = store;
      _provider = source.isPack && store != null ? PackTileProvider(store) : null;
    });
    _keepForOffline();
  }

  static Map<String, Object?> _manifestJson(TileManifestDto m) => {
        'minZoom': m.minZoom,
        'maxZoom': m.maxZoom,
        'bounds': m.bounds?.toList(),
        'builtAt': m.builtAt,
      };

  /// Saves the overview and today's ward and home ward; silent, and only what is missing.
  void _keepForOffline() {
    final (store, pack) = (_store, _pack);
    if (store == null || pack == null) return;
    final boxes = [
      for (final b in [_ward?.boundary, _auth.homeWard.value?.boundary, _office?.premises])
        if (b != null) _boxOf(outerRings(b.toMap().map((k, v) => MapEntry(k, v?.value)))),
    ].whereType<List<double>>().toList();
    store.prefetch(planOfflineTiles(
      packBounds: pack.bounds,
      minZoom: pack.minZoom,
      maxZoom: pack.maxZoom,
      wardBoxes: boxes,
    ));
  }

  static List<double>? _boxOf(List<List<LatLng>> rings) {
    final points = rings.expand((r) => r).toList();
    if (points.isEmpty) return null;
    final b = LatLngBounds.fromPoints(points);
    return [b.west, b.south, b.east, b.north];
  }

  Future<void> _load() async {
    final staffId = _auth.staffId;
    if (staffId == null) return;
    setState(() => _loading = true);
    _checkGoogle();
    final api = Get.find<ApiService>();
    try {
      _me = await Geolocator.getLastKnownPosition();
    } catch (_) {}
    try {
      _route = (await api.attendance.routeControllerRoute(
        id: staffId,
        date: AttendanceRules.istDate(DateTime.now().toUtc()),
      ))
          .data;
    } catch (_) {
      _route = null; // no shift today yet
    }
    await _loadWards();
    await _loadOffice();
    final wardId = _route?.shift?.wardId ?? _auth.profile.value?.homeWardId;
    try {
      if (wardId != null) {
        _ward = wardId == _auth.homeWard.value?.id
            ? _auth.homeWard.value
            : (await api.wards.wardsControllerGet(id: wardId)).data;
      }
    } catch (e) {
      Notify.failure(e);
    }
    if (!mounted) return;
    setState(() => _loading = false);
    _keepForOffline();
    _showStart();
  }

  /// All wards, kept on the phone so the lines are there without a network too.
  Future<void> _loadWards() async {
    final api = Get.find<ApiService>();
    final prefs = await SharedPreferences.getInstance();
    WardPageDto? page;
    try {
      page = (await api.wards.wardsControllerList(pageSize: 100)).data;
      if (page != null) await prefs.setString(_wardsKey, api.encode(WardPageDto.serializer, page));
    } catch (_) {
      page = api.decode(WardPageDto.serializer, prefs.getString(_wardsKey));
    }
    if (page == null) return;
    _wards = [for (final w in page.items) if (w.isActive) WardShape.of(w)];
  }

  /// The office of office staff, kept on the phone like the wards.
  Future<void> _loadOffice() async {
    final id = _auth.profile.value?.officeId;
    if (id == null) {
      _office = null;
      return;
    }
    final api = Get.find<ApiService>();
    final prefs = await SharedPreferences.getInstance();
    try {
      _office = (await api.client.getOfficesApi().officesControllerGet(id: id)).data;
      if (_office != null) await prefs.setString(_officeKey, api.encode(OfficeDto.serializer, _office!));
    } catch (_) {
      final saved = api.decode(OfficeDto.serializer, prefs.getString(_officeKey));
      _office = saved?.id == id ? saved : null;
    }
  }

  WardShape? get _own => switch ((_ward, _office)) {
        (final ward?, _) => WardShape.of(ward),
        (_, final office?) => WardShape.office(office),
        _ => null,
      };

  LatLng? get _here => _me == null ? null : LatLng(_me!.latitude, _me!.longitude);

  void _showStart() {
    final points = streetStart(own: _own, wards: _wards, me: _here);
    if (points.length > 1) {
      _map.fitCamera(CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(32),
      ));
    } else if (points.isNotEmpty) {
      _map.move(points.single, 16);
    }
  }

  /// A fresh fix if the phone gives one soon, else the last one it had.
  Future<void> _locate() async {
    Position? found;
    try {
      found = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
      );
    } catch (_) {
      try {
        found = await Geolocator.getLastKnownPosition();
      } catch (_) {}
    }
    if (mounted && found != null) setState(() => _me = found);
  }

  /// The position read at app start can be old, so look again when the map is first opened.
  Future<void> _openWhereIAm() async {
    final before = streetStart(own: _own, wards: _wards, me: _here);
    await _locate();
    if (!mounted || _loading) return; // Loading ends by choosing the view itself.
    if (!listEquals(before, streetStart(own: _own, wards: _wards, me: _here))) _showStart();
  }

  Future<void> _goToMe() async {
    setState(() => _locating = true);
    await _locate();
    if (!mounted) return;
    setState(() => _locating = false);
    final here = _here;
    if (here == null) {
      Notify.warn('location_unknown'.tr);
      return;
    }
    _map.move(here, 17);
    await _google.currentState?.goTo(here);
  }

  List<List<LatLng>> get _rings => _own?.rings ?? const [];

  @override
  Widget build(BuildContext context) {
    final route = _route?.points.map((p) => LatLng(p.latitude.toDouble(), p.longitude.toDouble())).toList() ?? [];
    final mr = AuthController.lang == 'mr';
    final placeName =
        (mr ? _ward?.nameMr ?? _office?.nameMr : _ward?.name ?? _office?.name) ?? '';
    // Public OSM under the pack only where the pack has no tiles (a ward or phone outside
    // SMKMC, such as a trial ward). Online only: public tiles are never pre-downloaded.
    final tiles = _tiles;
    final needsPublic = tiles != null &&
        tiles.misses([
          for (final r in _rings) ...r.map((p) => (p.latitude, p.longitude)),
          if (_me != null) (_me!.latitude, _me!.longitude),
        ]);
    final own = _own;
    final others = [for (final w in _wards) if (w.id != own?.id) w];
    final googleArea = googleStart(own: own, wards: _wards, me: _here);
    final view = chooseSatellite(
      wanted: _satellite,
      hasKey: Env.hasGoogleMaps,
      opened: _opened,
      reachable: _googleReachable,
      hasWards: googleArea.isNotEmpty,
      hasStored: _satellitePack != null,
    );
    final satellite = view == SatelliteView.stored ? _satellitePack : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(placeName.isEmpty ? 'nav_map'.tr : placeName),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _loading ? null : _load),
        ],
      ),
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: const MapOptions(
            initialCenter: _fallbackCentre,
            initialZoom: 14,
            // North stays up: a turned map confuses field staff and hides the compass reset.
            interactionOptions: InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            if (needsPublic)
              TileLayer(
                urlTemplate: TileSource.publicUrl,
                userAgentPackageName: 'com.smkmc.fieldops_mobile',
                evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
              ),
            if (tiles case final t?)
              TileLayer(
                urlTemplate: t.url,
                userAgentPackageName: 'com.smkmc.fieldops_mobile',
                tileProvider: _provider,
                evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
                minNativeZoom: t.minZoom ?? 0,
                maxNativeZoom: t.maxZoom ?? 19,
                tileBounds: switch (t.bounds) {
                  [final w, final s, final e, final n] => LatLngBounds(LatLng(s, w), LatLng(n, e)),
                  _ => null,
                },
              ),
            // Over the street map, which still shows wherever there are no pictures.
            if (satellite != null)
              for (final [west, south, east, north] in satellite.areas)
                TileLayer(
                  urlTemplate: SatellitePack.tileAsset,
                  tileProvider: AssetTileProvider(),
                  minNativeZoom: satellite.minZoom,
                  maxNativeZoom: satellite.maxZoom,
                  tileBounds: LatLngBounds(LatLng(south, west), LatLng(north, east)),
                ),
            PolygonLayer(polygons: [
              for (final w in others)
                for (final r in w.rings)
                  if (r.isNotEmpty)
                    Polygon(
                      points: r,
                      color: Colors.transparent,
                      borderColor: satellite == null ? AppColors.primary.withValues(alpha: 0.6) : Colors.white,
                      borderStrokeWidth: 1.5,
                      label: w.code,
                      labelStyle: TextStyle(
                        color: satellite == null ? AppColors.primary : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
              for (final r in _rings)
                Polygon(
                  points: r,
                  // Green on green fields would vanish, so the edge is yellow over pictures.
                  color: satellite == null ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
                  borderColor: satellite == null ? AppColors.primary : Colors.yellowAccent,
                  borderStrokeWidth: satellite == null ? 3 : 4,
                  label: own?.code,
                  labelStyle: TextStyle(
                    color: satellite == null ? AppColors.primary : Colors.yellowAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ]),
            if (route.length > 1)
              PolylineLayer(polylines: [
                Polyline(points: route, strokeWidth: 4, color: AppColors.holiday),
              ]),
            if (_me != null)
              MarkerLayer(markers: [
                Marker(
                  point: LatLng(_me!.latitude, _me!.longitude),
                  width: 36,
                  height: 36,
                  child: const Icon(Icons.my_location, color: AppColors.error, size: 30),
                ),
              ]),
            RichAttributionWidget(attributions: [
              const TextSourceAttribution('OpenStreetMap contributors'),
              if (satellite != null) TextSourceAttribution('${satellite.attribution} (${satellite.taken})'),
            ]),
          ],
        ),
        // Over the street map, which keeps its place and is there again when the network goes.
        if (view == SatelliteView.google)
          GoogleSatelliteMap(
            key: _google,
            own: own,
            others: others,
            start: googleArea,
            route: route,
            me: _here,
          ),
        if (Env.hasGoogleMaps && satellite != null)
          Positioned(
            left: 12,
            bottom: 68,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text('map_satellite_stored'.tr, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ),
        if (_satellitePack != null || Env.hasGoogleMaps)
          Positioned(
            left: 12,
            bottom: 12,
            child: Material(
              color: AppColors.surface,
              elevation: 2,
              borderRadius: BorderRadius.circular(24),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, icon: const Icon(Icons.map_outlined), label: Text('map_streets'.tr)),
                  ButtonSegment(value: true, icon: const Icon(Icons.satellite_alt), label: Text('map_satellite'.tr)),
                ],
                selected: {_satellite},
                onSelectionChanged: (s) => _showSatellite(s.first),
              ),
            ),
          ),
        Positioned(
          right: 12,
          bottom: 68, // Above the map credits.
          child: FloatingActionButton.small(
            heroTag: null,
            tooltip: 'my_location'.tr,
            onPressed: _locating ? null : _goToMe,
            child: _locating
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location),
          ),
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_route != null)
          // At the top, so it never covers the OpenStreetMap attribution at the bottom.
          Positioned(
            left: 12,
            right: 12,
            top: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _route!.pointsPurged
                      ? 'route_purged'.tr
                      : 'route_points'.trParams({'n': '${_route!.points.length}'}),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
