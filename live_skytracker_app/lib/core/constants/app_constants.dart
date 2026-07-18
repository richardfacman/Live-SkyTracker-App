class AppConstants {
  static const String openSkyUrl = 'https://opensky-network.org/api/states/all?lamin=15.0&lamax=30.0&lomin=70.0&lomax=110.0';
  
  static const List<String> proxies = [
    'https://api.allorigins.win/get?url=',
    'https://corsproxy.io/?',
    'https://thingproxy.freeboard.io/fetch/',
  ];

  static const String flightCacheBox = 'flight_cache';
  static const String lastFlightsKey = 'last_flights';
  static const String lastUpdateKey = 'last_update';
}
