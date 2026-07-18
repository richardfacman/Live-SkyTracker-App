import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import '../providers/flight_provider.dart';

class StatsDrawer extends StatelessWidget {
  const StatsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Consumer<FlightProvider>(
        builder: (context, provider, _) {
          final flights = provider.flights;
          final emergency = provider.emergencyFlights;
          
          final countries = flights.map((f) => f.originCountry).toSet().length;
          
          return Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildStatCard("Total Flights", "${flights.length}", Icons.airplanemode_active, AppColors.primary),
                    _buildStatCard("Countries", "$countries", Icons.public, AppColors.success),
                    _buildStatCard("Emergencies", "${emergency.length}", Icons.warning_amber_rounded, 
                        emergency.isNotEmpty ? AppColors.danger : AppColors.textSecondary),
                    
                    const SizedBox(height: 24),
                    const Text("TOP AIRLINES", style: AppStyles.labelSmall),
                    const SizedBox(height: 12),
                    ..._buildAirlineList(flights),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 60, 16, 20),
      color: AppColors.surface,
      child: const Row(
        children: [
          Icon(Icons.analytics_outlined, color: AppColors.primary, size: 28),
          SizedBox(width: 12),
          Text("SKY ANALYTICS", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppStyles.labelSmall),
              Text(value, style: AppStyles.valueMedium.copyWith(fontSize: 20)),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAirlineList(List<dynamic> flights) {
    final Map<String, int> counts = {};
    for (var f in flights) {
      final name = f.airline ?? "Private";
      counts[name] = (counts[name] ?? 0) + 1;
    }
    
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.take(5).map((e) => Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(e.key, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text("${e.value}", style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ],
      ),
    )).toList();
  }
}
