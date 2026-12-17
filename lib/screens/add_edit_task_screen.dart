import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/task.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/priority_badge.dart';
import 'location_picker_screen.dart';

/// فرم افزودن یا ویرایش کار.
class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  static const List<int> _durationOptions = [15, 30, 45, 60, 90, 120];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _addressCtrl;

  late int _priority;
  late int _duration;
  late DateTime _dueDate;
  double? _lat;
  double? _lng;
  bool _saving = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleCtrl = TextEditingController(text: task?.title ?? '');
    _descCtrl = TextEditingController(text: task?.description ?? '');
    _addressCtrl = TextEditingController(text: task?.address ?? '');
    _priority = task?.priority ?? Task.priorityMedium;
    _duration = task?.durationMinutes ?? 30;
    final now = DateTime.now();
    _dueDate = task != null
        ? dateOnly(task.dueDate)
        : DateTime(now.year, now.month, now.day);
    _lat = task?.lat;
    _lng = task?.lng;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final state = AppScope.of(context);
    final initial = (_lat != null && _lng != null)
        ? GeoPoint(lat: _lat!, lng: _lng!)
        : state.origin;
    final result = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initial: initial),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _lat = result.lat;
        _lng = result.lng;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = dateOnly(picked));
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final state = AppScope.of(context);
    final base = widget.task;

    final task = Task(
      id: base?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      lat: _lat,
      lng: _lng,
      priority: _priority,
      durationMinutes: _duration,
      dueDate: _dueDate,
      isDone: base?.isDone ?? false,
      completedAt: base?.completedAt,
      createdAt: base?.createdAt ?? DateTime.now(),
    );

    try {
      if (base == null) {
        await state.addTask(task);
      } else {
        await state.updateTask(task);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ذخیره نشد. دوباره تلاش کنید.')),
        );
      }
      return;
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            base == null
                ? 'کار «${task.title}» ثبت شد.'
                : 'تغییرات ذخیره شد.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = _lat != null && _lng != null;
    final today = dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'ویرایش کار' : 'افزودن کار جدید'),
        leading: IconButton(
          tooltip: 'بازگشت',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------------- عنوان ----------------------
                const _FieldLabel(text: 'عنوان کار'),
                TextFormField(
                  controller: _titleCtrl,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    hintText: 'مثلاً مراجعه به بانک یا خرید دارو',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                    counterText: '',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'عنوان کار را وارد کنید.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ---------------------- توضیحات ----------------------
                const _FieldLabel(text: 'توضیحات'),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  minLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'توضیحات بیشتر (اختیاری)',
                  ),
                ),
                const SizedBox(height: 16),

                // ---------------------- آدرس ----------------------
                const _FieldLabel(text: 'آدرس'),
                TextFormField(
                  controller: _addressCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'آدرس مکان (اختیاری)',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------------------- موقعیت مکانی ----------------------
                const _FieldLabel(text: 'موقعیت مکانی روی نقشه'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: hasLocation
                          ? AppColors.turquoise.withValues(alpha: 0.6)
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: hasLocation
                                  ? AppColors.turquoiseSoft
                                  : AppColors.background,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              hasLocation
                                  ? Icons.place_rounded
                                  : Icons.add_location_alt_outlined,
                              size: 21,
                              color: hasLocation
                                  ? AppColors.navy
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasLocation
                                      ? 'موقعیت انتخاب شد'
                                      : 'موقعیتی انتخاب نشده',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  hasLocation
                                      ? toFa(
                                          '${_lat!.toStringAsFixed(5)} , ${_lng!.toStringAsFixed(5)}',
                                        )
                                      : 'برای دسته‌بندی هوشمند، مکان را روی نقشه مشخص کنید.',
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
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: _pickLocation,
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: Text(
                              hasLocation
                                  ? 'تغییر روی نقشه'
                                  : 'انتخاب روی نقشه',
                            ),
                          ),
                          if (hasLocation)
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _lat = null;
                                _lng = null;
                              }),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                              ),
                              label: const Text('حذف موقعیت'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ---------------------- اولویت ----------------------
                const _FieldLabel(text: 'اولویت کار'),
                Row(
                  children: [
                    for (final p in [
                      Task.priorityLow,
                      Task.priorityMedium,
                      Task.priorityHigh,
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _PriorityOption(
                            priority: p,
                            selected: _priority == p,
                            onTap: () => setState(() => _priority = p),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------------------- زمان تقریبی ----------------------
                const _FieldLabel(text: 'زمان تقریبی موردنیاز'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in _durationOptions)
                      _SelectChip(
                        label: formatMinutes(d),
                        selected: _duration == d,
                        onTap: () => setState(() => _duration = d),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------------------- تاریخ انجام ----------------------
                const _FieldLabel(text: 'تاریخ انجام'),
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: AppColors.turquoise,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            formatJalaliDate(_dueDate),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.expand_more_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SelectChip(
                      label: 'امروز',
                      selected: isSameDay(_dueDate, today),
                      onTap: () => setState(() => _dueDate = today),
                    ),
                    const SizedBox(width: 8),
                    _SelectChip(
                      label: 'فردا',
                      selected: isSameDay(_dueDate, tomorrow),
                      onTap: () => setState(() => _dueDate = tomorrow),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ---------------------- ذخیره ----------------------
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_rounded, size: 20),
                            const SizedBox(width: 8),
                            Text(_isEdit ? 'ذخیره تغییرات' : 'ثبت کار'),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PriorityOption extends StatelessWidget {
  final int priority;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityOption({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = PriorityBadge.colorOf(priority);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              priority == Task.priorityHigh
                  ? Icons.flag_rounded
                  : priority == Task.priorityMedium
                      ? Icons.flag_outlined
                      : Icons.outlined_flag_rounded,
              size: 19,
              color: selected ? color : AppColors.textSecondary,
            ),
            const SizedBox(height: 5),
            Text(
              PriorityBadge.shortLabelOf(priority),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.navy,
          ),
        ),
      ),
    );
  }
}
