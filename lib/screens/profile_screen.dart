import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/task.dart';
import '../state/app_scope.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/logo.dart';
import 'auth_screen.dart';
import 'location_picker_screen.dart';

/// صفحه پروفایل و تنظیمات.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final state = AppScope.of(context);
    final controller = TextEditingController(text: state.user?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'ویرایش نام',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'نام و نام خانوادگی',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'انصراف',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await state.updateName(name);
    }
  }

  Future<void> _pickOrigin(BuildContext context) async {
    final state = AppScope.of(context);
    final picked = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: state.origin,
          title: 'انتخاب مبدا حرکت',
        ),
      ),
    );
    if (picked != null) {
      await state.setOrigin(picked, label: 'موقعیت انتخاب‌شده روی نقشه');
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(message),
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
            child: Text(
              confirmLabel,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _clearTasks(BuildContext context) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _confirm(
      context,
      title: 'حذف همه کارها',
      message:
          'همه کارهای ثبت‌شده (انجام‌شده و باقی‌مانده) حذف شوند؟ این کار قابل بازگشت نیست.',
      confirmLabel: 'حذف همه',
    );
    if (!ok) return;
    await state.deleteAllTasks();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('همه کارها حذف شدند.')));
  }

  Future<void> _logout(BuildContext context) async {
    final state = AppScope.of(context);
    final ok = await _confirm(
      context,
      title: 'خروج از حساب',
      message: 'از حساب کاربری خارج می‌شوید. کارهای شما ذخیره می‌مانند.',
      confirmLabel: 'خروج',
    );
    if (!ok || !context.mounted) return;
    await state.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final name = (user?.name ?? '').trim();
    final initial = name.isNotEmpty ? name.substring(0, 1) : 'ه';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'پروفایل و تنظیمات',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // ---------------------- کارت کاربر ----------------------
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.22),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Container(
                    decoration: const BoxDecoration(gradient: navyGradient),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: turquoiseGradient,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? 'کاربر همراه' : name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.identifier ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xCCFFFFFF),
                                ),
                              ),
                              if (user != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'عضو همراه از ${formatJalaliDate(user.createdAt, withWeekday: false)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0x99FFFFFF),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'ویرایش نام',
                          onPressed: () => _editName(context),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // ---------------------- حساب کاربری ----------------------
              const _SectionLabel('حساب کاربری'),
              _SettingTile(
                icon: Icons.person_outline_rounded,
                title: 'ویرایش نام',
                subtitle: 'نام نمایشی خود را تغییر دهید',
                onTap: () => _editName(context),
              ),
              const SizedBox(height: 12),

              // ---------------------- تنظیمات ----------------------
              const _SectionLabel('تنظیمات'),
              _SettingTile(
                icon: Icons.notifications_none_rounded,
                title: 'اعلان‌ها',
                subtitle: 'یادآوری کارهای امروز (در به‌روزرسانی‌های بعدی فعال می‌شود)',
                trailing: Switch(
                  value: state.notificationsEnabled,
                  onChanged: (v) => state.setNotifications(v),
                  thumbColor: WidgetStateProperty.all(Colors.white),
                  trackColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.turquoise
                        : const Color(0xFFD6DEE8),
                  ),
                  trackOutlineColor:
                      WidgetStateProperty.all(Colors.transparent),
                ),
                onTap: () =>
                    state.setNotifications(!state.notificationsEnabled),
              ),
              _SettingTile(
                icon: Icons.home_work_outlined,
                title: 'مبدا حرکت',
                subtitle:
                    '${state.originLabel} • ${toFa(state.origin.toString())}\nمبنای محاسبه رفت‌وبرگشت‌ها',
                trailing: const Icon(
                  Icons.edit_location_alt_outlined,
                  color: AppColors.textSecondary,
                ),
                onTap: () => _pickOrigin(context),
              ),
              const SizedBox(height: 12),

              // ---------------------- مدیریت اطلاعات ----------------------
              const _SectionLabel('مدیریت اطلاعات'),
              _SettingTile(
                icon: Icons.delete_sweep_outlined,
                title: 'حذف همه کارها',
                titleColor: AppColors.danger,
                iconColor: AppColors.danger,
                subtitle: 'پاک کردن کامل لیست کارها',
                onTap: () => _clearTasks(context),
              ),
              _SettingTile(
                icon: Icons.logout_rounded,
                title: 'خروج از حساب',
                titleColor: AppColors.danger,
                iconColor: AppColors.danger,
                subtitle: 'کارهای شما ذخیره می‌مانند',
                onTap: () => _logout(context),
              ),
              const SizedBox(height: 12),

              // ---------------------- درباره ----------------------
              Container(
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
                        const HamrahLogo(size: 44),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HAMRAH | همراه',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'نسخه ۱٫۰٫۰',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'کارهای بیشتر، رفت‌وآمد کمتر. داده‌های شما فقط روی همین دستگاه و در پایگاه داده محلی ذخیره می‌شود.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.8,
                        color: AppColors.textSecondary,
                      ),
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

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;
  final Color? titleColor;
  final Color? iconColor;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
    this.titleColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconColor ?? AppColors.navy;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 21, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: titleColor ?? AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing ??
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.textSecondary,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
