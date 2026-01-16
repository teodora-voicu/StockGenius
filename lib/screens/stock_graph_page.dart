// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tinycolor2/tinycolor2.dart';
import '../domain/stock_data.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class StockGraph extends StatelessWidget {
  const StockGraph({
    super.key,
    required this.selectedSymbol1,
    required this.selectedName1,
    required this.selectedSymbol2,
    required this.selectedName2,
    required this.stockData1, // This should no longer be nullable
    required this.stockData2, // This should no longer be nullable
  });

  final String selectedSymbol1;
  final String selectedName1;
  final String? selectedSymbol2;
  final String? selectedName2;
  final StockData stockData1;
  final StockData? stockData2;

  @override
  Widget build(BuildContext context) {
    List<double>? stockValues1 = stockData1.data['close'].cast<double>();
    List<double>? stockValues2;
    if (stockData2 != null) {
      stockValues2 = stockData2!.data['close'].cast<double>();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 2, left: 10, right: 10, top: 20),
            child: Row(
                mainAxisAlignment: selectedSymbol2 == null ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedSymbol1,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        width: selectedSymbol2 != null ? 80 : 250,
                        child: Text(selectedName1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                            )),
                      )
                    ],
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '\$${stockValues1!.last.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: selectedSymbol2 != null ? 16 : 18, fontWeight: FontWeight.w500),
                  ),
                  if (selectedSymbol2 != null) const SizedBox(width: 30),
                  if (selectedSymbol2 != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedSymbol2!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(selectedName2!,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                              )),
                        )
                      ],
                    ),
                  if (selectedSymbol2 != null) const SizedBox(width: 10),
                  if (selectedSymbol2 != null)
                    Text(
                      '\$${stockValues2!.last.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    )
                ]),
          ),
          const SizedBox(height: 10),
          if (stockValues1.isNotEmpty)
            SizedBox(
              height: 350,
              child: StockGraphWidget(
                stockValues: stockValues1,
                stockValues2: stockValues2,
                symbol1: selectedSymbol1, // Passing the first symbol
                symbol2: selectedSymbol2,
              ),
            ),
        ],
      ),
    );
  }
}

class StockGraphWidget extends StatelessWidget {
  const StockGraphWidget({
    super.key,
    required this.stockValues,
    this.stockValues2,
    required this.symbol1,
    this.symbol2,
  });

  final List<double> stockValues;
  final List<double>? stockValues2;
  final String symbol1;
  final String? symbol2;

  double calculateIntervalY(List<double> combinedValues) {
    double minValue = combinedValues.reduce(min);
    double maxValue = combinedValues.reduce(max);

    double range = maxValue - minValue;
    double intervalY = range / 5; // We divide by the number of desired intervals
    intervalY = intervalY > 0 ? intervalY : 5; // Avoid zero intervals

    return intervalY.ceilToDouble(); // Round up to the nearest whole number for clean intervals
  }

  // Update minY and maxY to ensure all data fits within the chart
  double calculateMinY(List<double> combinedValues, double intervalY) {
    double minValue = combinedValues.reduce(min);
    return (minValue - intervalY).floorToDouble(); // Floor to ensure buffer below min value
  }

  double calculateMaxY(List<double> combinedValues, double intervalY) {
    double maxValue = combinedValues.reduce(max);
    return (maxValue + intervalY).ceilToDouble(); // Ceil to ensure buffer above max value
  }

