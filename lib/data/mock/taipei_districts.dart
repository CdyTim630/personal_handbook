import 'package:latlong2/latlong.dart';

class TaipeiDistrict {
  final String id;
  final String name;
  final LatLng center;
  final List<LatLng> polygon;

  const TaipeiDistrict({
    required this.id,
    required this.name,
    required this.center,
    required this.polygon,
  });
}

/// Hand-tuned simplified polygons that approximate the real shapes.
/// Coordinates are not authoritative; for the first version we just need
/// believable geometry to drive the fog-of-war reveal.
class TaipeiDistricts {
  static List<LatLng> _box(double cLat, double cLng, double rLat, double rLng) =>
      [
        LatLng(cLat + rLat, cLng - rLng),
        LatLng(cLat + rLat, cLng + rLng),
        LatLng(cLat - rLat, cLng + rLng),
        LatLng(cLat - rLat, cLng - rLng),
      ];

  static final all = <TaipeiDistrict>[
    TaipeiDistrict(
      id: '中山區',
      name: '中山區',
      center: const LatLng(25.0639, 121.5267),
      polygon: _box(25.0639, 121.5267, 0.018, 0.020),
    ),
    TaipeiDistrict(
      id: '大安區',
      name: '大安區',
      center: const LatLng(25.0269, 121.5435),
      polygon: _box(25.0269, 121.5435, 0.020, 0.020),
    ),
    TaipeiDistrict(
      id: '萬華區',
      name: '萬華區',
      center: const LatLng(25.0322, 121.5009),
      polygon: _box(25.0322, 121.5009, 0.014, 0.013),
    ),
    TaipeiDistrict(
      id: '中正區',
      name: '中正區',
      center: const LatLng(25.0322, 121.5198),
      polygon: _box(25.0322, 121.5198, 0.013, 0.013),
    ),
    TaipeiDistrict(
      id: '信義區',
      name: '信義區',
      center: const LatLng(25.0319, 121.5697),
      polygon: _box(25.0319, 121.5697, 0.018, 0.020),
    ),
    TaipeiDistrict(
      id: '松山區',
      name: '松山區',
      center: const LatLng(25.0596, 121.5588),
      polygon: _box(25.0596, 121.5588, 0.014, 0.018),
    ),
    TaipeiDistrict(
      id: '士林區',
      name: '士林區',
      center: const LatLng(25.0930, 121.5260),
      polygon: _box(25.0930, 121.5260, 0.025, 0.025),
    ),
    TaipeiDistrict(
      id: '北投區',
      name: '北投區',
      center: const LatLng(25.1320, 121.5012),
      polygon: _box(25.1320, 121.5012, 0.030, 0.030),
    ),
    TaipeiDistrict(
      id: '內湖區',
      name: '內湖區',
      center: const LatLng(25.0820, 121.5895),
      polygon: _box(25.0820, 121.5895, 0.025, 0.030),
    ),
    TaipeiDistrict(
      id: '文山區',
      name: '文山區',
      center: const LatLng(24.9888, 121.5707),
      polygon: _box(24.9888, 121.5707, 0.020, 0.030),
    ),
    TaipeiDistrict(
      id: '南港區',
      name: '南港區',
      center: const LatLng(25.0540, 121.6066),
      polygon: _box(25.0540, 121.6066, 0.018, 0.022),
    ),
    TaipeiDistrict(
      id: '大同區',
      name: '大同區',
      center: const LatLng(25.0633, 121.5132),
      polygon: _box(25.0633, 121.5132, 0.016, 0.012),
    ),
  ];

  static TaipeiDistrict byId(String id) =>
      all.firstWhere((d) => d.id == id, orElse: () => all.first);
}
