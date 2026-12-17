import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/plan.dart';
import '../models/task.dart';
import '../services/planner_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/priority_badge.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';

/// صفحه برنامه هوشمند: گروه‌بندی کارهای نزدیک و مسیر پیشنهادی.
class SmartPlanScreen extends StatelessWidget {
  const SmartPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final plan = PlannerService.buildPlan(
      tasks: state.tasks,
      origin: state.origin,
    );

    final routeCards = <Widget>[];
    var routeCounter = 0;
    for (var i = 0; i < plan.clusters.length; i++) {
      final cluster = plan.clusters[i];
      if (cluster.isGrouped) routeCounter++;
      routeCards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _RouteCard(
            cluster: cluster,
            color: routePalette[i % routePalette.length],
            routeNumber: cluster.isGrouped ? routeCounter : null,
            startTime: plan.startTime,
            state: state,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'برنامه هوشمند',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'کارهای نزدیک را در یک مسیر و یک نوبت انجام دهید.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),

              if (plan.isEmpty)
                const EmptyState(
                  icon: Icons.auto_awesome_rounded,
                  title: 'برنامه‌ای برای نمایش نیست',
                  subtitle:
                      'کارهای باقی‌مانده‌تان را ثبت کنید تا همراه، کارهای نزدیک را پیدا کند و مسیر بهینه را پیشنهاد دهد.',
                )
              else ...[
                _PlanSummaryCard(plan: plan),
                const SizedBox(height: 20),
              ],

              if (routeCards.isNotEmpty) ...[
                const Text(
                  'مسیرهای پیشنهادی',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'برای ویرایش یا تغییر موقعیت، روی هر ایستگاه بزنید.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ...routeCards,
              ],

              if (plan.withoutLocation.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      'بدون موقعیت مکانی',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        toFa(plan.withoutLocation.length),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'این کارها موقعیت ندارند. با ویرایش کار و انتخاب موقعیت روی نقشه، در گروه‌بندی هوشمند قرار می‌گیرند.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final task in plan.withoutLocation)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TaskCard(
                      task: task,
                      onToggle: () => state.toggleDone(task),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddEditTaskScreen(task: task),
                        ),
                      ),
                      onDelete: () => state.deleteTask(task),
                    ),
                  ),
              ],

              if (!plan.isEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: AppColors.navy,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'الگوریتم همراه کارهای نزدیک‌تر از ۱٫۵ کیلومتر را یک گروه می‌کند، ترتیب مراجعه را با روش نزدیک‌ترین همسایه و کمی اولویت‌بندی انتخاب می‌کند و زمان و مسافت را با حالت رفت‌وبرگشت جداگانه برای هر کار مقایسه می‌کند. اعداد نمایش‌داده‌شده تخمینی هستند.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.8,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanSummaryCard extends StatelessWidget {
  final DailyPlan plan;

  const _PlanSummaryCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: const BoxDecoration(gradient: navyGradient),
          child: Stack(
            children: [
              Positioned(
                top: -60,
                left: -30,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    color: AppColors.turquoise.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.turquoiseLight,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'شروع پیشنهادی',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xB3FFFFFF),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatClock(plan.startTime),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${toFa(plan.totalTasks)} کار',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (plan.hasSavings)
                      Text(
                        'با این برنامه حدود ${formatMinutes(plan.savedMinutes)} و ${formatKm(plan.savedKm)} کمتر جابه‌جا می‌شوید.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.8,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      )
                    else
                      const Text(
                        'چند کار نزدیک به هم با موقعیت مکانی ثبت کنید تا صرفه‌جویی را ببینید.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.8,
                          color: Color(0xCCFFFFFF),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: 'زمان کل برنامه',
                            value: formatMinutes(plan.totalMinutes),
                          ),
                        ),
                        Expanded(
                          child: _HeroStat(
                            label: 'مسافت کل',
                            value: formatKm(plan.totalDistanceKm),
                          ),
                        ),
                        Expanded(
                          child: _HeroStat(
                            label: 'سفر کمتر',
                            value: toFa(plan.groupedTripsSaved),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xB3FFFFFF)),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  final TaskCluster cluster;
  final Color color;
  final int? routeNumber;
  final DateTime startTime;
  final AppState state;

  const _RouteCard({
    required this.cluster,
    required this.color,
    required this.routeNumber,
    required this.startTime,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final hasSaving = cluster.savedMinutes > 0;
    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  routeNumber != null
                      ? Icons.route_rounded
                      : Icons.place_rounded,
                  size: 20,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routeNumber != null
                          ? 'مسیر ${toFa(routeNumber!)} • ${toFa(cluster.stopCount)} کار نزدیک'
                          : 'سفر مستقل',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      routeNumber != null
                          ? 'یک نوبت به‌جای ${toFa(cluster.stopCount)} نوبت جداگانه'
                          : 'مکان نزدیک دیگری برای همراهی پیدا نشد',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasSaving) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.turquoiseSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.savings_rounded,
                    size: 15,
                    color: AppColors.navy,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'صرفه‌جویی ${formatMinutes(cluster.savedMinutes)} و ${formatKm(cluster.savedKm)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          for (var i = 0; i < cluster.stops.length; i++)
            _StopRow(
              stop: cluster.stops[i],
              color: color,
              isLast: i == cluster.stops.length - 1,
              startTime: startTime,
              onTap: () => _openEdit(context, cluster.stops[i].task),
              onToggle: () => state.toggleDone(cluster.stops[i].task),
            ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.straighten_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مسافت کل مسیر: ${formatKm(cluster.routeDistanceKm)} • زمان کل: ${formatMinutes(cluster.totalMinutes)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context, Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
    );
  }
}

class _StopRow extends StatelessWidget {
  final PlanStop stop;
  final Color color;
  final bool isLast;
  final DateTime startTime;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _StopRow({
    required this.stop,
    required this.color,
    required this.isLast,
    required this.startTime,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final task = stop.task;
    final arrivedAt = startTime.add(Duration(minutes: stop.arrivalOffsetMinutes));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Text(
                toFa(stop.order),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 58,
                color: color.withValues(alpha: 0.25),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: task.isDone
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formatClock(arrivedAt),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatMinutes(task.durationMinutes),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.directions_car_rounded,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          stop.order == 1
                              ? 'از مبدأ ${formatKm(stop.distanceFromPrevKm)} • ${formatMinutes(stop.travelMinutesFromPrev)}'
                              : 'از ایستگاه قبل ${formatKm(stop.distanceFromPrevKm)} • ${formatMinutes(stop.travelMinutesFromPrev)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (task.address.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            task.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  PriorityBadge(priority: task.priority),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 2),
          child: IconButton(
            tooltip: task.isDone ? 'برگشت به انجام‌نشده' : 'انجام شد',
            onPressed: onToggle,
            icon: Icon(
              task.isDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: task.isDone
                  ? AppColors.turquoise
                  : const Color(0xFFB9C5D3),
            ),
          ),
        ),
      ],
    );
  }
}
