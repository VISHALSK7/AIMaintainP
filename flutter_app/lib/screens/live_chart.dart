import 'dart:async';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LiveChartWidget extends StatefulWidget {
  const LiveChartWidget({Key? key}) : super(key: key);
  @override
  _LiveChartWidgetState createState() => _LiveChartWidgetState();
}

class _LiveChartWidgetState extends State<LiveChartWidget> {
  List<FlSpot> spots = [];
  double x = 0;
  Timer? timer;
  final rnd = Random();

  @override
  void initState() {
    super.initState();
    // seed data
    for (int i = 0; i < 20; i++) {
      spots.add(FlSpot(x, 20 + rnd.nextDouble()*5));
      x += 1;
    }
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {
        spots.add(FlSpot(x, 20 + rnd.nextDouble()*10));
        if (spots.length > 50) spots.removeAt(0);
        x += 1;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LineChart(LineChartData(
      minX: spots.first.x,
      maxX: spots.last.x,
      minY: 0,
      maxY: 100,
      lineBarsData: [
        LineChartBarData(spots: spots, isCurved: true, dotData: FlDotData(show: false))
      ],
      titlesData: FlTitlesData(show: false),
      gridData: FlGridData(show: true),
      borderData: FlBorderData(show: true),
    ));
  }
}
