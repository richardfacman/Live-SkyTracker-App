import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../../domain/entities/flight.dart';
import '../../ai/prediction_service.dart';
import '../../core/di/dependency_injection.dart';
import '../../data/repositories/airline_repository.dart';

class FlightDetailsSheet extends StatelessWidget {
  final Flight flight;
  final VoidCallback onClose;

  const FlightDetailsSheet({
    super.key,
    required this.flight,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final speedKnots = (flight.velocity ?? 0) * 1.94384;
    final baroAltitudeFeet = (flight.altitude ?? 0) * 3.28084;
    final vertRateFpm = (flight.verticalRate ?? 0) * 196.85;

    final logoUrl = sl<AirlineRepository>().getLogoUrl(flight.callsign);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: FutureBuilder<Map<String, dynamic>>(
        future: sl<PredictionService>().analyzeFlight(flight),
        builder: (context, snapshot) {
          final analysis = snapshot.data ?? {};
          final statusColor = _getStatusColor(flight.status);
          final weather = analysis['weather'] ?? {};

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25), // 0.1 opacity
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: logoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: logoUrl,
                                placeholder: (context, url) => const Icon(Icons.flight_takeoff, color: AppColors.primary),
                                errorWidget: (context, url, error) => const Icon(Icons.flight_takeoff, color: AppColors.primary),
                              ),
                            )
                          : const Icon(Icons.flight_takeoff, color: AppColors.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            flight.callsign.isNotEmpty ? flight.callsign : "ICAO: ${flight.icao24}",
                            style: AppStyles.heading,
                          ),
                          Text(flight.airline ?? "Private Operator", style: AppStyles.subHeading.copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                    _buildStatusChip(flight.status ?? "EN ROUTE", statusColor),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricItem("SQUAWK", flight.squawk ?? "N/A"),
                    _buildMetricItem("COUNTRY", flight.originCountry),
                    _buildMetricItem("SOURCE", flight.sourceText),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.0),
                  child: Divider(color: Colors.white10, height: 1),
                ),
                _buildDataGrid([
                  _buildDataCell("GROUNDSPEED", "${speedKnots.toStringAsFixed(0)} kt", Icons.speed),
                  _buildDataCell("ALTITUDE", "${baroAltitudeFeet.toStringAsFixed(0)} ft", Icons.height),
                  _buildDataCell("VERT RATE", "${vertRateFpm.toStringAsFixed(0)} fpm", Icons.vertical_align_center),
                  _buildDataCell("TRACK", "${flight.heading?.toStringAsFixed(0)}°", Icons.explore_outlined),
                ]),
                const SizedBox(height: 24),
                
                // AI Insights & Weather Section
                _buildAiSection(analysis, weather, flight),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAiSection(Map<String, dynamic> analysis, Map<String, dynamic> weather, Flight flight) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(8), // 0.03 opacity
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.psychology, size: 16, color: AppColors.secondary),
              SizedBox(width: 8),
              Text("AI ANALYSIS & WEATHER", style: AppStyles.labelSmall),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildAiMetric("Safety Score", "${(100 - (flight.riskScore ?? 0)).toStringAsFixed(0)}%", 
                  color: (flight.riskScore ?? 0) > 40 ? AppColors.danger : AppColors.success),
              _buildAiMetric("Fuel Rate", "${(analysis['fuel_kg_hr'] as double? ?? 0).toStringAsFixed(0)} kg/h"),
              _buildAiMetric("CO2 Impact", "${(analysis['co2_kg_hr'] as double? ?? 0).toStringAsFixed(0)} kg/h"),
            ],
          ),
          if (weather.isNotEmpty) ...[
            const Divider(color: Colors.white10, height: 24),
            Row(
              children: [
                _buildAiMetric("Turbulence", (weather['turbulence_score'] as double? ?? 0).toStringAsFixed(1), 
                    color: (weather['turbulence_score'] as double? ?? 0) > 30 ? AppColors.accent : AppColors.success),
                _buildAiMetric("Visibility", "${(weather['visibility_score'] as double? ?? 0).toStringAsFixed(0)}%"),
                _buildAiMetric("Weather", weather['description'], color: AppColors.secondary),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppStyles.labelSmall),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildAiMetric(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color ?? Colors.white, fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'EMERGENCY': return AppColors.danger;
      case 'CLIMBING': return Colors.blueAccent;
      case 'DESCENDING': return Colors.orangeAccent;
      case 'CRUISING': return Colors.greenAccent;
      case 'TAXIING': return Colors.grey;
      default: return AppColors.primary;
    }
  }

  Widget _buildDataGrid(List<Widget> children) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      childAspectRatio: 2.8,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: children,
    );
  }

  Widget _buildDataCell(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(5), // 0.02 opacity
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary.withAlpha(102)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: AppStyles.labelSmall.copyWith(fontSize: 8)),
                Text(value, style: AppStyles.valueMedium.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
