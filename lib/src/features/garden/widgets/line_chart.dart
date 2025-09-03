import 'package:application/src/core/domain/entities/plant_detail.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartWidget extends StatelessWidget {
  final List<TimeSeriesPoint> points;
  const LineChartWidget({required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return Center(child: Text("No data"));
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(show: true,
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), // <-- hide top labels
          bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: (points.length / 5).ceilToDouble(),
            getTitlesWidget: (v, meta) {
              final index = v.toInt().clamp(0, points.length - 1);
              final date = points[index].timestamp;
              return Text("${date.day}/${date.month}", style: TextStyle(fontSize: 10));
            },
          ),
        ),),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            spots: points.asMap().entries.map((e) {
              final index = e.key.toDouble();       // 0,1,2,...
              final value = e.value.value;          // metric value
              return FlSpot(index, value);
            }).toList(),          ),
        ],
      ),
    );
  }
}
