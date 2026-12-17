import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/task.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';

/// صفحه خانه: خلاصه امروز و لیست کارهای امروز.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context, Task task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'حذف کار',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text('کار «${task.title}» برای همیشه حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'انصراف',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
  }

  void _openEdit(BuildContext context, Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
    );
  }

  Future<void> _toggle(BuildContext context, Task task) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await state.toggleDone(task);
    final done = !task.isDone;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1400),
          content: Text(
            done ? '«${task.title}» انجام شد. آفرین!' : '«${task.title}» به کارهای باقی‌مانده برگشت.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final todayTasks = state.tasksForDay(now);
    final doneCount = todayTasks.where((t) => t.isDone).length;
    final remaining = todayTasks.length - doneCount;
    final progress = todayTasks.isEmpty ? 0.0 : doneCount / todayTasks.length;

    final overdue = state.tasks
        .where((t) =>
            !t.isDone && dateOnly(t.dueDate).isBefore(dateOnly(now)))
        .toList();

    final name = (state.user?.name ?? '').trim();
    final initial = name.isNotEmpty ? name.substring(0, 1) : 'ه';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------ سربرگ ------------------------
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${greetingFor(now)}،',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name.isEmpty ? 'کاربر همراه' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      gradient: turquoiseGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: AppColors.turquoise,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatJalaliDate(now),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ---------------------- کارت اصلی ----------------------
              Container(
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
                          top: -50,
                          left: -40,
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              color: AppColors.turquoise.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'کارهای امروز',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Color(0xB3FFFFFF),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              toFa(todayTasks.length),
                                              style: const TextStyle(
                                                fontSize: 40,
                                                fontWeight: FontWeight.w700,
                                                height: 1.1,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 7),
                                              child: Text(
                                                ' کار',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xB3FFFFFF),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 70,
                                    height: 70,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox(
                                          width: 70,
                                          height: 70,
                                          child: CircularProgressIndicator(
                                            value: progress,
                                            strokeWidth: 7,
                                            strokeCap: StrokeCap.round,
                                            backgroundColor:
                                                Colors.white.withValues(
                                                    alpha: 0.14),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(
                                              AppColors.turquoiseLight,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${toFa((progress * 100).round())}٪',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: _MiniStat(
                                      label: 'انجام‌شده',
                                      value: toFa(doneCount),
                                      icon: Icons.check_circle_rounded,
                                      color: AppColors.turquoiseLight,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _MiniStat(
                                      label: 'باقی‌مانده',
                                      value: toFa(remaining),
                                      icon: Icons.pending_actions_rounded,
                                      color: const Color(0xFFFBBF24),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton.icon(
                                onPressed: () => _openAdd(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.turquoise,
                                  foregroundColor: AppColors.navyDark,
                                ),
                                icon: const Icon(Icons.add_rounded, size: 22),
                                label: const Text('افزودن کار جدید'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ---------------------- کارهای امروز ----------------------
              _SectionTitle(
                title: 'کارهای امروز',
                count: toFa(todayTasks.length),
              ),
              const SizedBox(height: 12),
              if (todayTasks.isEmpty)
                EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'امروز کاری ثبت نکرده‌اید',
                  subtitle:
                      'اولین کار امروز را اضافه کنید تا همراه، مسیر و برنامه هوشمندی برایتان بسازد.',
                  action: TextButton.icon(
                    onPressed: () => _openAdd(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('افزودن کار'),
                  ),
                )
              else
                for (final task in todayTasks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TaskCard(
                      task: task,
                      onToggle: () => _toggle(context, task),
                      onTap: () => _openEdit(context, task),
                      onConfirmDelete: () => _confirmDelete(context, task),
                      onDelete: () => state.deleteTask(task),
                    ),
                  ),

              // ---------------------- عقب‌افتاده‌ها ----------------------
              if (overdue.isNotEmpty) ...[
                const SizedBox(height: 14),
                _SectionTitle(
                  title: 'کارهای عقب‌افتاده',
                  count: toFa(overdue.length),
                ),
                const SizedBox(height: 12),
                for (final task in overdue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TaskCard(
                      task: task,
                      onToggle: () => _toggle(context, task),
                      onTap: () => _openEdit(context, task),
                      onConfirmDelete: () => _confirmDelete(context, task),
                      onDelete: () => state.deleteTask(task),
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

class _SectionTitle extends StatelessWidget {
  final String title;
  final String count;

  const _SectionTitle({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.navy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            count,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
