import 'package:fieldops_mobile/features/map/google_satellite.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SatelliteView choose({
    bool wanted = true,
    bool hasKey = true,
    bool opened = true,
    bool reachable = true,
    bool hasWards = true,
    bool hasStored = true,
  }) =>
      chooseSatellite(
        wanted: wanted,
        hasKey: hasKey,
        opened: opened,
        reachable: reachable,
        hasWards: hasWards,
        hasStored: hasStored,
      );

  test('online with a key: Google', () {
    expect(choose(), SatelliteView.google);
  });

  test('the stored pictures take over whenever Google cannot be used', () {
    expect(choose(reachable: false), SatelliteView.stored);
    expect(choose(hasKey: false), SatelliteView.stored);
  });

  test('Google is not contacted before the map tab is opened', () {
    expect(choose(opened: false), SatelliteView.stored);
  });

  test('without any ward to open on, Google is not used', () {
    expect(choose(hasWards: false), SatelliteView.stored);
  });

  test('the street map stays when satellite is off or there are no pictures at all', () {
    expect(choose(wanted: false), SatelliteView.off);
    expect(choose(reachable: false, hasStored: false), SatelliteView.off);
  });
}
