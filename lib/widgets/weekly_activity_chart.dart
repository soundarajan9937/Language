import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../theme/app_theme.dart';

class WeeklyActivityChart extends StatelessWidget {
  final List<DailyActivityPoint> points;

  const WeeklyActivityChart({super.key, required this.points});

  static const List<String> _weekdayLabels = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxCount = points.fold<int>(
      1,
      (maxVal, p) => p.count > maxVal ? p.count : maxVal,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '7-Day Learning Activity',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.map((point) {
                  final ratio = point.count / maxCount;
                  final label = _weekdayLabels[(point.day.weekday - 1) % 7];
                  final isToday = point.day.day == DateTime.now().day &&
                      point.day.month == DateTime.now().month;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${point.count}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: (ratio * 72).clamp(6.0, 72.0),
                          ),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (context, height, _) {
                            return Container(
                              width: 20,
                              height: point.count == 0 ? 6 : height,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  colors: isToday
                                      ? const [
                                          AppColors.primary,
                                          AppColors.secondary,
                                        ]
                                      : [
                                          AppColors.secondary.withValues(
                                            alpha: 0.55,
                                          ),
                                          AppColors.primary.withValues(
                                            alpha: 0.45,
                                          ),
                                        ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
