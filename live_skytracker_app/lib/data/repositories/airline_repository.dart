class AirlineRepository {
  final Map<String, String> _airlineLogos = {
    'AAL': 'https://logo.clearbit.com/americanairlines.com',
    'BAW': 'https://logo.clearbit.com/britishairways.com',
    'DLH': 'https://logo.clearbit.com/lufthansa.com',
    'UAE': 'https://logo.clearbit.com/emirates.com',
    'QFA': 'https://logo.clearbit.com/qantas.com',
    'AFR': 'https://logo.clearbit.com/airfrance.com',
    'KLM': 'https://logo.clearbit.com/klm.com',
    'SIA': 'https://logo.clearbit.com/singaporeair.com',
    'ANA': 'https://logo.clearbit.com/ana.co.jp',
    'FDX': 'https://logo.clearbit.com/fedex.com',
    'UPS': 'https://logo.clearbit.com/ups.com',
    'THY': 'https://logo.clearbit.com/turkishairlines.com',
    'ETD': 'https://logo.clearbit.com/etihad.com',
    'AIC': 'https://logo.clearbit.com/airindia.in',
    'IGO': 'https://logo.clearbit.com/goindigo.in',
    'BBC': 'https://logo.clearbit.com/biman-airlines.com',
    'UAL': 'https://logo.clearbit.com/united.com',
    'DAL': 'https://logo.clearbit.com/delta.com',
    'SWA': 'https://logo.clearbit.com/southwest.com',
    'RYR': 'https://logo.clearbit.com/ryanair.com',
    'EZY': 'https://logo.clearbit.com/easyjet.com',
  };

  String getLogoUrl(String callsign) {
    if (callsign.length < 3) return '';
    final prefix = callsign.substring(0, 3);
    return _airlineLogos[prefix] ?? '';
  }
}
