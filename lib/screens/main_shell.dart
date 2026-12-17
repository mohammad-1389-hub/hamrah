import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'smart_plan_screen.dart';
import 'stats_screen.dart';

/// بدنه اصلی برنامه با نوار پایین (خانه، برنامه، نقشه، گزارش، پروفایل).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    SmartPlanScreen(),
    MapScreen(),
    StatsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _item(0, Icons.home_rounded, Icons.home_outlined, 'خانه'),
                _item(1, Icons.auto_awesome_rounded, Icons.auto_awesome_outlined,
                    'برنامه'),
                _item(2, Icons.map_rounded, Icons.map_outlined, 'نقشه'),
                _item(3, Icons.insights_rounded, Icons.insights_outlined, 'گزارش'),
                _item(4, Icons.person_rounded, Icons.person_outline_rounded,
                    'پروفایل'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index, IconData activeIcon, IconData icon, String label) {
    final selected = _index == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _index = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.turquoiseSoft.withValues(alpha: 0.8)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                duration: const Duration(milliseconds: 250),
                scale: selected ? 1.08 : 1.0,
                child: Icon(
                  selected ? activeIcon : icon,
                  size: 23,
                  color: selected ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