  List<DateTime> getLast7BusinessDays() {
    List<DateTime> dates = [];
    DateTime now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      now = now.subtract(const Duration(days: 1));
      while (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
        now = now.subtract(const Duration(days: 1));
      }
      dates.add(now);
    }
    return dates.reversed.toList(); // Return in chronological order
  }

  @override
  Widget build(BuildContext context) {
    List<double> combinedValues = List.from(stockValues);
    if (stockValues2 != null) {
      combinedValues.addAll(stockValues2!);
    }
    List<DateTime> businessDates = getLast7BusinessDays();

    double intervalY = calculateIntervalY(combinedValues);
    double minY = calculateMinY(combinedValues, intervalY);
    double maxY = calculateMaxY(combinedValues, intervalY);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  if (value % intervalY < 0.01) {
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(
                        color: Color.fromARGB(255, 126, 126, 126),
                        fontSize: 13,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w300,
                      ),
                    );
                  }
                  return const Text('');
                },
                interval: intervalY,
                reservedSize: 33,
              ),
            ),
            bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      if (value.toInt() < businessDates.length) {
                        return Text(
                          DateFormat('d/M').format(businessDates[value.toInt()]), // Format as day/month
                          style: const TextStyle(
                            color: Color.fromARGB(255, 126, 126, 126),
                            fontSize: 13,
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w300,
                          ),
                        );
                      } else {
                        return const Text('');
                      }
                    },
                    interval: 1)),
          ),
          borderData: FlBorderData(
            show: false,
            border: Border.all(
              color: Colors.grey,
              width: 1,
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: stockValues.asMap().entries.map((entry) => FlSpot(entry.key.toDouble(), entry.value)).toList(),
              isCurved: false,
              color: Colors.greenAccent,
              barWidth: 3,
              isStrokeCapRound: true,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    TinyColor.fromColor(Colors.greenAccent).lighten(5).color.withOpacity(0.3),
                    Colors.greenAccent.withOpacity(0),
                  ],
                ),
              ),
              dotData: const FlDotData(show: false),
            ),
            if (stockValues2 != null) // Check if second set of data is not null
              LineChartBarData(
                spots: stockValues2!.asMap().entries.map((entry) => FlSpot(entry.key.toDouble(), entry.value)).toList(),
                isCurved: false,
                color: const Color.fromARGB(255, 136, 180, 255), // Different color for the second dataset
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      TinyColor.fromColor(Colors.blueAccent).lighten(5).color.withOpacity(0.3),
                      Colors.blueAccent.withOpacity(0),
                    ],
                  ),
                ),
              ),
          ],
          lineTouchData: LineTouchData(
            getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
              return spotIndexes.map((index) {
                return TouchedSpotIndicatorData(
                  FlLine(
                    color: const Color.fromARGB(255, 245, 123, 123).withOpacity(0.5),
                    strokeWidth: 2,
                    dashArray: [3, 3],
                  ),
                  FlDotData(
                    show: false,
                    getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                      radius: 8,
                      color: Colors.black,
                      strokeWidth: 2,
                      strokeColor: Colors.black,
                    ),
                  ),
                );
              }).toList();
            },
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              fitInsideVertically: true,
              fitInsideHorizontally: true,
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              getTooltipItems: (List<LineBarSpot> touchedSpots) {
                return touchedSpots.map((LineBarSpot touchedSpot) {
                  const TextStyle firstStyle = TextStyle(
                    color: Colors.white,
                    fontSize: 14.0,
                  );
                  const TextStyle secondStyle = TextStyle(
                    color: Colors.white,
                    fontSize: 13.0,
                    fontWeight: FontWeight.w200,
                  );

// Determine which symbol to display
                  String bottomText = touchedSpot.barIndex == 0 ? symbol1 : symbol2 ?? 'Unknown';
                  return LineTooltipItem(
                    '',
                    firstStyle,
                    children: <TextSpan>[
                      TextSpan(
                        text: '${touchedSpot.y.round()}\n',
                        style: firstStyle,
                      ),
                      const TextSpan(
                        text: '\n', // This adds an extra line break between the two spans
                        style: TextStyle(height: 0.1), // You can adjust the height property for the desired space
                      ),
                      TextSpan(
                        text: bottomText,
                        style: secondStyle,
                      ),
                    ],
                  );
                }).toList();
              },
            ),
            handleBuiltInTouches: true,
          ),
          gridData: const FlGridData(show: false),
        ),
      ),
    );
  }
}
