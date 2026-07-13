library latlong2;

class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  double get lat => latitude;
  double get lng => longitude;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLng &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;

  @override
  String toString() => 'LatLng(latitude: $latitude, longitude: $longitude)';
}

class Distance {
  const Distance();

  double distance(LatLng p1, LatLng p2) {
    return 0.0;
  }

  LatLng offset(LatLng from, double distanceInMeters, double bearingInDegrees) {
    return from;
  }
}

class DistanceHaversine extends Distance {
  const DistanceHaversine();
}
