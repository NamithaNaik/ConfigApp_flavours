import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class FftChart extends StatelessWidget {
  final List<FlSpot> values; // Chart data points
  final String name; // Dataset name
  final double fundamentalFreq;
  final List<double> harmonicFreq;
  final List<double> harmonicVal;
  final List<double> subHarmonicFreq;
  final List<double> subHarmonicVal;
  final List<double> interHarmonicFreq;
  final List<double> interHarmonicVal;
  final String freqUnit;
  final String quality;
  final String info;

  FftChart({
    required this.values,
    required this.name,
    required this.fundamentalFreq,
    required this.harmonicFreq,
    required this.harmonicVal,
    required this.subHarmonicFreq,
    required this.subHarmonicVal,
    required this.interHarmonicFreq,
    required this.interHarmonicVal,
    required this.freqUnit,
    required this.quality,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate min/max X and Y based on your data
    double minX = values.isNotEmpty ? values.map((e) => e.x).reduce((a, b) => a < b ? a : b) : 0;
    double maxX = values.isNotEmpty ? values.map((e) => e.x).reduce((a, b) => a > b ? a : b) : 10;
    double minY = values.isNotEmpty ? values.map((e) => e.y).reduce((a, b) => a < b ? a : b) : 0;
    double maxY = values.isNotEmpty ? values.map((e) => e.y).reduce((a, b) => a > b ? a : b) : 10;

   

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom:15.0),
          child: Text(info),
        ),
        Expanded(
          child: LineChart(
                LineChartData(
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: values,
                      isCurved: true,
                      color: Colors.black,
                      barWidth: 2,
                      belowBarData: BarAreaData(show: false),
                      dotData: const FlDotData(
                        show: false,
                      ),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true,
                      reservedSize: 50)
                      ,
                      
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: Text(freqUnit == 'cpm' ? 'CPM' : 'Hz'),
                      sideTitles: const SideTitles(showTitles: true,
                      reservedSize: 40),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    )
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: true),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    handleBuiltInTouches: true,  // This enables touch gestures (pan, zoom)
                  ),
                  extraLinesData: _getExtraLinesData(), // Add annotations
                ),
              ),
        ),
      ],
    );
      
  }

  // Method to create harmonic and subharmonic limit lines (annotations)
  ExtraLinesData _getExtraLinesData() {
    List<HorizontalLine> extraLines = [];

    // Add the fundamental frequency line
    extraLines.add(
      HorizontalLine(
        y: freqUnit == 'cpm' ? fundamentalFreq * 60 : fundamentalFreq,
        color: Colors.blue,
        strokeWidth: 1,
        label: HorizontalLineLabel(
          show: true,
          labelResolver: (line) => '1X: ${line.y.toStringAsFixed(2)}',
          alignment: Alignment.centerRight,
        ),
      ),
    );

    // Add harmonic lines
    for (int i = 0; i < harmonicFreq.length; i++) {
      extraLines.add(
        HorizontalLine(
          y: freqUnit == 'cpm' ? harmonicVal[i] * 60 : harmonicVal[i],
          color: Colors.orange,
          strokeWidth: 1,
          label: HorizontalLineLabel(
            show: true,
            labelResolver: (line) =>
                '${harmonicFreq[i]}X: ${(freqUnit == 'cpm' ? harmonicVal[i] * 60 : harmonicVal[i]).toStringAsFixed(2)}',
            alignment: Alignment.centerRight,
          ),
        ),
      );
    }

    // Add subharmonic lines
    for (int i = 0; i < subHarmonicFreq.length; i++) {
      extraLines.add(
        HorizontalLine(
          y: freqUnit == 'cpm' ? subHarmonicVal[i] * 60 : subHarmonicVal[i],
          color: Colors.yellow,
          strokeWidth: 1,
          label: HorizontalLineLabel(
            show: true,
            labelResolver: (line) =>
                '${subHarmonicFreq[i]}X: ${(freqUnit == 'cpm' ? subHarmonicVal[i] * 60 : subHarmonicVal[i]).toStringAsFixed(2)}',
            alignment: Alignment.centerRight,
          ),
        ),
      );
    }

    // Add interharmonic lines
    for (int i = 0; i < interHarmonicFreq.length; i++) {
      extraLines.add(
        HorizontalLine(
          y: freqUnit == 'cpm' ? interHarmonicVal[i] * 60 : interHarmonicVal[i],
          color: Colors.green,
          strokeWidth: 1,
          label: HorizontalLineLabel(
            show: true,
            labelResolver: (line) =>
                '${interHarmonicFreq[i]}X: ${(freqUnit == 'cpm' ? interHarmonicVal[i] * 60 : interHarmonicVal[i]).toStringAsFixed(2)}',
            alignment: Alignment.centerRight,
          ),
        ),
      );
    }

    return ExtraLinesData(horizontalLines: extraLines);
  }
}