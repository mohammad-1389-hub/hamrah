import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/planner_service.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/weekly_chart.dart';

/// صفحه آمار و گزارش: پیشرفت، صرفه‌جویی تخمینی و نمودار هفتگی.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final tasks = state.tasks;

    final total = tasks.length;
    final done = tasks.where((t) => t.isDone).length;
    final pending = total - done;
    final progress = total == 0 ? 0.0 : done / total;

    final todayTasks = state.tasksForDay(now);
    final todayDone = todayTasks.where((t) => t.isDone).length;

    // صرفه‌جویی تخمینی بر اساس همه کارهای دارای موقعیت (انجام‌شده و نشده).
    final plan = PlannerService.buildPlan(
      tasks: tasks,
      origin: state.origin,
      includeCompleted: true,
    );

    // عملکرد ۷ روز اخیر بر اساس زمان تکمیل هر کار.
    final days = <DayStat>[];
    for (var i = 6; i >= 0; i--) {
      final day = dateOnly(now).subtract(Duration(days: i));
      final count = tasks
          .where((t) =>
              t.isDone &&
              t.completedAt != null &&
              isSameDay(t.completedAt!, day))
          .length;
      days.add(
        DayStat(
          label: weekdayShortName(day),
          count: count,
          isToday: isSameDay(day, now),
        ),
      );
    }
    var weekDone = 0;
    for (final d in days) {
      weekDone += d.count;
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'آمار و گزارش',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'عملکرد شما در همراه',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'میزان پیشرفت',
                      value: '${toFa((progress * 100).round())}٪',
                      subtitle: '${toFa(done)} از ${toFa(total)} کار',
                      icon: Icons.trending_up_rounded,
                      accent: AppColors.turquoise,
                      progress: progress,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'انجام‌شده',
                      value: toFa(done),
                      subtitle: 'کار تکمیل‌شده',
                      icon: Icons.check_circle_rounded,
                      accent: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'در انتظار',
                      value: toFa(pending),
                      subtitle: 'کار باقی‌مانده',
                      icon: Icons.pending_actions_rounded,
                      accent: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'امروز',
                      value: '${toFa(todayDone)} از ${toFa(todayTasks.length)}',
                      subtitle: 'کار امروز انجام شد',
                      icon: Icons.today_rounded,
                      accent: AppColors.navyMid,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ---------------------- صرفه‌جویی ----------------------
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.22),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    decoration: const BoxDecoration(gradient: navyGradient),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.savings_rounded,
                                color: AppColors.turquoiseLight,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'زمان تخمینی صرفه‌جویی‌شده',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          formatMinutes(plan.savedMinutes),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          plan.hasSavings
                              ? '${formatKm(plan.savedKm)} مسافت کمتر • ${toFa(plan.groupedTripsSaved)} سفر کمتر با گروه‌بندی کارهای نزدیک'
                              : 'با ثبت چند کار نزدیک به هم، صرفه‌جویی شما اینجا نمایش داده می‌شود.',
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.8,
                            color: Color(0xCCFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ---------------------- نمودار هفتگی ----------------------
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'عملکرد هفتگی',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.turquoiseSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${toFa(weekDone)} کار در ۷ روز',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'تعداد کارهای انجام‌شده در هر روز',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    WeeklyBarChart(days: days),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'زمان و مسافت صرفه‌جویی از مقایسه مسیر بهینه گروه‌بندی‌شده با رفت‌وبرگشت جداگانه برای هر کار به‌دست می‌آید و تخمینی است.',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final double? progress;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final factor = progress!.clamp(0.0, 1.0).toDouble();
                return Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      width: constraints.maxWidth * factor,
                      decoration: BoxDecoration(
                        gradient: turquoiseGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
