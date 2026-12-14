import 'package:fieldops_mobile/features/map/ward_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

WardShape square(String code, double south, double west, [double side = 0.01]) => WardShape(
      id: code,
      code: code,
      rings: [
        [
          LatLng(south, west),
          LatLng(south, west + side),
          LatLng(south + side, west + side),
          LatLng(south + side, west),
        ],
      ],
    );

void main() {
  final w1 = square('W01', 16.85, 74.56);
  final w2 = square('W02', 16.85, 74.57);
  final far = square('1919', 17.68, 75.29, 0.04); // Chincholi Bhose, 100 km away
  final wards = [far, w1, w2];
  const inW1 = LatLng(16.855, 74.565);
  const inW2 = LatLng(16.855, 74.575);

  test('knows which ward a point is in', () {
    expect(w1.contains(inW1), isTrue);
    expect(w1.contains(inW2), isFalse);
  });

  group('street map', () {
    test('opens on your ward while you are in it, or when your place is unknown', () {
      expect(streetStart(own: w1, wards: wards, me: inW1), w1.points);
      expect(streetStart(own: w1, wards: wards), w1.points);
    });

    test('opens on the ward you are standing in when it is not yours', () {
      expect(streetStart(own: far, wards: wards, me: inW1), w1.points);
    });

    test('opens where you are when that is in no ward', () {
      const away = LatLng(18.5, 73.8);
      expect(streetStart(own: w1, wards: wards, me: away), [away]);
    });
  });

  group('Google map', () {
    test('shows the whole city, not your ward of the moment, when you are away from your own', () {
      final shown = googleStart(own: far, wards: wards, me: inW1);
      expect(shown, [...w1.points, ...w2.points]);
      // The same for everyone in the city, so it says nothing about where this person is.
      expect(googleStart(own: far, wards: wards, me: inW2), shown);
    });

    test('otherwise opens on your ward', () {
      expect(googleStart(own: w1, wards: wards, me: inW1), w1.points);
      expect(googleStart(own: far, wards: wards, me: const LatLng(18.5, 73.8)), far.points);
      expect(googleStart(own: w1, wards: wards), w1.points);
    });
  });

  test('the far-away test ward is not part of the city', () {
    expect(cityWards(wards), [w1, w2]);
  });
}
