import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../utils/formatters.dart';

class DayStat {
  final String label;
  final int count;
  final bool isToday;

  const DayStat({required this.label, required this.count, this.isToday = false});
}

/// نمودار میله‌ای سبک و بدون وابستگی بیرونی برای عملکرد هفتگی.
class WeeklyBarChart extends StatelessWidget {
  final List<DayStat> days;

  const WeeklyBarChart({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    var maxCount = 0;
    for (final d in days) {
      if (d.count > maxCount) maxCount = d.count;
    }
    final maxY = maxCount == 0 ? 1 : maxCount;

    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      toFa(day.count),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: day.isToday
                            ? AppColors.turquoise
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final ratio = day.count / maxY;
                          final height = day.count == 0
                              ? 6.0
                              : (constraints.maxHeight * ratio)
                                  .clamp(10.0, constraints.maxHeight)
                                  .toDouble();
                          return Align(
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              width: 22,
                              height: height,
                              decoration: BoxDecoration(
                                gradient: day.isToday ? turquoiseGradient : null,
                                color: day.isToday
                                    ? null
                                    : AppColors.navy.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: day.isToday
                            ? AppColors.navy
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        day.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: day.isToday
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
