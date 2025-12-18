import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/growth.dart';
import '../models/who.dart';

class GrowthCharts extends StatelessWidget {
  final List<Growth> growths;
  final List<WhoData> whoWeight;
  final List<WhoData> whoHeight;
  final List<WhoData> whoHead;
  final int index;

  const GrowthCharts({
    super.key,
    required this.index,
    required this.growths,
    required this.whoWeight,
    required this.whoHeight,
    required this.whoHead,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        [
          _buildSingleChart("Berat Badan (kg)", growths, whoWeight, "weight"),
          _buildSingleChart("Panjang Badan (cm)", growths, whoHeight, "height"),
          _buildSingleChart("Lingkar Kepala (cm)", growths, whoHead, "head"),
        ][index],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSingleChart(
    String title,
    List<Growth> growths,
    List<WhoData> whoData,
    String type,
  ) {
    final sortedGrowth = [...growths]
      ..sort((a, b) => a.date.compareTo(b.date));

    final List<FlSpot> growthSpots = [];
    final List<FlSpot> whoSpots = [];

    double maxY = 0;

    for (int i = 0; i < sortedGrowth.length; i++) {
      final growth = sortedGrowth[i];
      final who = i < whoData.length ? whoData[i] : whoData.last;

      double g = 0, w = 0;

      switch (type) {
        case "weight":
          g = growth.weight;
          w = who.m;
          break;
        case "height":
          g = growth.height;
          w = who.m;
          break;
        case "head":
          g = growth.headCirc;
          w = who.m;
          break;
      }

      // 🔴 GESER SEMUA X +1
      growthSpots.add(FlSpot((i + 1).toDouble(), g));
      whoSpots.add(FlSpot((i + 1).toDouble(), w));

      maxY = [maxY, g, w].reduce((a, b) => a > b ? a : b);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: LineChart(
            LineChartData(
              minX: 1,
              maxX: 60,
              minY: 0,
              maxY: maxY + 5,

              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 10,
              ),

              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) =>
                        Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 6,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt() - 1;
                      if (index < 0 || index >= sortedGrowth.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'B${index + 1}',
                          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w500),
                        ),
                      );
                    },
                  ),
                ),
              ),

              borderData: FlBorderData(show: false),

              lineBarsData: [
                LineChartBarData(
                  spots: growthSpots,
                  isCurved: true,
                  color: Colors.green.shade600,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                ),
                LineChartBarData(
                  spots: whoSpots,
                  isCurved: true,
                  color: Colors.red.shade400,
                  barWidth: 2,
                  dotData: FlDotData(show: false),
                ),
              ],
            ),
          
          ),
        ),
      ],
    );
  }
}
