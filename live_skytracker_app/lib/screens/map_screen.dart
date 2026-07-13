import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/flight_model.dart';
import '../providers/flight_provider.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  void _showFlightDetails(BuildContext context, Flight flight) {
    Provider.of<FlightProvider>(context, listen: false).selectFlight(flight.icao24);

    final speedKnots = (flight.velocity ?? 0) * 1.94384;
    final baroAltitudeFeet = (flight.altitude ?? 0) * 3.28084;
    final vertRateFpm = (flight.verticalRate ?? 0) * 196.85;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1C1E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flight.callsign.isNotEmpty ? flight.callsign : "ICAO: ${flight.icao24}",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.yellow),
                      ),
                      Text(flight.originCountry, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const Divider(color: Colors.white10),
              _buildDataGrid([
                _buildDataCell("GROUNDSPEED", "${speedKnots.toStringAsFixed(0)} kt"),
                _buildDataCell("ALTITUDE", "${baroAltitudeFeet.toStringAsFixed(0)} ft"),
                _buildDataCell("VERT RATE", "${vertRateFpm.toStringAsFixed(0)} fpm"),
                _buildDataCell("TRACK", "${flight.heading?.toStringAsFixed(0)}°"),
              ]),
              const SizedBox(height: 12),
              const Text(
                "TRAJECTORY PATH ACTIVE ON MAP",
                style: TextStyle(color: Colors.blueAccent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataGrid(List<Widget> children) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      childAspectRatio: 3,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }

  Widget _buildDataCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      body: Stack(
        children: [
          Consumer<FlightProvider>(
            builder: (context, provider, _) {
              return FlutterMap(
                options: MapOptions(
                  initialCenter: const LatLng(23.6850, 90.3563),
                  initialZoom: 5.0,
                  onTap: (_, __) => provider.selectFlight(null),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_nolabels/{z}/{x}/{y}{r}.png',
                    subdomains: const ['a', 'b', 'c', 'd'],
                  ),

                  if (provider.isWeatherLayerVisible)
                    TileLayer(
                      urlTemplate: 'https://tile.openweathermap.org/map/clouds_new/{z}/{x}/{y}.png?appid=YOUR_API_KEY',
                      tileBuilder: (context, tileWidget, tile) {
                        return Opacity(
                          opacity: 0.5,
                          child: tileWidget,
                        );
                      },
                    ),

                  if (provider.selectedFlightIcao != null && provider.selectedFlightPath.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: provider.selectedFlightPath,
                          color: Colors.blueAccent.withOpacity(0.8),
                          strokeWidth: 4.0,
                          strokeCap: StrokeCap.round,
                        ),
                      ],
                    ),

                  MarkerLayer(
                    markers: provider.flights
                        .where((f) => f.latitude != null && f.longitude != null)
                        .map((flight) {
                      final isSelected = flight.icao24 == provider.selectedFlightIcao;
                      return Marker(
                        point: LatLng(flight.latitude!, flight.longitude!),
                        width: 45,
                        height: 45,
                        child: GestureDetector(
                          onTap: () => _showFlightDetails(context, flight),
                          child: Transform.rotate(
                            angle: (flight.heading ?? 0) * (3.14159265 / 180),
                            child: Icon(
                              Icons.airplanemode_active,
                              color: isSelected ? Colors.blueAccent : Colors.yellow,
                              size: isSelected ? 30 : 20,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),

          _buildTopBar(context),
          _buildBottomMenu(context),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1C1E).withOpacity(0.9),
          border: const Border(bottom: BorderSide(color: Colors.white10)),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.menu, color: Colors.white),
              ),
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("GLOBAL RADAR", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  Text("Live Traffic", style: TextStyle(color: Colors.grey, fontSize: 9)),
                ],
              ),
              const Spacer(),
              Consumer<FlightProvider>(
                builder: (context, p, _) => Text(
                  "${p.flights.length} ON MAP",
                  style: const TextStyle(color: Colors.yellow, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomMenu(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1C1E).withOpacity(0.95),
          border: const Border(top: BorderSide(color: Colors.white10)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBottomIcon(Icons.feed_outlined, "FEED"),
            _buildBottomIcon(Icons.cloud_outlined, "WEATHER", 
                onTap: () => Provider.of<FlightProvider>(context, listen: false).toggleWeatherLayer()),
            _buildBottomIcon(Icons.filter_alt_outlined, "FILTERS"),
            _buildBottomIcon(Icons.map_outlined, "MAP"),
            _buildBottomIcon(Icons.radio_outlined, "RADIO"),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomIcon(IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
