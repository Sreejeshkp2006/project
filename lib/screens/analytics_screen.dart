import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/energy_provider.dart';
import '../services/pdf_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final energyProvider = context.watch<EnergyProvider>();
    final devices = energyProvider.devices;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text('Energy Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final pdfFile = await PdfService().generateReport(
                devices, 
                energyProvider.totalDailyEnergyKWh, 
                energyProvider.totalDailyCost
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Report generated: ${pdfFile.path}')),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildChartCard('Device-wise Consumption (kWh)', _buildPieChart(devices, energyProvider.totalDailyEnergyKWh)),
            const SizedBox(height: 24),
            _buildChartCard('Usage Proportion', _buildBarChart(devices)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          SizedBox(height: 250, child: chart),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<dynamic> devices, double total) {
    if (devices.isEmpty) return const Center(child: Text('No data'));
    
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: devices.asMap().entries.map((entry) {
                final device = entry.value;
                final percentage = total > 0 ? (device.dailyEnergyKWh / total * 100).toStringAsFixed(1) : "0";
                return PieChartSectionData(
                  value: device.dailyEnergyKWh,
                  title: '$percentage%',
                  color: Colors.primaries[entry.key % Colors.primaries.length],
                  radius: 50,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: devices.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 12, height: 12, color: Colors.primaries[entry.key % Colors.primaries.length]),
                    const SizedBox(width: 8),
                    Expanded(child: Text(entry.value.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(List<dynamic> devices) {
    if (devices.isEmpty) return const Center(child: Text('No data'));
    
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index >= 0 && index < devices.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(devices[index].name, style: const TextStyle(fontSize: 10)),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: devices.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.dailyEnergyKWh,
                color: Colors.green.shade400,
                width: 25,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: devices.map((d) => d.dailyEnergyKWh).reduce((a, b) => a > b ? a : b) * 1.2,
                  color: Colors.green.withOpacity(0.05),
                ),
              )
            ],
          );
        }).toList(),
      ),
    );
  }
}
