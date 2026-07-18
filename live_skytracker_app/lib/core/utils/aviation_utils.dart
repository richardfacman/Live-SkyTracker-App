class AviationUtils {
  static String getAirlineName(String callsign) {
    if (callsign.isEmpty) return "Unknown Airline";
    
    final prefix = callsign.substring(0, callsign.length > 3 ? 3 : callsign.length);
    
    final map = {
      'AAL': 'American Airlines',
      'BAW': 'British Airways',
      'DLH': 'Lufthansa',
      'UAE': 'Emirates',
      'QFA': 'Qantas',
      'AFR': 'Air France',
      'KLM': 'KLM Royal Dutch',
      'SIA': 'Singapore Airlines',
      'ANA': 'All Nippon Airways',
      'FDX': 'FedEx Express',
      'UPS': 'United Parcel Service',
      'THY': 'Turkish Airlines',
      'ETD': 'Etihad Airways',
      'AIC': 'Air India',
      'IGO': 'IndiGo',
      'BBC': 'Biman Bangladesh',
    };

    return map[prefix] ?? "Private/Other";
  }

  static String getAircraftCategory(int? category) {
    final map = {
      1: 'No info',
      2: 'Light',
      3: 'Small',
      4: 'Large',
      5: 'High Vortex Large',
      6: 'Heavy',
      7: 'High Performance',
      8: 'Rotocraft',
      9: 'Glider',
      10: 'Lighter-than-air',
      11: 'Parachutist',
      12: 'Ultralight',
      14: 'Unmanned Aerial Vehicle',
      15: 'Space Vehicle',
      17: 'Emergency Vehicle',
      18: 'Service Vehicle',
      19: 'Point Obstacle',
    };
    return map[category] ?? 'Unknown';
  }
}
