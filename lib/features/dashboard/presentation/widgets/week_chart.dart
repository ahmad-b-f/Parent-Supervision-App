import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/time_format.dart';
import '../../domain/week_summary.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final maxY = summary.maxSeconds > 0
        ? summary.maxSeconds.toDouble() * 1.15
        : 60.0;

    return Semantics(
      label: weekSummarySemantics(summary),
      child: ExcludeSemantics(
        child: SizedBox(
          height: AppSize.chartHeight,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: AppSize.chartTitlesH,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= summary.days.length) {
                        return const SizedBox.shrink();
                      }
                      final bar = summary.days[idx];
                      return SideTitleWidget(
                        meta: meta,
                        space: AppSpace.s4,
                        child: Text(
                          shortWeekday(bar.day),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.tiny.copyWith(
                            color: bar.isToday
                                ? AppColors.onDark
                                : AppColors.onDarkMuted,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < summary.days.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: summary.days[i].totalSeconds.toDouble(),
                        width: AppSize.chartBarW,
                        color: summary.days[i].isToday
                            ? AppColors.accent
                            : AppColors.chartMuted,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.barTop),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            duration: AppSize.anim,
            curve: Curves.easeInOut,
          ),
        ),
      ),
    );
  }
}
