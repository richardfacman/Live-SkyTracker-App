import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../domain/entities/flight.dart';
import '../providers/flight_provider.dart';
import '../widgets/flight_details_sheet.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/stats_drawer.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MapController _mapController = MapController();
  final String _weatherApiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  void _showFlightDetails(BuildContext context, Flight flight) {
    Provider.of<FlightProvider>(context, listen: false).selectFlight(flight.icao24);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => FlightDetailsSheet(
        flight: flight,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: const StatsDrawer(),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(23.6850, 90.3563),
              initialZoom: 5.0,
              onTap: (_, __) => Provider.of<FlightProvider>(context, listen: false).selectFlight(null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_nolabels/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
              ),
              
              _buildWeatherLayer(),
              _buildTrajectoryLayer(),
              _buildClusteredMarkerLayer(),
            ],
          ),

          _buildTopBar(),
          _buildBottomMenu(),
          _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildWeatherLayer() {
    return Selector<FlightProvider, bool>(
      selector: (_, p) => p.isWeatherLayerVisible,
      builder: (context, isVisible, _) {
        if (!isVisible) return const SizedBox.shrink();
        return TileLayer(
          urlTemplate: 'https://tile.openweathermap.org/map/clouds_new/{z}/{x}/{y}.png?appid=$_weatherApiKey',
          tileBuilder: (context, tileWidget, tile) => Opacity(opacity: 0.5, child: tileWidget),
        );
      },
    );
  }

  Widget _buildTrajectoryLayer() {
    return Selector<FlightProvider, Map<String, dynamic>>(
      selector: (_, p) => {
        'icao': p.selectedFlightIcao,
        'path': p.selectedFlightPath,
      },
      builder: (context, data, _) {
        final path = data['path'] as List<LatLng>;
        if (data['icao'] == null || path.isEmpty) return const SizedBox.shrink();
        return PolylineLayer(
          polylines: [
            Polyline(
              points: path,
              color: AppColors.primary.withAlpha(204), // 0.8 opacity
              strokeWidth: 3.0,
              strokeCap: StrokeCap.round,
            ),
          ],
        );
      },
    );
  }

  Widget _buildClusteredMarkerLayer() {
    return Consumer<FlightProvider>(
      builder: (context, provider, _) {
        final markers = provider.flights
            .where((f) => f.latitude != null && f.longitude != null)
            .map((flight) {
          final isSelected = flight.icao24 == provider.selectedFlightIcao;
          return Marker(
            point: LatLng(flight.latitude!, flight.longitude!),
            width: 60,
            height: 60,
            child: GestureDetector(
              onTap: () => _showFlightDetails(context, flight),
              child: _SmoothAircraftMarker(flight: flight, isSelected: isSelected),
            ),
          );
        }).toList();

        return MarkerClusterLayerWidget(
          options: MarkerClusterLayerOptions(
            maxClusterRadius: 45,
            size: const Size(40, 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(50),
            markers: markers,
            builder: (context, clusterMarkers) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColors.primary.withAlpha(178), // 0.7 opacity
                  border: Border.all(color: Colors.white24),
                ),
                child: Center(
                  child: Text(
                    clusterMarkers.length.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.background.withAlpha(242), Colors.transparent], // 0.95 opacity
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withAlpha(229), // 0.9 opacity
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      onChanged: (v) => Provider.of<FlightProvider>(context, listen: false).setSearchQuery(v),
                      decoration: const InputDecoration(
                        hintText: "Search flight, ICAO, country...",
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: Colors.white38, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _buildStatBadge(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatBadge() {
    return Consumer<FlightProvider>(
      builder: (context, p, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withAlpha(229),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.secondary.withAlpha(76)), // 0.3 opacity
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${p.flights.length}",
              style: const TextStyle(color: AppColors.secondary, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const Text(
              "ONLINE",
              style: TextStyle(color: AppColors.textSecondary, fontSize: 7, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomMenu() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface.withAlpha(242),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(76), blurRadius: 20, offset: const Offset(0, 5)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBottomIcon(Icons.radar, "RADAR", isActive: true),
            _buildBottomIcon(Icons.cloud_queue, "WEATHER", 
                onTap: () => Provider.of<FlightProvider>(context, listen: false).toggleWeatherLayer()),
            _buildBottomIcon(Icons.analytics_outlined, "STATS", 
                onTap: () => _scaffoldKey.currentState?.openDrawer()),
            _buildBottomIcon(Icons.settings_outlined, "SETTINGS"),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomIcon(IconData icon, String label, {VoidCallback? onTap, bool isActive = false}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? AppColors.primary : Colors.white60, size: 22),
          const SizedBox(height: 4),
          Text(
            label, 
            style: TextStyle(
              color: isActive ? AppColors.primary : Colors.white38, 
              fontSize: 8, 
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Selector<FlightProvider, bool>(
      selector: (_, p) => p.isLoading,
      builder: (context, isLoading, _) {
        if (!isLoading) return const SizedBox.shrink();
        return Positioned(
          top: 100,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface.withAlpha(204),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  ),
                  SizedBox(width: 10),
                  Text("Updating radar...", style: TextStyle(color: Colors.white, fontSize: 11)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SmoothAircraftMarker extends StatelessWidget {
  final Flight flight;
  final bool isSelected;

  const _SmoothAircraftMarker({required this.flight, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: flight.heading ?? 0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOut,
      builder: (context, rotation, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surface.withAlpha(204),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  flight.callsign,
                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            Transform.rotate(
              angle: rotation * (3.14159265 / 180),
              child: Icon(
                Icons.airplanemode_active,
                color: isSelected ? AppColors.primary : AppColors.secondary,
                size: isSelected ? 28 : 20,
                shadows: isSelected ? [
                  const Shadow(color: AppColors.primary, blurRadius: 10),
                ] : null,
              ),
            ),
          ],
        );
      },
    );
  }
}
